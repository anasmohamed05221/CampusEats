import 'package:flutter/material.dart';

import '../models/food_order.dart';
import '../utils/format_pickup.dart';
import '../widgets/order_summary.dart';

class ConfirmationScreen extends StatelessWidget {
  final FoodOrder order;

  const ConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Icon(
              Icons.check_circle_outline,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'See you at pickup!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'Demo order #${order.number}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pickup time', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(formatPickup(context, order.pickupTime)),
                    const SizedBox(height: 24),
                    OrderSummary(items: order.items, total: order.total),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('View orders'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Back to menu'),
            ),
          ],
        ),
      ),
    );
  }
}
