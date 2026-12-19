import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'auth/auth_gate.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    const useEmulator = bool.fromEnvironment('USE_AUTH_EMULATOR');
    final app = useEmulator
        ? await Firebase.initializeApp(demoProjectId: 'demo-campuseats')
        : await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
    final auth = FirebaseAuth.instanceFor(app: app);
    final database = FirebaseFirestore.instanceFor(app: app);
    if (useEmulator) {
      // Android's emulator reaches the host computer at 10.0.2.2.
      String host = const String.fromEnvironment('AUTH_EMULATOR_HOST');
      if (host.isEmpty) {
        host = '127.0.0.1';
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
          host = '10.0.2.2';
        }
      }
      await auth.useAuthEmulator(host, 9099);
      database.useFirestoreEmulator(host, 8080);
    }
    runApp(CampusEatsApp(auth: auth, database: database));
  } catch (error) {
    debugPrint('Firebase startup failed: $error');
    runApp(
      MaterialApp(
        theme: appTheme,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Could not start Firebase.\n\n'
                  'Check your connection and restart the app.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CampusEatsApp extends StatelessWidget {
  final FirebaseAuth auth;

  final FirebaseFirestore? database;

  const CampusEatsApp({super.key, required this.auth, this.database});

  @override
  Widget build(BuildContext context) {
    return AuthGate(auth: auth, database: database);
  }
}
