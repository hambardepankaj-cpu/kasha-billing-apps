part of 'product_bloc.dart';

enum ProductStatus { initial, loading, loaded, failure, adding, addSuccess }

class ProductState extends Equatable {
  final List<Product> allProducts;
  final String searchQuery;
  final ProductStatus status;
  final String? errorMessage;

  const ProductState({
    this.allProducts = const [],
    this.searchQuery = '',
    this.status = ProductStatus.initial,
    this.errorMessage,
  });

  factory ProductState.initial() => const ProductState();

  List<Product> get filteredProducts {
    if (searchQuery.trim().isEmpty) return allProducts;
    final q = searchQuery.toLowerCase();
    return allProducts
        .where((p) => p.name.toLowerCase().contains(q) || p.barcode.contains(q))
        .toList();
  }

  ProductState copyWith({
    List<Product>? allProducts,
    String? searchQuery,
    ProductStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductState(
      allProducts: allProducts ?? this.allProducts,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [allProducts, searchQuery, status, errorMessage];
}
