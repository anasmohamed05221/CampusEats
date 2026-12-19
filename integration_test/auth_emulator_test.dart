import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:campuseats/main.dart';
import 'package:campuseats/screens/home_screen.dart';
import 'package:campuseats/screens/login_screen.dart';
import 'package:campuseats/screens/verify_email_screen.dart';

Future<void> tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 150);
  }
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

// The local emulator exposes verification links instead of sending real emails.
Future<String> verificationCode(String email) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(
      Uri.parse(
        'http://127.0.0.1:9099/emulator/v1/projects/demo-campuseats/oobCodes',
      ),
    );
    final response = await request.close();
    final body = jsonDecode(await utf8.decoder.bind(response).join());
    final codes = body['oobCodes'] as List;
    final code = codes.lastWhere((value) => value['email'] == email);
    return code['oobCode'] as String;
  } finally {
    client.close();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Real Firebase SDK registers, verifies, signs in and signs out', (
    tester,
  ) async {
    final app = await Firebase.initializeApp(demoProjectId: 'demo-campuseats');
    final auth = FirebaseAuth.instanceFor(app: app);
    await auth.useAuthEmulator('127.0.0.1', 9099);
    await auth.signOut();
    final email =
        'student-${DateTime.now().microsecondsSinceEpoch}@example.com';
    const password = 'Campus123!';

    await tester.pumpWidget(CampusEatsApp(auth: auth));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Create account'));
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.enterText(find.byType(TextFormField).at(2), password);
    await tap(tester, find.text('Register'));
    expect(find.byType(VerifyEmailScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    await tap(tester, find.text('I have verified my email'));
    expect(find.byType(HomeScreen), findsNothing);

    await auth.applyActionCode(await verificationCode(email));
    await tap(tester, find.text('I have verified my email'));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(auth.currentUser!.emailVerified, isTrue);
    await tap(tester, find.text('Profile'));
    expect(find.text(email), findsOneWidget);
    await tap(tester, find.text('Log out'));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(auth.currentUser, isNull);

    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), 'Wrong123!');
    await tap(tester, find.text('Log in'));
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tap(tester, find.text('Log in'));
    expect(find.byType(HomeScreen), findsOneWidget);

    // Rebuild the app without signing out; the SDK restores the signed-in user.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(CampusEatsApp(auth: auth));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await auth.currentUser!.delete();
    await auth.signOut();
    await tester.pumpAndSettle();
  });
}
