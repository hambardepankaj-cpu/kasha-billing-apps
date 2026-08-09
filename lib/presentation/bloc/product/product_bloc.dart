import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/product.dart';
import 'package:pos_billing_app/domain/usecases/add_product.dart';
import 'package:pos_billing_app/domain/usecases/get_products.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  final AddProduct addProduct;

  ProductBloc({required this.getProducts, required this.addProduct})
      : super(ProductState.initial()) {
    on<ProductsLoadRequested>(_onLoadRequested);
    on<ProductAddRequested>(_onAddRequested);
    on<ProductSearchChanged>(_onSearchChanged);
  }

  Future<void> _onLoadRequested(
    ProductsLoadRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.loading, clearError: true));
    final result = await getProducts(const NoParams());
    result.match(
      (failure) => emit(state.copyWith(status: ProductStatus.failure, errorMessage: failure.message)),
      (products) => emit(state.copyWith(status: ProductStatus.loaded, allProducts: products)),
    );
  }

  Future<void> _onAddRequested(
    ProductAddRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.adding, clearError: true));
    final result = await addProduct(AddProductParams(event.product));
    await result.match(
      (failure) async {
        emit(state.copyWith(status: ProductStatus.failure, errorMessage: failure.message));
      },
      (_) async {
        emit(state.copyWith(status: ProductStatus.addSuccess));
        add(const ProductsLoadRequested());
      },
    );
  }

  void _onSearchChanged(ProductSearchChanged event, Emitter<ProductState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }
}
