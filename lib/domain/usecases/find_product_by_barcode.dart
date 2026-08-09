import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/core/usecase/usecase.dart';
import 'package:pos_billing_app/domain/entities/product.dart';
import 'package:pos_billing_app/domain/repositories/product_repository.dart';

class FindProductByBarcodeParams extends Equatable {
  final String barcode;
  const FindProductByBarcodeParams(this.barcode);
  @override
  List<Object?> get props => [barcode];
}

class FindProductByBarcode implements UseCase<Product, FindProductByBarcodeParams> {
  final ProductRepository repository;
  FindProductByBarcode(this.repository);

  @override
  Future<Either<Failure, Product>> call(FindProductByBarcodeParams params) {
    return repository.getProductByBarcode(params.barcode);
  }
}
