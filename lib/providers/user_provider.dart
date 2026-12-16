import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

// UserProvider: knows who is logged in. Every screen can read it.
// When the user logs in or out, notifyListeners() rebuilds the screens.
class UserProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  StreamSubscription<User?>? _subscription;

  User? _user;
  bool _isLoading = true; // true until Firebase tells us if someone is logged in

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String get email => _user?.email ?? '';

  UserProvider() {
    // Firebase remembers the login, so a user who reopens the app stays logged in.
    _subscription = _service.authChanges().listen((user) {
      _user = user;
      _isLoading = false;
      notifyListeners();
    });
  }

  // Each method returns null if it worked, or an error message to show.
  Future<String?> logIn(String email, String password) async {
    try {
      await _service.logIn(email, password);
      return null;
    } catch (e) {
      return AuthService.errorMessage(e);
    }
  }

  Future<String?> signUp(String name, String email, String password) async {
    try {
      await _service.signUp(name, email, password);
      return null;
    } catch (e) {
      return AuthService.errorMessage(e);
    }
  }

  Future<void> logOut() async {
    await _service.logOut();
  }

  @override
  void dispose() {
    _subscription?.cancel(); // stop listening when the provider is removed
    super.dispose();
  }
}
