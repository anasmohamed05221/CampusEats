import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/main.dart';
import 'package:campuseats/screens/home_screen.dart';
import 'package:campuseats/screens/login_screen.dart';
import 'package:campuseats/screens/register_screen.dart';
import 'package:campuseats/screens/verify_email_screen.dart';

import 'cart_flow_test.dart' as guide;
import 'test_auth.dart';

Future<void> openApp(WidgetTester tester, TestAuth auth) async {
  guide.phoneSize(tester);
  await tester.pumpWidget(CampusEatsApp(auth: auth));
  await tester.pumpAndSettle();
}

Future<void> fillLogin(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'student@example.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), '123456');
  await guide.tap(tester, find.text('Log in'));
}

void main() {
  testWidgets('Rejected credentials stay on Login and allow retry', (
    tester,
  ) async {
    final auth = TestAuth();
    auth.signInError = FirebaseAuthException(code: 'invalid-credential');
    await openApp(tester, auth);
    await fillLogin(tester);
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );
    auth.signInError = null;
    await guide.tap(tester, find.text('Log in'));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Network failures show a helpful error', (tester) async {
    final auth = TestAuth();
    auth.signInError = FirebaseAuthException(code: 'network-request-failed');
    await openApp(tester, auth);
    await fillLogin(tester);
    expect(
      find.text('Check your internet connection and try again.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Registration requires matching passwords', (tester) async {
    final auth = TestAuth(verifyEmailAutomatically: false);
    await openApp(tester, auth);
    await guide.tap(tester, find.text('Create account'));
    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), '654321');
    await guide.tap(tester, find.text('Register'));
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('Existing email errors do not create a session', (tester) async {
    final auth = TestAuth();
    auth.registrationError = FirebaseAuthException(
      code: 'email-already-in-use',
    );
    await openApp(tester, auth);
    await guide.tap(tester, find.text('Create account'));
    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), '123456');
    await guide.tap(tester, find.text('Register'));
    expect(
      find.text('An account already exists for this email.'),
      findsOneWidget,
    );
    expect(auth.currentUser, isNull);
  });

  testWidgets('New accounts must verify before reaching the menu', (
    tester,
  ) async {
    final auth = TestAuth(verifyEmailAutomatically: false);
    await openApp(tester, auth);
    await guide.tap(tester, find.text('Create account'));
    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.enterText(find.byType(TextFormField).at(2), '123456');
    await guide.tap(tester, find.text('Register'));
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(RegisterScreen, skipOffstage: false), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
    expect(
      find.text('Verification email sent. Check your inbox and spam folder.'),
      findsOneWidget,
    );
    await guide.tap(tester, find.text('I have verified my email'));
    expect(
      find.text(
        'Your email is not verified yet. Open the link first, then check again.',
      ),
      findsOneWidget,
    );
    expect(find.byType(HomeScreen), findsNothing);

    final user = auth.currentUser!;
    auth.mockUser = MockUser(
      uid: user.uid,
      email: user.email,
      isEmailVerified: true,
    );
    await guide.tap(tester, find.text('I have verified my email'));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(VerifyEmailScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('A remembered unverified user cannot bypass verification', (
    tester,
  ) async {
    final auth = TestAuth(
      signedIn: true,
      mockUser: MockUser(
        uid: 'unverified',
        email: 'new@example.com',
        isEmailVerified: false,
      ),
    );
    await openApp(tester, auth);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    await guide.tap(tester, find.text('Back to login'));
    expect(auth.currentUser, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'Remembered users reach Home and sign-out clears private routes',
    (tester) async {
      final auth = TestAuth(
        signedIn: true,
        mockUser: MockUser(
          uid: 'student',
          email: 'student@example.com',
          isEmailVerified: true,
        ),
      );
      await openApp(tester, auth);
      expect(find.byType(HomeScreen), findsOneWidget);
      await guide.tap(tester, find.text('Chicken Sandwich'));
      await guide.tap(tester, find.text('Add to cart'));
      await guide.tap(tester, find.byTooltip('Cart'));
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen, skipOffstage: false), findsNothing);
      expect(find.text('Your cart'), findsNothing);
      expect(find.byType(BackButton), findsNothing);
    },
  );

  testWidgets('Failed logout keeps the session and can be retried', (
    tester,
  ) async {
    final auth = TestAuth(
      signedIn: true,
      mockUser: MockUser(email: 'student@example.com'),
    );
    await openApp(tester, auth);
    await guide.tap(tester, find.text('Profile'));
    auth.signOutError = FirebaseAuthException(code: 'network-request-failed');
    await guide.tap(tester, find.text('Log out'));
    expect(
      find.text('Check your internet connection and try again.'),
      findsOneWidget,
    );
    expect(auth.currentUser, isNotNull);
    auth.signOutError = null;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await guide.tap(tester, find.text('Log out'));
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
