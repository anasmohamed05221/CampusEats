import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

// Test-only auth. Production screens receive the real Firebase instance.
class TestAuth extends MockFirebaseAuth {
  FirebaseAuthException? signInError;
  FirebaseAuthException? registrationError;
  FirebaseAuthException? signOutError;

  TestAuth({super.verifyEmailAutomatically, super.signedIn, super.mockUser});

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;
    mockUser = MockUser(uid: email, email: email);
    return super.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (registrationError != null) throw registrationError!;
    return super.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) throw signOutError!;
    return super.signOut();
  }
}
