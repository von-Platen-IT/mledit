import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Application theme configuration.
///
/// Provides light and dark themes using Material Design 3 with
/// Google Fonts typography and desktop-appropriate styling.
class AppTheme {
  AppTheme._();

  // ─── Color Palette ─────────────────────────────────────────────

  // Light theme colors
  static const Color _lightPrimary = Color(0xFF1565C0);
  static const Color _lightOnPrimary = Color(0xFFFFFFFF);
  static const Color _lightSurface = Color(0xFFFAFAFA);
  static const Color _lightOnSurface = Color(0xFF1C1B1F);
  static const Color _lightSurfaceVariant = Color(0xFFE7E0EC);
  static const Color _lightBackground = Color(0xFFFFFFFF);
  static const Color _lightEditorBg = Color(0xFFFFFFFF);
  static const Color _lightStatusBg = Color(0xFFF5F5F5);

  // Dark theme colors
  static const Color _darkPrimary = Color(0xFF90CAF9);
  static const Color _darkOnPrimary = Color(0xFF003258);
  static const Color _darkSurface = Color(0xFF1E1E1E);
  static const Color _darkOnSurface = Color(0xFFE6E1E5);
  static const Color _darkSurfaceVariant = Color(0xFF49454F);
  static const Color _darkBackground = Color(0xFF121212);
  static const Color _darkEditorBg = Color(0xFF1E1E1E);
  static const Color _darkStatusBg = Color(0xFF252525);

  // ─── Text Styles ───────────────────────────────────────────────

  static TextStyle _editorTextStyle({required bool isDark}) {
    return GoogleFonts.jetBrainsMono(
      fontSize: 14,
      color: isDark ? _darkOnSurface : _lightOnSurface,
      height: 1.6,
    );
  }

  static TextStyle _uiTextStyle({required bool isDark}) {
    return GoogleFonts.inter(
      fontSize: 13,
      color: isDark ? _darkOnSurface : _lightOnSurface,
    );
  }

  // ─── Light Theme ───────────────────────────────────────────────

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: _lightPrimary,
        onPrimary: _lightOnPrimary,
        surface: _lightSurface,
        onSurface: _lightOnSurface,
        surfaceContainerHighest: _lightSurfaceVariant,
      ),
      scaffoldBackgroundColor: _lightBackground,
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: _lightSurface,
        foregroundColor: _lightOnSurface,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _lightOnSurface,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
        thickness: 1,
        space: 1,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStateProperty.all(_lightSurface),
          elevation: WidgetStateProperty.all(2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _lightSurface,
        contentTextStyle: _uiTextStyle(isDark: false),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _lightSurface,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _lightOnSurface,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: GoogleFonts.inter(fontSize: 12),
      ),
    );
  }

  // ─── Dark Theme ────────────────────────────────────────────────

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: _darkPrimary,
        onPrimary: _darkOnPrimary,
        surface: _darkSurface,
        onSurface: _darkOnSurface,
        surfaceContainerHighest: _darkSurfaceVariant,
      ),
      scaffoldBackgroundColor: _darkBackground,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: _darkSurface,
        foregroundColor: _darkOnSurface,
        elevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _darkOnSurface,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3C3C3C),
        thickness: 1,
        space: 1,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStateProperty.all(_darkSurface),
          elevation: WidgetStateProperty.all(2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _darkSurfaceVariant,
        contentTextStyle: _uiTextStyle(isDark: true),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _darkSurface,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _darkOnSurface,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: GoogleFonts.inter(fontSize: 12),
      ),
    );
  }

  // ─── Editor-specific Styles ────────────────────────────────────

  /// Returns the editor text style for the given brightness.
  static TextStyle editorTextStyle(Brightness brightness) {
    return _editorTextStyle(isDark: brightness == Brightness.dark);
  }

  /// Returns the editor background color for the given brightness.
  static Color editorBackgroundColor(Brightness brightness) {
    return brightness == Brightness.dark ? _darkEditorBg : _lightEditorBg;
  }

  /// Returns the status bar background color for the given brightness.
  static Color statusBarBackgroundColor(Brightness brightness) {
    return brightness == Brightness.dark ? _darkStatusBg : _lightStatusBg;
  }

  /// Returns the status bar text style for the given brightness.
  static TextStyle statusTextStyle(Brightness brightness) {
    return GoogleFonts.inter(
      fontSize: 12,
      color: brightness == Brightness.dark
          ? _darkOnSurface.withValues(alpha: 0.7)
          : _lightOnSurface.withValues(alpha: 0.7),
    );
  }
}
