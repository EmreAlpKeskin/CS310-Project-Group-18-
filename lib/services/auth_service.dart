import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// AuthService: all Firebase Authentication calls are here.
// Screens never call FirebaseAuth directly; they go through UserProvider.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // A stream that sends the user when they log in and null when they log out.
  Stream<User?> authChanges() => _auth.authStateChanges();

  // Log in with email and password.
  Future<void> logIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Create a new account, then make the user's Firestore document (users/{userId}).
  Future<void> signUp(String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = result.user;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'name': name,
      'email': email,
      'createdAt': DateTime.now(), // Firestore saves it as a date
    });
  }

  // Log out.
  Future<void> logOut() async {
    await _auth.signOut();
  }

  // Turns a Firebase error code into a message the user understands.
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      final code = error.code;
      if (code == 'invalid-email') return 'That email address is not valid.';
      if (code == 'user-not-found' || code == 'wrong-password' || code == 'invalid-credential') {
        return 'Wrong email or password.';
      }
      if (code == 'email-already-in-use') return 'That email is already registered. Try logging in.';
      if (code == 'weak-password') return 'Password is too weak (use at least 6 characters).';
      if (code == 'too-many-requests') return 'Too many tries. Wait a bit and try again.';
      if (code == 'network-request-failed') return 'No internet connection.';
      return error.message ?? 'Something went wrong ($code).';
    }
    return 'Something went wrong. Please try again.';
  }
}
