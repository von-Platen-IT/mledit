import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

/// Service for persisting and loading application settings.
///
/// Uses SharedPreferences for local persistence.
class SettingsService {
  static const String _storageKey = 'app_settings';

  /// Loads the application settings from persistent storage.
  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr == null || jsonStr.isEmpty) {
        return AppSettings.defaults();
      }
      return AppSettings.fromJsonString(jsonStr);
    } catch (e) {
      return AppSettings.defaults();
    }
  }

  /// Saves the application settings to persistent storage.
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, settings.toJsonString());
  }
}
