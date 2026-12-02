import 'cart_item.dart';

class FoodOrder {
  final int number;
  final DateTime pickupTime;
  final List<CartItem> items;

  FoodOrder({
    required this.number,
    required this.pickupTime,
    required List<CartItem> items,
  }) : items = List.unmodifiable(items);

  int get total {
    int sum = 0;
    for (final item in items) {
      sum += item.total;
    }
    return sum;
  }
}
