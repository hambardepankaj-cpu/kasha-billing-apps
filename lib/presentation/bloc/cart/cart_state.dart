part of 'cart_bloc.dart';

enum CartStatus { idle, processing, checkoutSuccess, failure }

class CartState extends Equatable {
  final List<CartItem> items;
  final CartStatus status;
  final String? errorMessage;
  final Invoice? lastInvoice;

  const CartState({
    this.items = const [],
    this.status = CartStatus.idle,
    this.errorMessage,
    this.lastInvoice,
  });

  factory CartState.initial() => const CartState();

  double get subtotal => items.fold(0, (sum, i) => sum + i.lineSubtotal);
  double get totalTax => items.fold(0, (sum, i) => sum + i.lineTax);
  double get totalDiscount => items.fold(0, (sum, i) => sum + i.discountAmount);
  double get grandTotal => subtotal + totalTax;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    List<CartItem>? items,
    CartStatus? status,
    String? errorMessage,
    Invoice? lastInvoice,
    bool clearError = false,
    bool clearInvoice = false,
  }) {
    return CartState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastInvoice: clearInvoice ? null : (lastInvoice ?? this.lastInvoice),
    );
  }

  @override
  List<Object?> get props => [items, status, errorMessage, lastInvoice];
}
