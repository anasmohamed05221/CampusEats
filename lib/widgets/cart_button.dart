import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class CartButton extends StatelessWidget {
  final int count;
  final VoidCallback onPressed;

  const CartButton({super.key, required this.count, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Cart',
      onPressed: onPressed,
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: AppColors.white,
        textColor: AppColors.purple,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
