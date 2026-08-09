import 'package:hive/hive.dart';
import 'package:pos_billing_app/data/models/invoice_model.dart';

class InvoiceLocalDataSource {
  final Box<InvoiceModel> box;
  InvoiceLocalDataSource(this.box);

  List<InvoiceModel> getAll() {
    final list = box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  InvoiceModel? getById(String id) {
    try {
      return box.values.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> put(InvoiceModel model) => box.put(model.id, model);

  int get count => box.length;
}
