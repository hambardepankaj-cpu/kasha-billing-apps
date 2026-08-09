/// Central place for Hive box names and typeIds so they never drift
/// out of sync between the service that opens them and the models
/// that register adapters against them.
class HiveBoxes {
  HiveBoxes._();

  static const String products = 'products_box';
  static const String invoices = 'invoices_box';
  static const String settings = 'settings_box';
}

class HiveTypeIds {
  HiveTypeIds._();

  static const int product = 0;
  static const int cartItem = 1;
  static const int invoice = 2;
}
