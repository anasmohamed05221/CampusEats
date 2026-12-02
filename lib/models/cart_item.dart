import 'food_item.dart';

class CartItem {
  final FoodItem food;
  final int quantity;

  const CartItem({required this.food, this.quantity = 1});

  int get total => food.price * quantity;
}
