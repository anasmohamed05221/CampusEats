import 'package:flutter/material.dart';

import '../data/app_session.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';
import '../widgets/cart_button.dart';
import 'cart_screen.dart';

class DetailsScreen extends StatefulWidget {
  final FoodItem item;
  final AppSession session;

  const DetailsScreen({super.key, required this.item, required this.session});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  void addToCart() {
    setState(() {
      widget.session.addFood(widget.item);
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.item.name} added to cart')),
    );
  }

  Future<void> openCart() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final order = await Navigator.push<FoodOrder>(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreen(session: widget.session),
      ),
    );
    if (!mounted) return;
    if (order != null) {
      // Return to Home so confirmation never leads back to an old cart.
      Navigator.pop(context, order);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          CartButton(count: widget.session.itemCount, onPressed: openCart),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.imagePath,
                height: 240,
                fit: BoxFit.cover,
                semanticLabel: item.name,
              ),
            ),
            const SizedBox(height: 24),
            Text(item.name, style: textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text('EGP ${item.price}', style: textTheme.labelLarge),
            const SizedBox(height: 20),
            Text(item.description, style: textTheme.bodyMedium),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: addToCart,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
          ],
        ),
      ),
    );
  }
}
