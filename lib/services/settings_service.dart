import 'package:shared_preferences/shared_preferences.dart';

// SettingsService: saves simple settings on the phone with SharedPreferences.
// They stay after the app is closed and opened again.
class SettingsService {
  static const _darkModeKey = 'darkMode';
  static const _notificationsKey = 'notifications';

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false; // false if never saved
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<bool> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsKey) ?? false;
  }

  Future<void> saveNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
  }
}
