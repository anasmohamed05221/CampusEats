import 'package:flutter/material.dart';

import '../models/food_item.dart';

class DetailsScreen extends StatelessWidget {
  final FoodItem item;

  const DetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
          ],
        ),
      ),
    );
  }
}
