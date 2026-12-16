import 'package:flutter/material.dart';

import '../app_spacing.dart';
import '../app_text_styles.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

// Page 1, Welcome: first page when nobody is logged in. Log in or Sign up.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Column(
              children: [
                // Local image from the assets/images folder.
                Image.asset('assets/images/cards_stack.png', height: 150),
                const SizedBox(height: AppSpacing.medium),
                const Text('lexicodeck', style: AppTextStyles.logo),
                const SizedBox(height: AppSpacing.small),
                const Text('Learn words, one card at a time.'),
                const SizedBox(height: 50),
                ActionButton('Log in', onPressed: () => openPage(context, const LoginScreen())),
                const SizedBox(height: 12),
                ActionButton('Sign up', onPressed: () => openPage(context, const SignUpScreen())),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
