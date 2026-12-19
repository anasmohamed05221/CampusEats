import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../data/firestore_store.dart';
import '../screens/login_screen.dart';
import '../screens/verify_email_screen.dart';
import '../theme/app_theme.dart';

class AuthGate extends StatefulWidget {
  final FirebaseAuth auth;

  final FirebaseFirestore? database;

  const AuthGate({super.key, required this.auth, this.database});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Create the stream once, rather than subscribing again on every rebuild.
  late final authChanges = widget.auth.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authChanges,
      builder: (context, snapshot) {
        final user = widget.auth.currentUser;
        Widget page;
        if (snapshot.connectionState == ConnectionState.waiting) {
          page = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          page = const Scaffold(
            body: Center(
              child: Text('Unable to restore your session. Restart the app.'),
            ),
          );
        } else if (user == null) {
          page = LoginScreen(auth: widget.auth);
        } else if (!user.emailVerified) {
          page = VerifyEmailScreen(
            auth: widget.auth,
            onVerified: () {
              setState(() {});
            },
          );
        } else {
          page = HomeScreen(
            email: user.email!,
            onLogout: widget.auth.signOut,
            store: widget.database == null
                ? null
                : FirestoreStore(database: widget.database!, uid: user.uid),
          );
        }

        return MaterialApp(
          // Changing the account or verification state also clears old routes.
          key: ValueKey('${user?.uid}:${user?.emailVerified}'),
          title: 'CampusEats',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: page,
        );
      },
    );
  }
}
