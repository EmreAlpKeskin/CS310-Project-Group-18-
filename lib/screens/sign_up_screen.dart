// Page 3, Sign Up: makes a new Firebase account with name, email and password.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../widgets/common_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>(); // lets us check the form
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _busy = false; // true while waiting for Firebase

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // Checks that both passwords are the same.
  String? _samePassword(String? value) {
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return; // red errors are shown
    setState(() => _busy = true);
    final error = await context.read<UserProvider>().signUp(
          _nameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error); // e.g. "That email is already registered."
    } else {
      // Logged in: close this page, AuthGate under it now shows Home.
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: PageContent(title: 'Sign Up', children: [
        const SizedBox(height: 25),
        InputBox('Name', hint: 'Example Name', controller: _nameController, validator: requiredField),
        InputBox('Email',
            hint: 'example@email.com',
            controller: _emailController,
            keyboard: TextInputType.emailAddress,
            validator: emailField),
        InputBox('Password', password: true, controller: _passwordController, validator: requiredField),
        InputBox('Confirm Password', password: true, controller: _confirmController, validator: _samePassword),
        const SizedBox(height: 12),
        ActionButton('Create Account', busy: _busy, onPressed: _createAccount),
      ]),
    );
  }
}
