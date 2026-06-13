import 'package:uuid/uuid.dart';

final _uuid = Uuid();

/// Represents a markdown file with metadata and content.
///
/// This is the data transfer object (DTO) used in the data layer.
/// Immutable by design — use [copyWith] for modifications.
class MarkdownFile {
  final String id;
  final String? path;
  final String name;
  final String content;
  final DateTime? lastModified;
  final int size;
  final bool hasUnsavedChanges;
  final String encoding;

  const MarkdownFile({
    required this.id,
    this.path,
    required this.name,
    required this.content,
    this.lastModified,
    required this.size,
    required this.hasUnsavedChanges,
    this.encoding = 'utf-8',
  });

  /// Creates a new empty [MarkdownFile] with generated ID.
  factory MarkdownFile.empty() {
    return MarkdownFile(
      id: _uuid.v4(),
      name: 'Untitled.md',
      content: '',
      size: 0,
      hasUnsavedChanges: false,
    );
  }

  /// Creates a [MarkdownFile] from loaded file data.
  factory MarkdownFile.fromFile({
    required String path,
    required String name,
    required String content,
    required DateTime lastModified,
    String encoding = 'utf-8',
  }) {
    return MarkdownFile(
      id: _uuid.v4(),
      path: path,
      name: name,
      content: content,
      lastModified: lastModified,
      size: content.length,
      hasUnsavedChanges: false,
      encoding: encoding,
    );
  }

  /// Returns a copy with the given fields replaced.
  MarkdownFile copyWith({
    String? id,
    String? path,
    String? name,
    String? content,
    DateTime? lastModified,
    int? size,
    bool? hasUnsavedChanges,
    String? encoding,
  }) {
    return MarkdownFile(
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarkdownFile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          path == other.path &&
          name == other.name &&
          content == other.content &&
          lastModified == other.lastModified &&
          size == other.size &&
          hasUnsavedChanges == other.hasUnsavedChanges &&
          encoding == other.encoding;

  @override
  int get hashCode => Object.hash(
    id,
    path,
    name,
    content,
    lastModified,
    size,
    hasUnsavedChanges,
    encoding,
  );

  @override
  String toString() =>
      'MarkdownFile(id: $id, name: $name, path: $path, size: $size, '
      'hasUnsavedChanges: $hasUnsavedChanges)';
}
