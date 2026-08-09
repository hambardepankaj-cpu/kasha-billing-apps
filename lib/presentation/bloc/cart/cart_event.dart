part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

/// Adds one unit of [product] to the cart, or increments quantity by
/// [quantity] if it's already present. This is what both "tap a
/// product tile" and "barcode scanned" funnel into.
class CartItemAdded extends CartEvent {
  final Product product;
  final int quantity;
  const CartItemAdded(this.product, {this.quantity = 1});
  @override
  List<Object?> get props => [product, quantity];
}

class CartItemRemoved extends CartEvent {
  final String productId;
  const CartItemRemoved(this.productId);
  @override
  List<Object?> get props => [productId];
}

class CartItemQuantityChanged extends CartEvent {
  final String productId;
  final int newQuantity;
  const CartItemQuantityChanged(this.productId, this.newQuantity);
  @override
  List<Object?> get props => [productId, newQuantity];
}

class CartLineDiscountChanged extends CartEvent {
  final String productId;
  final double discountAmount;
  const CartLineDiscountChanged(this.productId, this.discountAmount);
  @override
  List<Object?> get props => [productId, discountAmount];
}

class CartCleared extends CartEvent {
  const CartCleared();
}

class CartCheckoutRequested extends CartEvent {
  final String paymentMethod;
  final double amountPaid;
  const CartCheckoutRequested({required this.paymentMethod, required this.amountPaid});
  @override
  List<Object?> get props => [paymentMethod, amountPaid];
}

/// Resets status back to CartStatus.idle after a success/failure has
/// been shown, so the UI doesn't re-trigger a snackbar/navigation on
/// rebuild.
class CartStatusAcknowledged extends CartEvent {
  const CartStatusAcknowledged();
}
