import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos_billing_app/domain/entities/product.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final Widget? trailing;

  const ProductTile({super.key, required this.product, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);
    final outOfStock = product.stockQty <= 0;

    return ListTile(
      onTap: outOfStock ? null : onTap,
      enabled: !outOfStock,
      leading: CircleAvatar(
        backgroundColor: outOfStock ? Colors.grey.shade300 : Colors.blue.shade50,
        child: Icon(Icons.inventory_2, color: outOfStock ? Colors.grey : Colors.blue),
      ),
      title: Text(product.name),
      subtitle: Text(
        '${product.barcode} \u00b7 Stock: ${product.stockQty}${product.unit != null ? ' ${product.unit}' : ''}',
      ),
      trailing: trailing ??
          Text(
            currency.format(product.price),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
    );
  }
}
