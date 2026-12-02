import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/data/app_session.dart';
import 'package:campuseats/data/menu_items.dart';

void main() {
  test('Repeated foods share a row and totals follow quantities', () {
    final session = AppSession(email: 'student@example.com');
    session.addFood(menuItems[0]);
    session.addFood(menuItems[0]);
    session.addFood(menuItems[1]);
    expect(session.cart.length, 2);
    expect(session.itemCount, 3);
    expect(session.total, 215);

    session.decreaseQuantity(0);
    expect(session.total, 130);
    session.decreaseQuantity(0);
    expect(session.cart.single.food, menuItems[1]);
    expect(session.itemCount, 1);
    session.removeFood(0);
    expect(session.cart, isEmpty);
    expect(session.total, 0);
  });

  test('Orders keep a snapshot and the newest order appears first', () {
    final session = AppSession(email: 'student@example.com');
    final pickup = DateTime.now().add(const Duration(minutes: 30));
    session.addFood(menuItems[0]);
    session.addFood(menuItems[0]);
    final firstOrder = session.placeOrder(pickup);
    expect(session.cart, isEmpty);
    expect(firstOrder.total, 170);

    session.addFood(menuItems[1]);
    final secondOrder = session.placeOrder(pickup);
    expect(session.orders.first, secondOrder);
    expect(secondOrder.number, 2);
    expect(firstOrder.items.single.quantity, 2);
    expect(firstOrder.total, 170);
    expect(() => firstOrder.items.clear(), throwsUnsupportedError);
  });

  test('Empty carts and past pickup times cannot create orders', () {
    final session = AppSession(email: 'student@example.com');
    expect(
      () => session.placeOrder(DateTime.now().add(const Duration(minutes: 30))),
      throwsStateError,
    );
    session.addFood(menuItems[0]);
    expect(
      () => session.placeOrder(
        DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      throwsStateError,
    );
    expect(session.orders, isEmpty);
    expect(session.itemCount, 1);
  });
}
