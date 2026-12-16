import 'package:flutter/material.dart';

import '../services/settings_service.dart';

// SettingsProvider: dark mode and notifications.
// The values are saved with SharedPreferences, so they come back after a restart.
class SettingsProvider extends ChangeNotifier {
  final SettingsService _service = SettingsService();

  bool _darkMode = false;
  bool _notifications = false;

  bool get darkMode => _darkMode;
  bool get notifications => _notifications;

  SettingsProvider() {
    _load();
  }

  // Read the saved values when the app starts.
  Future<void> _load() async {
    _darkMode = await _service.loadDarkMode();
    _notifications = await _service.loadNotifications();
    notifyListeners(); // the app redraws with the saved theme
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners(); // change the theme right away
    await _service.saveDarkMode(value); // and remember it
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    notifyListeners();
    await _service.saveNotifications(value);
  }
}
