import 'package:hive/hive.dart';
import 'package:pos_billing_app/data/models/product_model.dart';

/// Thin wrapper around the Hive box — no business logic here, just
/// storage mechanics. Keeps the repository (which does own the logic
/// of mapping Failures) independent of Hive's specific API shape.
class ProductLocalDataSource {
  final Box<ProductModel> box;
  ProductLocalDataSource(this.box);

  List<ProductModel> getAll() => box.values.toList();

  ProductModel? getById(String id) {
    try {
      return box.values.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  ProductModel? getByBarcode(String barcode) {
    try {
      return box.values.firstWhere((p) => p.barcode == barcode);
    } catch (_) {
      return null;
    }
  }

  Future<void> put(ProductModel model) => box.put(model.id, model);

  Future<void> delete(String id) => box.delete(id);

  Future<void> putAll(Map<String, ProductModel> models) => box.putAll(models);
}
