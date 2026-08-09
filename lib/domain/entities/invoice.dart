import 'package:equatable/equatable.dart';
import 'package:pos_billing_app/domain/entities/cart_item.dart';

/// A finalized, immutable sale record — what actually gets persisted
/// and printed. Built once at checkout from the CartBloc's state.
class Invoice extends Equatable {
  final String id;
  final String invoiceNumber;
  final DateTime createdAt;
  final List<CartItem> items;
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double grandTotal;
  final String paymentMethod; // "Cash" | "Card" | "UPI" etc.
  final double amountPaid;
  final double changeReturned;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.totalTax,
    required this.totalDiscount,
    required this.grandTotal,
    required this.paymentMethod,
    required this.amountPaid,
    required this.changeReturned,
  });

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        createdAt,
        items,
        subtotal,
        totalTax,
        totalDiscount,
        grandTotal,
        paymentMethod,
        amountPaid,
        changeReturned,
      ];
}
