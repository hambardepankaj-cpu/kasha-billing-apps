import 'package:hive/hive.dart';

/// Small key/value store for shop settings (name, address, phone).
/// Deliberately a plain Box<dynamic> with string keys rather than a
/// typed Hive model — it's a handful of scalar fields, not worth a
/// dedicated TypeAdapter.
class SettingsLocalDataSource {
  static const _keyShopName = 'shop_name';
  static const _keyShopAddress = 'shop_address';
  static const _keyShopPhone = 'shop_phone';
  static const _keyFooterNote = 'footer_note';

  final Box box;
  SettingsLocalDataSource(this.box);

  String get shopName => box.get(_keyShopName, defaultValue: 'MY RETAIL SHOP') as String;
  String? get shopAddress => box.get(_keyShopAddress) as String?;
  String? get shopPhone => box.get(_keyShopPhone) as String?;
  String get footerNote =>
      box.get(_keyFooterNote, defaultValue: 'Thank you for shopping with us!') as String;

  Future<void> save({
    required String shopName,
    String? shopAddress,
    String? shopPhone,
    required String footerNote,
  }) async {
    await box.put(_keyShopName, shopName);
    await box.put(_keyShopAddress, shopAddress);
    await box.put(_keyShopPhone, shopPhone);
    await box.put(_keyFooterNote, footerNote);
  }
}
