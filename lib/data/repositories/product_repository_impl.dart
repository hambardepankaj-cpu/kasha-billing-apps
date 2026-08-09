import 'package:fpdart/fpdart.dart';
import 'package:pos_billing_app/core/error/failure.dart';
import 'package:pos_billing_app/data/datasources/product_local_datasource.dart';
import 'package:pos_billing_app/data/models/product_model.dart';
import 'package:pos_billing_app/domain/entities/product.dart';
import 'package:pos_billing_app/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductLocalDataSource localDataSource;
  ProductRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Product>>> getAllProducts() async {
    try {
      final models = localDataSource.getAll();
      return right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return left(CacheFailure('Failed to load products: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductByBarcode(String barcode) async {
    try {
      final model = localDataSource.getByBarcode(barcode);
      if (model == null) {
        return left(NotFoundFailure('No product found for barcode "$barcode"'));
      }
      return right(model.toEntity());
    } catch (e) {
      return left(CacheFailure('Failed to look up barcode: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final model = localDataSource.getById(id);
      if (model == null) {
        return left(const NotFoundFailure('Product no longer exists'));
      }
      return right(model.toEntity());
    } catch (e) {
      return left(CacheFailure('Failed to load product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addProduct(Product product) async {
    try {
      final existing = localDataSource.getByBarcode(product.barcode);
      if (existing != null) {
        return left(ValidationFailure('Barcode "${product.barcode}" is already in use'));
      }
      await localDataSource.put(ProductModel.fromEntity(product));
      return right(unit);
    } catch (e) {
      return left(CacheFailure('Failed to save product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProduct(Product product) async {
    try {
      await localDataSource.put(ProductModel.fromEntity(product));
      return right(unit);
    } catch (e) {
      return left(CacheFailure('Failed to update product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await localDataSource.delete(id);
      return right(unit);
    } catch (e) {
      return left(CacheFailure('Failed to delete product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> adjustStock(Map<String, int> productIdToDelta) async {
    try {
      final updates = <String, ProductModel>{};
      for (final entry in productIdToDelta.entries) {
        final model = localDataSource.getById(entry.key);
        if (model == null) continue; // product removed since checkout started
        final newQty = model.stockQty + entry.value;
        updates[entry.key] = model.copyWith(stockQty: newQty < 0 ? 0 : newQty);
      }
      await localDataSource.putAll(updates);
      return right(unit);
    } catch (e) {
      return left(CacheFailure('Failed to adjust stock: $e'));
    }
  }
}
