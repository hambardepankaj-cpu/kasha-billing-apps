import 'package:hive/hive.dart';
import 'package:pos_billing_app/core/constants/hive_boxes.dart';
import 'package:pos_billing_app/data/models/cart_item_model.dart';
import 'package:pos_billing_app/domain/entities/invoice.dart';

class InvoiceModel {
  final String id;
  final String invoiceNumber;
  final DateTime createdAt;
  final List<CartItemModel> items;
  final double subtotal;
  final double totalTax;
  final double totalDiscount;
  final double grandTotal;
  final String paymentMethod;
  final double amountPaid;
  final double changeReturned;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.totalTax,
    required this.totalDiscount,
    required this.grandTotal,
    required this.paymentMethod,
    required this.amountPaid,
    required this.changeReturned,
  });

  factory InvoiceModel.fromEntity(Invoice inv) => InvoiceModel(
        id: inv.id,
        invoiceNumber: inv.invoiceNumber,
        createdAt: inv.createdAt,
        items: inv.items.map(CartItemModel.fromEntity).toList(),
        subtotal: inv.subtotal,
        totalTax: inv.totalTax,
        totalDiscount: inv.totalDiscount,
        grandTotal: inv.grandTotal,
        paymentMethod: inv.paymentMethod,
        amountPaid: inv.amountPaid,
        changeReturned: inv.changeReturned,
      );

  Invoice toEntity() => Invoice(
        id: id,
        invoiceNumber: invoiceNumber,
        createdAt: createdAt,
        items: items.map((m) => m.toEntity()).toList(),
        subtotal: subtotal,
        totalTax: totalTax,
        totalDiscount: totalDiscount,
        grandTotal: grandTotal,
        paymentMethod: paymentMethod,
        amountPaid: amountPaid,
        changeReturned: changeReturned,
      );
}

class InvoiceModelAdapter extends TypeAdapter<InvoiceModel> {
  @override
  final int typeId = HiveTypeIds.invoice;

  @override
  InvoiceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InvoiceModel(
      id: fields[0] as String,
      invoiceNumber: fields[1] as String,
      createdAt: fields[2] as DateTime,
      items: (fields[3] as List).cast<CartItemModel>(),
      subtotal: fields[4] as double,
      totalTax: fields[5] as double,
      totalDiscount: fields[6] as double,
      grandTotal: fields[7] as double,
      paymentMethod: fields[8] as String,
      amountPaid: fields[9] as double,
      changeReturned: fields[10] as double,
    );
  }

  @override
  void write(BinaryWriter writer, InvoiceModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.invoiceNumber)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.items)
      ..writeByte(4)
      ..write(obj.subtotal)
      ..writeByte(5)
      ..write(obj.totalTax)
      ..writeByte(6)
      ..write(obj.totalDiscount)
      ..writeByte(7)
      ..write(obj.grandTotal)
      ..writeByte(8)
      ..write(obj.paymentMethod)
      ..writeByte(9)
      ..write(obj.amountPaid)
      ..writeByte(10)
      ..write(obj.changeReturned);
  }
}
