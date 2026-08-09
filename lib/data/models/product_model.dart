import 'package:hive/hive.dart';
import 'package:pos_billing_app/core/constants/hive_boxes.dart';
import 'package:pos_billing_app/domain/entities/product.dart';

/// Hive-persisted mirror of [Product]. Kept as a separate class (not
/// the entity itself) so the domain layer stays free of storage
/// concerns — only this model and its adapter know about Hive.
class ProductModel {
  final String id;
  final String barcode;
  final String name;
  final double price;
  final double? taxPercent;
  final int stockQty;
  final String? unit;

  ProductModel({
    required this.id,
    required this.barcode,
    required this.name,
    required this.price,
    this.taxPercent,
    required this.stockQty,
    this.unit,
  });

  factory ProductModel.fromEntity(Product p) => ProductModel(
        id: p.id,
        barcode: p.barcode,
        name: p.name,
        price: p.price,
        taxPercent: p.taxPercent,
        stockQty: p.stockQty,
        unit: p.unit,
      );

  Product toEntity() => Product(
        id: id,
        barcode: barcode,
        name: name,
        price: price,
        taxPercent: taxPercent,
        stockQty: stockQty,
        unit: unit,
      );

  ProductModel copyWith({int? stockQty}) => ProductModel(
        id: id,
        barcode: barcode,
        name: name,
        price: price,
        taxPercent: taxPercent,
        stockQty: stockQty ?? this.stockQty,
        unit: unit,
      );
}

/// Hand-written TypeAdapter — mirrors exactly what `hive_generator` +
/// build_runner would produce for a class annotated with @HiveType,
/// written by hand so the project builds without running codegen.
/// Field indices below must stay stable across app versions (Hive
/// uses them, not field names, to (de)serialize).
class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = HiveTypeIds.product;

  @override
  ProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductModel(
      id: fields[0] as String,
      barcode: fields[1] as String,
      name: fields[2] as String,
      price: fields[3] as double,
      taxPercent: fields[4] as double?,
      stockQty: fields[5] as int,
      unit: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.barcode)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.taxPercent)
      ..writeByte(5)
      ..write(obj.stockQty)
      ..writeByte(6)
      ..write(obj.unit);
  }
}
