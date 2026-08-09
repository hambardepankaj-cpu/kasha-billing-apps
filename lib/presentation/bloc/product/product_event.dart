part of 'product_bloc.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class ProductsLoadRequested extends ProductEvent {
  const ProductsLoadRequested();
}

class ProductAddRequested extends ProductEvent {
  final Product product;
  const ProductAddRequested(this.product);
  @override
  List<Object?> get props => [product];
}

class ProductSearchChanged extends ProductEvent {
  final String query;
  const ProductSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}
