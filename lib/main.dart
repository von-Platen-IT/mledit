import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/providers/app_providers.dart';
import 'presentation/screens/main_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize window manager for desktop
  // Note: window_manager setup would go here for production
  // For now we rely on the default window behavior

  runApp(const ProviderScope(child: MLEditApp()));
}

/// Root application widget.
///
/// Configures theming, locale, and routes.
/// Uses Riverpod for reactive state management.
class MLEditApp extends ConsumerWidget {
  const MLEditApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'MLEdit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _resolveThemeMode(settings.theme),
      home: const MainScreen(),
    );
  }

  /// Resolves the string theme setting to Flutter's [ThemeMode].
  ThemeMode _resolveThemeMode(String theme) {
    switch (theme) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
