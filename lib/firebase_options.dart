import 'package:firebase_core/firebase_core.dart';

// No cloud project is connected yet. FlutterFire CLI will replace this file
// with the real platform configuration when you run flutterfire configure.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Connect a Firebase project with flutterfire configure. '
      'See docs/FIREBASE_SETUP.md for the steps or local emulator mode.',
    );
  }
}
