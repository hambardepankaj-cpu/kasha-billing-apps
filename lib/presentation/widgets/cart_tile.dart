import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos_billing_app/domain/entities/cart_item.dart';

class CartTile extends StatelessWidget {
  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const CartTile({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 2);

    return ListTile(
      title: Text(item.product.name),
      subtitle: Text('${currency.format(item.unitPriceSnapshot)} each'),
      leading: IconButton(
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: () => onQuantityChanged(item.quantity - 1),
      ),
      trailing: SizedBox(
        width: 140,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: item.quantity >= item.product.stockQty
                  ? null
                  : () => onQuantityChanged(item.quantity + 1),
            ),
            Text(currency.format(item.lineTotal)),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
