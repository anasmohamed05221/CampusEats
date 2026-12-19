import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/main.dart';
import 'package:campuseats/screens/cart_screen.dart';
import 'package:campuseats/screens/checkout_screen.dart';
import 'package:campuseats/screens/confirmation_screen.dart';
import 'package:campuseats/screens/details_screen.dart';
import 'package:campuseats/screens/home_screen.dart';
import 'package:campuseats/theme/app_theme.dart';
import 'package:campuseats/widgets/cart_button.dart';

import 'test_auth.dart';

void phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 150);
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> choosePickup(WidgetTester tester) async {
  final dropdown = find.byType(DropdownButton<DateTime>);
  final items = tester.widget<DropdownButton<DateTime>>(dropdown).items!;
  final label = (items.first.child as Text).data!;
  await tap(tester, dropdown);
  await tap(tester, find.text(label).last);
}

void main() {
  testWidgets('Cart quantities, removal, and badges stay in sync', (
    tester,
  ) async {
    phoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: HomeScreen(email: 'student@example.com', onLogout: () async {}),
      ),
    );
    await tap(tester, find.byTooltip('Cart'));
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Choose pickup time'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tap(tester, find.text('Chicken Sandwich'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.text('Add to cart'));
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 2);
    await tap(tester, find.byTooltip('Cart'));
    expect(find.text('Chicken Sandwich'), findsOneWidget);
    expect(find.text('Total · EGP 170'), findsOneWidget);

    await tap(tester, find.byTooltip('Increase Chicken Sandwich'));
    expect(find.text('Total · EGP 255'), findsOneWidget);
    await tap(tester, find.byTooltip('Decrease Chicken Sandwich'));
    expect(find.text('Total · EGP 170'), findsOneWidget);
    await tap(tester, find.byTooltip('Remove Chicken Sandwich'));
    expect(find.text('Your cart is empty'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 0);

    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.byTooltip('Cart'));
    await tap(tester, find.byTooltip('Decrease Chicken Sandwich'));
    expect(find.text('Your cart is empty'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Back'));
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 0);
  });

  testWidgets('Checkout, orders, tab changes, and logout work together', (
    tester,
  ) async {
    phoneSize(tester);
    await tester.pumpWidget(CampusEatsApp(auth: TestAuth()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'team@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tap(tester, find.text('Log in'));
    await tap(tester, find.text('Orders'));
    expect(find.text('No orders yet'), findsOneWidget);
    await tap(tester, find.text('Home'));

    await tap(tester, find.text('Chicken Sandwich'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.byTooltip('Back'));
    await tap(tester, find.text('Cheese Croissant'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.byTooltip('Cart'));
    expect(find.text('Total · EGP 130'), findsOneWidget);
    await tap(tester, find.text('Choose pickup time'));
    await tap(tester, find.text('Place order'));
    expect(find.text('Please choose a pickup time'), findsOneWidget);

    // Cancelling checkout keeps both items in the cart.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Total · EGP 130'), findsOneWidget);
    await tap(tester, find.text('Choose pickup time'));
    await choosePickup(tester);
    await tap(tester, find.text('Place order'));
    expect(find.byType(ConfirmationScreen), findsOneWidget);
    expect(find.text('Demo order #1'), findsOneWidget);
    expect(find.text('1 × Chicken Sandwich'), findsOneWidget);
    expect(find.text('1 × Cheese Croissant'), findsOneWidget);
    await tap(tester, find.text('View orders'));
    expect(find.text('Order #1'), findsOneWidget);
    expect(find.text('EGP 130'), findsOneWidget);
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 0);
    expect(find.byType(DetailsScreen, skipOffstage: false), findsNothing);
    expect(find.byType(CartScreen, skipOffstage: false), findsNothing);
    expect(find.byType(CheckoutScreen, skipOffstage: false), findsNothing);

    // A second order can start from the Home cart icon.
    await tap(tester, find.text('Home'));
    await tap(tester, find.text('Chicken Sandwich'));
    await tap(tester, find.text('Add to cart'));
    await tap(tester, find.byTooltip('Back'));
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 1);
    await tap(tester, find.byTooltip('Cart'));
    await tap(tester, find.text('Choose pickup time'));
    await choosePickup(tester);
    await tap(tester, find.text('Place order'));
    expect(find.text('Demo order #2'), findsOneWidget);
    await tap(tester, find.text('Back to menu'));
    expect(find.text('On the menu'), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(HomeScreen))).canPop(),
      isFalse,
    );
    await tap(tester, find.text('Orders'));
    expect(find.text('Order #2'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Order #1'), 150);
    expect(find.text('EGP 130'), findsOneWidget);

    await tap(tester, find.text('Profile'));
    expect(find.text('team@example.com'), findsOneWidget);
    await tap(tester, find.text('Log out'));
    expect(find.text('Log in'), findsOneWidget);
    expect(find.byType(HomeScreen, skipOffstage: false), findsNothing);
    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tap(tester, find.text('Log in'));
    expect(tester.widget<CartButton>(find.byType(CartButton)).count, 0);
    await tap(tester, find.text('Orders'));
    expect(find.text('No orders yet'), findsOneWidget);
  });
}
