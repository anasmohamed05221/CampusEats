import 'package:flutter/material.dart';

import '../data/menu_items.dart';
import 'details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        centerTitle: false,
        titleSpacing: 24,
        title: Image.asset(
          'assets/branding/campuseats-lockup-white.png',
          height: 44,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
          semanticLabel: 'CampusEats',
        ),
      ),
      body: SafeArea(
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
              // Expanded gives the scrolling list the remaining screen space.
              Expanded(
                child: ListView.builder(
                  itemCount: menuItems.length,
                  itemBuilder: (context, index) {
                    final item = menuItems[index];

                    return Card(
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailsScreen(item: item),
                            ),
                          );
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
      ),
    );
  }
}
