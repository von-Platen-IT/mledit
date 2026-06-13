import 'dart:convert';

/// Application configuration and preferences.
///
/// Immutable data class — use [copyWith] for modifications.
class AppSettings {
  final String theme;
  final double fontSize;
  final String fontFamily;
  final bool autoSave;
  final int autoSaveInterval;
  final bool showPreview;
  final double? windowWidth;
  final double? windowHeight;
  final double? windowX;
  final double? windowY;

  const AppSettings({
    this.theme = 'system',
    this.fontSize = 14.0,
    this.fontFamily = 'JetBrains Mono',
    this.autoSave = true,
    this.autoSaveInterval = 30,
    this.showPreview = false,
    this.windowWidth,
    this.windowHeight,
    this.windowX,
    this.windowY,
  });

  /// Default settings factory.
  factory AppSettings.defaults() => const AppSettings();

  /// Returns a copy with the given fields replaced.
  AppSettings copyWith({
    String? theme,
    double? fontSize,
    String? fontFamily,
    bool? autoSave,
    int? autoSaveInterval,
    bool? showPreview,
    double? windowWidth,
    double? windowHeight,
    double? windowX,
    double? windowY,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      autoSave: autoSave ?? this.autoSave,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
      showPreview: showPreview ?? this.showPreview,
      windowWidth: windowWidth ?? this.windowWidth,
      windowHeight: windowHeight ?? this.windowHeight,
      windowX: windowX ?? this.windowX,
      windowY: windowY ?? this.windowY,
    );
  }

  /// Serializes to JSON-compatible Map.
  Map<String, dynamic> toJson() {
    return {
      'theme': theme,
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'autoSave': autoSave,
      'autoSaveInterval': autoSaveInterval,
      'showPreview': showPreview,
      'windowWidth': windowWidth,
      'windowHeight': windowHeight,
      'windowX': windowX,
      'windowY': windowY,
    };
  }

  /// Deserializes from JSON Map.
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      theme: json['theme'] as String? ?? 'system',
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 14.0,
      fontFamily: json['fontFamily'] as String? ?? 'JetBrains Mono',
      autoSave: json['autoSave'] as bool? ?? true,
      autoSaveInterval: json['autoSaveInterval'] as int? ?? 30,
      showPreview: json['showPreview'] as bool? ?? false,
      windowWidth: (json['windowWidth'] as num?)?.toDouble(),
      windowHeight: (json['windowHeight'] as num?)?.toDouble(),
      windowX: (json['windowX'] as num?)?.toDouble(),
      windowY: (json['windowY'] as num?)?.toDouble(),
    );
  }

  /// Serializes to JSON string.
  String toJsonString() => jsonEncode(toJson());

  /// Deserializes from JSON string.
  factory AppSettings.fromJsonString(String jsonStr) {
    return AppSettings.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          theme == other.theme &&
          fontSize == other.fontSize &&
          fontFamily == other.fontFamily &&
          autoSave == other.autoSave &&
          autoSaveInterval == other.autoSaveInterval &&
          showPreview == other.showPreview &&
          windowWidth == other.windowWidth &&
          windowHeight == other.windowHeight &&
          windowX == other.windowX &&
          windowY == other.windowY;

  @override
  int get hashCode => Object.hash(
    theme,
    fontSize,
    fontFamily,
    autoSave,
    autoSaveInterval,
    showPreview,
    windowWidth,
    windowHeight,
    windowX,
    windowY,
  );

  @override
  String toString() =>
      'AppSettings(theme: $theme, fontSize: $fontSize, autoSave: $autoSave, '
      'showPreview: $showPreview)';
}
