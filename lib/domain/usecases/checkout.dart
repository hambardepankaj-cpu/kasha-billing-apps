import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/cart_item.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/domain/repositories/invoice_repository.dart';
import 'package:pos_billing_app/domain/repositories/product_repository.dart';
import 'package:uuid/uuid.dart';

class CheckoutParams extends Equatable {
  final List<CartItem> items;
  final String paymentMethod;
  final double amountPaid;

  const CheckoutParams({
    required this.items,
    required this.paymentMethod,
    required this.amountPaid,
  });

  @override
  List<Object?> get props => [items, paymentMethod, amountPaid];
}

/// The single offline checkout flow: validates stock, builds an
/// Invoice from the cart snapshot, persists it, and decrements
/// stock — all in one place so the BLoC stays thin. If stock
/// validation fails partway through, nothing is written: we check
/// every line before touching the repository.
class Checkout implements UseCase<Invoice, CheckoutParams> {
  final InvoiceRepository invoiceRepository;
  final ProductRepository productRepository;
  final Uuid uuid;

  Checkout({
    required this.invoiceRepository,
    required this.productRepository,
    Uuid? uuid,
  }) : uuid = uuid ?? const Uuid();

  @override
  Future<Either<Failure, Invoice>> call(CheckoutParams params) async {
    if (params.items.isEmpty) {
      return left(const EmptyCartFailure());
    }

    // 1. Re-validate stock against the latest catalog state before committing.
    for (final item in params.items) {
      final latest = await productRepository.getProductById(item.product.id);
      final insufficient = latest.match(
        (_) => true, // product missing entirely -> treat as insufficient
        (product) => product.stockQty < item.quantity,
      );
      if (insufficient) {
        return left(InsufficientStockFailure(
          'Not enough stock for "${item.product.name}"',
        ));
      }
    }

    // 2. Compute totals from the cart snapshot.
    final subtotal = params.items.fold<double>(0, (sum, i) => sum + i.lineSubtotal);
    final totalTax = params.items.fold<double>(0, (sum, i) => sum + i.lineTax);
    final totalDiscount = params.items.fold<double>(0, (sum, i) => sum + i.discountAmount);
    final grandTotal = subtotal + totalTax;

    if (params.amountPaid < grandTotal) {
      return left(const ValidationFailure('Amount paid is less than the total due'));
    }

    final invoiceNumberResult = await invoiceRepository.nextInvoiceNumber();
    final invoiceNumber = invoiceNumberResult.getOrElse((_) => 'INV-${DateTime.now().millisecondsSinceEpoch}');

    final invoice = Invoice(
      id: uuid.v4(),
      invoiceNumber: invoiceNumber,
      createdAt: DateTime.now(),
      items: params.items,
      subtotal: subtotal,
      totalTax: totalTax,
      totalDiscount: totalDiscount,
      grandTotal: grandTotal,
      paymentMethod: params.paymentMethod,
      amountPaid: params.amountPaid,
      changeReturned: params.amountPaid - grandTotal,
    );

    // 3. Persist invoice first, then decrement stock. If stock
    // adjustment fails, the invoice still exists (it's the sale
    // record of truth); surface the failure so the cashier can
    // reconcile stock manually rather than losing the sale.
    final saveResult = await invoiceRepository.saveInvoice(invoice);

    // Both match() branches must return the same type, so we make
    // them both return a Future<Either<...>> and await the result —
    // that keeps the stock-adjust step (which is itself async)
    // inside a single, type-consistent chain instead of a cast.
    final result = await saveResult.match(
      (failure) => Future.value(left<Failure, Invoice>(failure)),
      (_) async {
        final deltas = <String, int>{};
        for (final item in params.items) {
          deltas.update(
            item.product.id,
            (v) => v - item.quantity,
            ifAbsent: () => -item.quantity,
          );
        }
        final stockResult = await productRepository.adjustStock(deltas);
        return stockResult.match(
          (failure) => left<Failure, Invoice>(failure),
          (_) => right<Failure, Invoice>(invoice),
        );
      },
    );
    return result;
  }
}
