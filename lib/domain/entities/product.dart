import 'package:equatable/equatable.dart';

/// Pure domain entity — no Hive annotations here. The data layer's
/// ProductModel maps to/from this so domain code never depends on
/// storage details.
class Product extends Equatable {
  final String id;
  final String barcode;
  final String name;
  final double price;
  final double? taxPercent; // e.g. 5.0 for 5% GST/VAT, null = no tax
  final int stockQty;
  final String? unit; // e.g. "pcs", "kg"

  const Product({
    required this.id,
    required this.barcode,
    required this.name,
    required this.price,
    this.taxPercent,
    required this.stockQty,
    this.unit,
  });

  Product copyWith({
    String? id,
    String? barcode,
    String? name,
    double? price,
    double? taxPercent,
    int? stockQty,
    String? unit,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      price: price ?? this.price,
      taxPercent: taxPercent ?? this.taxPercent,
      stockQty: stockQty ?? this.stockQty,
      unit: unit ?? this.unit,
    );
  }

  @override
  List<Object?> get props => [id, barcode, name, price, taxPercent, stockQty, unit];
}
