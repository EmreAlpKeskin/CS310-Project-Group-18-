// Lexicodeck - CS310 Group 18, Step 3
// Data: Firebase Authentication + Cloud Firestore. State: Provider.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';
import 'providers/user_provider.dart';
import 'providers/card_provider.dart';
import 'providers/deck_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/stats_provider.dart';
import 'screens/main_screen.dart';
import 'screens/welcome_screen.dart';

// The app starts here.
void main() async {
  // Needed before using any plugin in main().
  WidgetsFlutterBinding.ensureInitialized();
  // Connects to our Firebase project (reads android/app/google-services.json).
  await Firebase.initializeApp();
  runApp(
    // MultiProvider: these objects are shared by every page of the app.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => DeckProvider()),
        ChangeNotifierProvider(create: (_) => CardProvider()),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const LexicodeckApp(),
    ),
  );
}

// The whole app. It watches SettingsProvider, so the theme changes right away.
class LexicodeckApp extends StatelessWidget {
  const LexicodeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkMode = context.watch<SettingsProvider>().darkMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lexicodeck',
      theme: ThemeData(
        fontFamily: AppTextStyles.font,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        fontFamily: AppTextStyles.font,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const AuthGate(),
    );
  }
}

// AuthGate: picks the first page from the login state.
// Logged out -> Welcome. Logged in -> MainScreen (Home and the bottom bar).
// When the user logs in or out, UserProvider notifies and this redraws.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<UserProvider>();
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isLoggedIn ? const MainScreen() : const WelcomeScreen();
  }
}
