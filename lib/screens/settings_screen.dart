import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_spacing.dart';
import '../providers/settings_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/common_widgets.dart';

// Page 12, Settings: dark mode and notifications (saved with SharedPreferences),
// account email and logout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.watch<UserProvider>();

    return PageContent(title: 'Settings', children: [
      // Dark mode row. The provider changes the theme and saves the choice.
      Card(
        child: ListTile(
          leading: const Icon(Icons.dark_mode),
          title: const Text('Dark mode'),
          trailing: Switch(
            value: settings.darkMode,
            onChanged: (bool value) => context.read<SettingsProvider>().setDarkMode(value),
          ),
        ),
      ),
      // Notifications row (only the choice is saved for now).
      Card(
        child: ListTile(
          leading: const Icon(Icons.notifications),
          title: const Text('Notifications'),
          trailing: Switch(
            value: settings.notifications,
            onChanged: (bool value) => context.read<SettingsProvider>().setNotifications(value),
          ),
        ),
      ),
      // Account info: the email of the logged-in user.
      Card(
        child: ListTile(
          leading: const Icon(Icons.person),
          title: const Text('Account info'),
          subtitle: Text(user.email),
        ),
      ),
      const SizedBox(height: AppSpacing.large),
      // Logout: AuthGate sees the user is gone and shows Welcome.
      ActionButton('Logout', onPressed: () => context.read<UserProvider>().logOut()),
    ]);
  }
}
