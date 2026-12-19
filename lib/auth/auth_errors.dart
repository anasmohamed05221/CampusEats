import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(FirebaseAuthException error) {
  final code = error.code;
  if (code == 'invalid-credential' ||
      code == 'wrong-password' ||
      code == 'user-not-found') {
    return 'Email or password is incorrect.';
  }
  if (code == 'email-already-in-use') {
    return 'An account already exists for this email.';
  }
  if (code == 'weak-password') {
    return 'Use a stronger password with at least 6 characters.';
  }
  if (code == 'invalid-email') return 'Please enter a valid email.';
  if (code == 'network-request-failed') {
    return 'Check your internet connection and try again.';
  }
  if (code == 'too-many-requests') {
    return 'Too many attempts. Please wait and try again.';
  }
  if (code == 'user-disabled') return 'This account has been disabled.';
  if (code == 'operation-not-allowed') {
    return 'Email/password sign-in is not enabled yet.';
  }
  return 'Something went wrong. Please try again.';
}
