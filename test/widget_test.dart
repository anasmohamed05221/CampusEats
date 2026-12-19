import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/main.dart';
import 'package:campuseats/screens/home_screen.dart';
import 'package:campuseats/screens/login_screen.dart';
import 'package:campuseats/theme/app_theme.dart';
import 'package:campuseats/data/menu_items.dart';
import 'package:campuseats/screens/details_screen.dart';

import 'test_auth.dart';

void main() {
  testWidgets('Every menu item opens its details and returns home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: HomeScreen(email: 'student@example.com', onLogout: () async {}),
      ),
    );

    for (final item in menuItems) {
      await tester.scrollUntilVisible(find.text(item.name), 100);
      await tester.tap(find.text(item.name));
      await tester.pumpAndSettle();

      expect(find.byType(DetailsScreen), findsOneWidget);
      expect(find.text(item.name), findsOneWidget);
      expect(find.text(item.description), findsOneWidget);
      expect(find.text('EGP ${item.price}'), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, item.imagePath);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('On the menu'), findsOneWidget);
      expect(find.byType(DetailsScreen), findsNothing);
      expect(
        Navigator.of(tester.element(find.byType(HomeScreen))).canPop(),
        isFalse,
      );
    }
  });

  testWidgets('Login validates input and toggles password visibility', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(CampusEatsApp(auth: TestAuth()));
    await tester.pumpAndSettle();
    final email = find.byType(TextFormField).at(0);
    final password = find.byType(TextFormField).at(1);
    final button = find.text('Log in');

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(find.text('login successful!'), findsNothing);

    await tester.enterText(email, 'student');
    await tester.enterText(password, '123');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);

    await tester.enterText(email, 'student@example.com');
    await tester.enterText(password, '123456');
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isFalse,
    );
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
      isTrue,
    );

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('login successful!'), findsOneWidget);
    expect(find.text('On the menu'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(find.byType(LoginScreen, skipOffstage: false), findsNothing);
    expect(
      Navigator.of(tester.element(find.byType(HomeScreen))).canPop(),
      isFalse,
    );
    expect(find.text('Please enter a valid email'), findsNothing);
    expect(find.text('Use at least 6 characters'), findsNothing);
  });

  testWidgets('Menu photos and text fit a narrow phone screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: HomeScreen(email: 'student@example.com', onLogout: () async {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chicken Sandwich'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Iced Latte'), 150);
    await tester.pumpAndSettle();
    expect(find.text('Iced Latte'), findsOneWidget);
    expect(find.text('EGP 55'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Validation keeps the form size and positions unchanged', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CampusEatsApp(auth: TestAuth()));
    await tester.pumpAndSettle();

    final email = find.byType(TextFormField).at(0);
    final password = find.byType(TextFormField).at(1);
    final button = find.byType(ElevatedButton);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    final emailRect = tester.getRect(email);
    final passwordRect = tester.getRect(password);
    final buttonRect = tester.getRect(button);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.getRect(email), emailRect);
    expect(tester.getRect(password), passwordRect);
    expect(tester.getRect(button), buttonRect);

    await tester.tap(email);
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(password));
    await tester.pumpAndSettle();
    expect(tester.getRect(email), emailRect);
    expect(tester.getRect(password), passwordRect);
    expect(tester.getRect(button), buttonRect);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });

  testWidgets('The login layout fits a phone screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(CampusEatsApp(auth: TestAuth()));
    await tester.pumpAndSettle();

    expect(
      find.image(
        const AssetImage('assets/branding/campuseats-lockup-color.png'),
      ),
      findsOneWidget,
    );
    expect(find.text('Your campus. Your next bite.'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
