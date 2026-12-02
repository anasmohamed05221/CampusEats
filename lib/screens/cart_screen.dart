import 'package:flutter/material.dart';

import '../data/app_session.dart';
import '../models/food_order.dart';
import '../widgets/empty_state.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final AppSession session;

  const CartScreen({super.key, required this.session});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Future<void> checkout() async {
    final order = await Navigator.push<FoodOrder>(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(session: widget.session),
      ),
    );
    if (!mounted) return;
    if (order != null) {
      Navigator.pop(context, order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Your cart')),
      body: SafeArea(
        child: session.cart.isEmpty
            ? const EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: 'Your cart is empty',
                message: 'Open a food item and tap Add to cart.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: session.cart.length + 1,
                itemBuilder: (context, index) {
                  // The last item in the list shows the total and checkout button.
                  if (index == session.cart.length) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          'Total · EGP ${session.total}',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${session.itemCount} items · Pay at pickup',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: checkout,
                          child: const Text('Choose pickup time'),
                        ),
                      ],
                    );
                  }

                  final item = session.cart[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.food.name,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove ${item.food.name}',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  setState(() {
                                    session.removeFood(index);
                                  });
                                },
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  item.food.imagePath,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'EGP ${item.total}',
                                      style: textTheme.labelLarge,
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          tooltip: 'Decrease ${item.food.name}',
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              session.decreaseQuantity(index);
                                            });
                                          },
                                        ),
                                        Text('${item.quantity}'),
                                        IconButton(
                                          tooltip: 'Increase ${item.food.name}',
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              session.addFood(item.food);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
