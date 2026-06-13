/// Application-wide constants.
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'MLEdit';
  static const String appVersion = '1.0.0';

  // File constraints
  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const int warningFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> supportedExtensions = ['.md', '.markdown'];

  // Auto-save
  static const int defaultAutoSaveIntervalSeconds = 30;
  static const int minAutoSaveIntervalSeconds = 5;
  static const int maxAutoSaveIntervalSeconds = 300;

  // Window defaults
  static const double defaultWindowWidth = 1200;
  static const double defaultWindowHeight = 800;
  static const double minWindowWidth = 600;
  static const double minWindowHeight = 400;

  // Editor
  static const double defaultFontSize = 14.0;
  static const double minFontSize = 8.0;
  static const double maxFontSize = 32.0;
  static const String defaultFontFamily = 'JetBrains Mono';

  // Storage keys
  static const String recentFilesKey = 'recent_files';
  static const String settingsKey = 'app_settings';

  // Max recent files
  static const int maxRecentFiles = 10;
}
