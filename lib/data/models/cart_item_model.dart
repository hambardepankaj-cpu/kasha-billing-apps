import 'package:hive/hive.dart';
import 'package:pos_billing_app/core/constants/hive_boxes.dart';
import 'package:pos_billing_app/domain/entities/cart_item.dart';
import 'package:pos_billing_app/domain/entities/product.dart';

/// Stored embedded inside an InvoiceModel. Deliberately does NOT
/// reference a live ProductModel — it snapshots just the fields
/// needed to redisplay/reprint the line, so an invoice keeps showing
/// the price/name that were true at sale time even if the product is
/// later edited, repriced, or deleted from the catalog.
class CartItemModel {
  final String productId;
  final String productName;
  final String productBarcode;
  final String? unit;
  final int quantity;
  final double unitPriceSnapshot;
  final double taxPercentSnapshot;
  final double discountAmount;

  CartItemModel({
    required this.productId,
    required this.productName,
    required this.productBarcode,
    this.unit,
    required this.quantity,
    required this.unitPriceSnapshot,
    required this.taxPercentSnapshot,
    required this.discountAmount,
  });

  factory CartItemModel.fromEntity(CartItem item) => CartItemModel(
        productId: item.product.id,
        productName: item.product.name,
        productBarcode: item.product.barcode,
        unit: item.product.unit,
        quantity: item.quantity,
        unitPriceSnapshot: item.unitPriceSnapshot,
        taxPercentSnapshot: item.taxPercentSnapshot,
        discountAmount: item.discountAmount,
      );

  CartItem toEntity() => CartItem(
        // Reconstructed as a lightweight snapshot Product — stockQty
        // is not meaningful here since this is historical invoice
        // data, not a live catalog reference.
        product: Product(
          id: productId,
          barcode: productBarcode,
          name: productName,
          price: unitPriceSnapshot,
          taxPercent: taxPercentSnapshot,
          stockQty: 0,
          unit: unit,
        ),
        quantity: quantity,
        unitPriceSnapshot: unitPriceSnapshot,
        taxPercentSnapshot: taxPercentSnapshot,
        discountAmount: discountAmount,
      );
}

class CartItemModelAdapter extends TypeAdapter<CartItemModel> {
  @override
  final int typeId = HiveTypeIds.cartItem;

  @override
  CartItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CartItemModel(
      productId: fields[0] as String,
      productName: fields[1] as String,
      productBarcode: fields[2] as String,
      unit: fields[3] as String?,
      quantity: fields[4] as int,
      unitPriceSnapshot: fields[5] as double,
      taxPercentSnapshot: fields[6] as double,
      discountAmount: fields[7] as double,
    );
  }

  @override
  void write(BinaryWriter writer, CartItemModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.productBarcode)
      ..writeByte(3)
      ..write(obj.unit)
      ..writeByte(4)
      ..write(obj.quantity)
      ..writeByte(5)
      ..write(obj.unitPriceSnapshot)
      ..writeByte(6)
      ..write(obj.taxPercentSnapshot)
      ..writeByte(7)
      ..write(obj.discountAmount);
  }
}
