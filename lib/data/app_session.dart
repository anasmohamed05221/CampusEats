import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';

// One student's data while the app is running. No database or backend.
class AppSession {
  final String email;
  final List<CartItem> cart = [];
  final List<FoodOrder> orders = [];

  AppSession({required this.email});

  int get itemCount {
    int count = 0;
    for (final item in cart) {
      count += item.quantity;
    }
    return count;
  }

  int get total {
    int sum = 0;
    for (final item in cart) {
      sum += item.total;
    }
    return sum;
  }

  void addFood(FoodItem food) {
    for (int i = 0; i < cart.length; i++) {
      if (cart[i].food == food) {
        cart[i] = CartItem(food: food, quantity: cart[i].quantity + 1);
        return;
      }
    }
    cart.add(CartItem(food: food));
  }

  void decreaseQuantity(int index) {
    final item = cart[index];
    if (item.quantity == 1) {
      cart.removeAt(index);
    } else {
      cart[index] = CartItem(food: item.food, quantity: item.quantity - 1);
    }
  }

  void removeFood(int index) {
    cart.removeAt(index);
  }

  FoodOrder placeOrder(DateTime pickupTime) {
    if (cart.isEmpty) {
      throw StateError('The cart is empty');
    }
    if (!pickupTime.isAfter(DateTime.now())) {
      throw StateError('Pickup time must be in the future');
    }

    // Copy the cart so future changes do not change this order.
    final order = FoodOrder(
      number: orders.length + 1,
      pickupTime: pickupTime,
      items: cart,
    );
    orders.insert(0, order);
    cart.clear();
    return order;
  }
}
