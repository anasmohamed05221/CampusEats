import 'package:flutter/material.dart';

import '../models/food_order.dart';
import '../utils/format_pickup.dart';
import '../widgets/empty_state.dart';
import '../widgets/order_summary.dart';

class OrdersScreen extends StatelessWidget {
  final List<FoodOrder> orders;

  const OrdersScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (orders.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Your confirmed demo orders will appear here.',
      );
    }

    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order #${order.number}', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Confirmed · Pay at pickup', style: textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Text(
                    'Pickup: ${formatPickup(context, order.pickupTime)}',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  OrderSummary(items: order.items, total: order.total),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
