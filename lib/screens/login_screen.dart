// Page 2, Log In: email and password, logs in with Firebase.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_spacing.dart';
import '../providers/user_provider.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); // lets us check the form
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false; // true while waiting for Firebase

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Log In button: check the form, then ask Firebase.
  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final error = await context.read<UserProvider>().logIn(
          _emailController.text.trim(),
          _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error); // e.g. "Wrong email or password."
    } else {
      // Close this page. AuthGate under it now shows Home.
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: PageContent(title: 'Log In', children: [
        const SizedBox(height: 35),
        InputBox('Email',
            hint: 'example@email.com',
            controller: _emailController,
            keyboard: TextInputType.emailAddress,
            validator: emailField),
        InputBox('Password', controller: _passwordController, password: true, validator: requiredField),
        const SizedBox(height: AppSpacing.page),
        ActionButton('Log Into Account', busy: _busy, onPressed: _logIn),
      ]),
    );
  }
}
