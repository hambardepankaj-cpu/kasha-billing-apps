import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/product.dart';
import 'package:pos_billing_app/domain/repositories/product_repository.dart';

class AddProductParams extends Equatable {
  final Product product;
  const AddProductParams(this.product);
  @override
  List<Object?> get props => [product];
}

class AddProduct implements UseCase<Unit, AddProductParams> {
  final ProductRepository repository;
  AddProduct(this.repository);

  @override
  Future<Either<Failure, Unit>> call(AddProductParams params) {
    final p = params.product;
    if (p.name.trim().isEmpty) {
      return Future.value(left(const ValidationFailure('Product name cannot be empty')));
    }
    if (p.barcode.trim().isEmpty) {
      return Future.value(left(const ValidationFailure('Barcode cannot be empty')));
    }
    if (p.price < 0) {
      return Future.value(left(const ValidationFailure('Price cannot be negative')));
    }
    return repository.addProduct(p);
  }
}
