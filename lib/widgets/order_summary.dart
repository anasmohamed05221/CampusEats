import 'package:flutter/material.dart';

import '../models/cart_item.dart';

class OrderSummary extends StatelessWidget {
  final List<CartItem> items;
  final int total;

  const OrderSummary({super.key, required this.items, required this.total});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text('${item.quantity} × ${item.food.name}')),
                const SizedBox(width: 12),
                Text('EGP ${item.total}'),
              ],
            ),
          ),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Text('Total', style: textTheme.titleMedium)),
            Text('EGP $total', style: textTheme.labelLarge),
          ],
        ),
      ],
    );
  }
}
