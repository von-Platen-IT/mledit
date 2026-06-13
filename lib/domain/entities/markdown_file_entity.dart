import '../../data/models/markdown_file.dart';

/// Domain entity representing a markdown file for business logic.
///
/// This is the business-logic representation, separated from the
/// data model. Contains computed properties and validation logic.
class MarkdownFileEntity {
  final String id;
  final String? path;
  final String name;
  final String content;
  final DateTime? lastModified;
  final int size;
  final bool hasUnsavedChanges;
  final String encoding;

  const MarkdownFileEntity({
    required this.id,
    this.path,
    required this.name,
    required this.content,
    this.lastModified,
    required this.size,
    required this.hasUnsavedChanges,
    this.encoding = 'utf-8',
  });

  /// Creates an entity from a [MarkdownFile] data model.
  factory MarkdownFileEntity.fromModel(MarkdownFile model) {
    return MarkdownFileEntity(
      id: model.id,
      path: model.path,
      name: model.name,
      content: model.content,
      lastModified: model.lastModified,
      size: model.size,
      hasUnsavedChanges: model.hasUnsavedChanges,
      encoding: model.encoding,
    );
  }

  /// Converts this entity back to a [MarkdownFile] data model.
  MarkdownFile toModel() {
    return MarkdownFile(
      id: id,
      path: path,
      name: name,
      content: content,
      lastModified: lastModified,
      size: size,
      hasUnsavedChanges: hasUnsavedChanges,
      encoding: encoding,
    );
  }

  // --- Business logic computed properties ---

  /// Whether this file is new (has never been saved to disk).
  bool get isNew => path == null;

  /// Whether the file exceeds the warning size threshold (5 MB).
  bool get isLargeFile => size > 5 * 1024 * 1024;

  /// Whether the file exceeds the maximum allowed size (10 MB).
  bool get isTooLarge => size > 10 * 1024 * 1024;

  /// Word count of the content.
  int get wordCount {
    if (content.trim().isEmpty) return 0;
    return content.trim().split(RegExp(r'\s+')).length;
  }

  /// Line count of the content.
  int get lineCount {
    if (content.isEmpty) return 0;
    return '\n'.allMatches(content).length + 1;
  }

  /// Character count.
  int get characterCount => content.length;

  /// Returns a display-friendly title with unsaved indicator.
  String get displayTitle {
    final suffix = hasUnsavedChanges ? ' •' : '';
    return '$name$suffix';
  }

  /// Validates that the file path points to a markdown file.
  bool get isValidMarkdownPath {
    if (path == null) return true; // New file, path not yet assigned
    final lower = path!.toLowerCase();
    return lower.endsWith('.md') || lower.endsWith('.markdown');
  }

  /// Returns a copy with the given fields replaced.
  MarkdownFileEntity copyWith({
    String? id,
    String? path,
    String? name,
    String? content,
    DateTime? lastModified,
    int? size,
    bool? hasUnsavedChanges,
    String? encoding,
  }) {
    return MarkdownFileEntity(
      id: id ?? this.id,
      path: path ?? this.path,
      name: name ?? this.name,
      content: content ?? this.content,
      lastModified: lastModified ?? this.lastModified,
      size: size ?? this.size,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
      encoding: encoding ?? this.encoding,
    );
  }
}
