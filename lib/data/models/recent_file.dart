import 'dart:convert';

/// Recently opened markdown file entry for quick access.
///
/// Immutable data class — use [copyWith] for modifications.
class RecentFile {
  final String path;
  final String name;
  final DateTime lastOpened;
  final bool exists;

  const RecentFile({
    required this.path,
    required this.name,
    required this.lastOpened,
    this.exists = true,
  });

  /// Returns a copy with the given fields replaced.
  RecentFile copyWith({
    String? path,
    String? name,
    DateTime? lastOpened,
    bool? exists,
  }) {
    return RecentFile(
      path: path ?? this.path,
      name: name ?? this.name,
      lastOpened: lastOpened ?? this.lastOpened,
      exists: exists ?? this.exists,
    );
  }

  /// Serializes to JSON-compatible Map.
  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'name': name,
      'lastOpened': lastOpened.toIso8601String(),
      'exists': exists,
    };
  }

  /// Deserializes from JSON Map.
  factory RecentFile.fromJson(Map<String, dynamic> json) {
    return RecentFile(
      path: json['path'] as String,
      name: json['name'] as String,
      lastOpened: DateTime.parse(json['lastOpened'] as String),
      exists: json['exists'] as bool? ?? true,
    );
  }

  /// Serializes a list of [RecentFile] to JSON string.
  static String encodeList(List<RecentFile> files) {
    return jsonEncode(files.map((f) => f.toJson()).toList());
  }

  /// Deserializes a JSON string to list of [RecentFile].
  static List<RecentFile> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List<dynamic>;
    return list
        .map((item) => RecentFile.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentFile &&
          runtimeType == other.runtimeType &&
          path == other.path &&
          name == other.name &&
          lastOpened == other.lastOpened &&
          exists == other.exists;

  @override
  int get hashCode => Object.hash(path, name, lastOpened, exists);

  @override
  String toString() => 'RecentFile(path: $path, name: $name, exists: $exists)';
}
