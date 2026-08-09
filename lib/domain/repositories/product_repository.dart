import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getAllProducts();
  Future<Either<Failure, Product>> getProductByBarcode(String barcode);
  Future<Either<Failure, Product>> getProductById(String id);
  Future<Either<Failure, Unit>> addProduct(Product product);
  Future<Either<Failure, Unit>> updateProduct(Product product);
  Future<Either<Failure, Unit>> deleteProduct(String id);

  /// Applies stock deltas atomically for multiple products at once —
  /// used by checkout so a partial failure can't leave stock half-decremented.
  Future<Either<Failure, Unit>> adjustStock(Map<String, int> productIdToDelta);
}
