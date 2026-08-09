import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_billing_app/domain/entities/cart_item.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';
import 'package:pos_billing_app/domain/entities/product.dart';
import 'package:pos_billing_app/domain/usecases/checkout.dart';

part 'cart_event.dart';
part 'cart_state.dart';

/// Registered as a lazy singleton in DI (see injection_container.dart)
/// so the cart survives navigation between the product list, scanner,
/// and billing screens — a cashier can bounce between scanning and
/// browsing without losing what's already in the bill.
class CartBloc extends Bloc<CartEvent, CartState> {
  final Checkout checkoutUseCase;

  CartBloc({required this.checkoutUseCase}) : super(CartState.initial()) {
    on<CartItemAdded>(_onItemAdded);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartItemQuantityChanged>(_onQuantityChanged);
    on<CartLineDiscountChanged>(_onLineDiscountChanged);
    on<CartCleared>(_onCleared);
    on<CartCheckoutRequested>(_onCheckoutRequested);
    on<CartStatusAcknowledged>(_onStatusAcknowledged);
  }

  void _onItemAdded(CartItemAdded event, Emitter<CartState> emit) {
    final product = event.product;

    if (product.stockQty <= 0) {
      emit(state.copyWith(
        status: CartStatus.failure,
        errorMessage: '"${product.name}" is out of stock',
      ));
      return;
    }

    final existingIndex = state.items.indexWhere((i) => i.product.id == product.id);
    final items = List<CartItem>.from(state.items);

    if (existingIndex == -1) {
      items.add(CartItem(
        product: product,
        quantity: event.quantity,
        unitPriceSnapshot: product.price,
        taxPercentSnapshot: product.taxPercent ?? 0,
      ));
    } else {
      final existing = items[existingIndex];
      final newQty = existing.quantity + event.quantity;
      if (newQty > product.stockQty) {
        emit(state.copyWith(
          status: CartStatus.failure,
          errorMessage: 'Only ${product.stockQty} "${product.name}" in stock',
        ));
        return;
      }
      items[existingIndex] = existing.copyWith(quantity: newQty);
    }

    emit(state.copyWith(items: items, status: CartStatus.idle, clearError: true));
  }

  void _onItemRemoved(CartItemRemoved event, Emitter<CartState> emit) {
    final items = state.items.where((i) => i.product.id != event.productId).toList();
    emit(state.copyWith(items: items));
  }

  void _onQuantityChanged(CartItemQuantityChanged event, Emitter<CartState> emit) {
    if (event.newQuantity <= 0) {
      add(CartItemRemoved(event.productId));
      return;
    }
    final items = state.items.map((i) {
      if (i.product.id != event.productId) return i;
      if (event.newQuantity > i.product.stockQty) {
        return i.copyWith(quantity: i.product.stockQty);
      }
      return i.copyWith(quantity: event.newQuantity);
    }).toList();
    emit(state.copyWith(items: items));
  }

  void _onLineDiscountChanged(CartLineDiscountChanged event, Emitter<CartState> emit) {
    final items = state.items.map((i) {
      if (i.product.id != event.productId) return i;
      final maxDiscount = i.unitPriceSnapshot * i.quantity;
      final clamped = event.discountAmount.clamp(0, maxDiscount).toDouble();
      return i.copyWith(discountAmount: clamped);
    }).toList();
    emit(state.copyWith(items: items));
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    emit(CartState.initial());
  }

  Future<void> _onCheckoutRequested(
    CartCheckoutRequested event,
    Emitter<CartState> emit,
  ) async {
    if (state.items.isEmpty) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: 'Cart is empty'));
      return;
    }

    emit(state.copyWith(status: CartStatus.processing, clearError: true));

    final result = await checkoutUseCase(CheckoutParams(
      items: state.items,
      paymentMethod: event.paymentMethod,
      amountPaid: event.amountPaid,
    ));

    result.match(
      (failure) {
        emit(state.copyWith(status: CartStatus.failure, errorMessage: failure.message));
      },
      (invoice) {
        // Cart clears on successful checkout, but we keep the invoice
        // reference so the receipt/print screen has something to show.
        emit(CartState(
          items: const [],
          status: CartStatus.checkoutSuccess,
          lastInvoice: invoice,
        ));
      },
    );
  }

  void _onStatusAcknowledged(CartStatusAcknowledged event, Emitter<CartState> emit) {
    emit(state.copyWith(status: CartStatus.idle, clearError: true));
  }
}
