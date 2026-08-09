import 'package:hive_flutter/hive_flutter.dart';
import 'package:pos_billing_app/core/constants/hive_boxes.dart';
import 'package:pos_billing_app/data/models/cart_item_model.dart';
import 'package:pos_billing_app/data/models/invoice_model.dart';
import 'package:pos_billing_app/data/models/product_model.dart';

/// Owns Hive initialization, adapter registration, and box lifecycle.
/// Call [init] once at app startup (before runApp) and nowhere else —
/// repositories just ask this service for an already-open box.
class HiveService {
  late Box<ProductModel> _productBox;
  late Box<InvoiceModel> _invoiceBox;
  late Box _settingsBox;

  Box<ProductModel> get productBox => _productBox;
  Box<InvoiceModel> get invoiceBox => _invoiceBox;
  Box get settingsBox => _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(HiveTypeIds.product)) {
      Hive.registerAdapter(ProductModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.cartItem)) {
      Hive.registerAdapter(CartItemModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.invoice)) {
      Hive.registerAdapter(InvoiceModelAdapter());
    }

    _productBox = await Hive.openBox<ProductModel>(HiveBoxes.products);
    _invoiceBox = await Hive.openBox<InvoiceModel>(HiveBoxes.invoices);
    _settingsBox = await Hive.openBox(HiveBoxes.settings);
  }

  Future<void> closeAll() async {
    await _productBox.close();
    await _invoiceBox.close();
    await _settingsBox.close();
  }
}
