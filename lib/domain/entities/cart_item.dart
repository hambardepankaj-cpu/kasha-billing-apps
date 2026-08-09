import 'package:equatable/equatable.dart';
import 'package:pos_billing_app/domain/entities/product.dart';

/// A line in the current in-memory cart. Holds a snapshot of the
/// product's price/tax at add-time so later price edits to the
/// catalog don't silently change a bill already being built.
class CartItem extends Equatable {
  final Product product;
  final int quantity;
  final double unitPriceSnapshot;
  final double taxPercentSnapshot;
  final double discountAmount; // flat discount on this line, in currency

  const CartItem({
    required this.product,
    required this.quantity,
    required this.unitPriceSnapshot,
    this.taxPercentSnapshot = 0,
    this.discountAmount = 0,
  });

  double get lineSubtotal => (unitPriceSnapshot * quantity) - discountAmount;

  double get lineTax => lineSubtotal <= 0 ? 0 : lineSubtotal * (taxPercentSnapshot / 100);

  double get lineTotal => lineSubtotal + lineTax;

  CartItem copyWith({
    Product? product,
    int? quantity,
    double? unitPriceSnapshot,
    double? taxPercentSnapshot,
    double? discountAmount,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      unitPriceSnapshot: unitPriceSnapshot ?? this.unitPriceSnapshot,
      taxPercentSnapshot: taxPercentSnapshot ?? this.taxPercentSnapshot,
      discountAmount: discountAmount ?? this.discountAmount,
    );
  }

  @override
  List<Object?> get props =>
      [product, quantity, unitPriceSnapshot, taxPercentSnapshot, discountAmount];
}
