import 'package:flutter/material.dart';

import '../data/menu_items.dart';
import '../models/food_item.dart';

class MenuScreen extends StatelessWidget {
  final void Function(FoodItem) onSelect;

  const MenuScreen({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('On the menu', style: textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Something good between lectures.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return Card(
                    child: ListTile(
                      onTap: () {
                        onSelect(item);
                      },
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          item.imagePath,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          semanticLabel: item.name,
                        ),
                      ),
                      title: Text(item.name, style: textTheme.titleMedium),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item.description, style: textTheme.bodySmall),
                          const SizedBox(height: 8),
                          Text(
                            'EGP ${item.price}',
                            style: textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
