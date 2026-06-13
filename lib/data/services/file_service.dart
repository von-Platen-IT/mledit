import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;

/// Low-level file I/O service.
///
/// Provides platform-agnostic file operations for markdown files.
/// All methods are async to keep the UI responsive.
class FileService {
  /// Reads the content of a file at [filePath].
  /// Throws [FileSystemException] if the file cannot be read.
  Future<String> readFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('File not found', filePath);
    }
    return file.readAsString(encoding: utf8);
  }

  /// Writes [content] to the file at [filePath].
  /// Creates the file if it doesn't exist.
  /// Throws [FileSystemException] on permission errors.
  Future<void> writeFile(String filePath, String content) async {
    final file = File(filePath);
    await file.writeAsString(content, encoding: utf8);
  }

  /// Checks whether a file exists at [filePath].
  Future<bool> fileExists(String filePath) async {
    return File(filePath).exists();
  }

  /// Deletes the file at [filePath].
  /// Throws [FileSystemException] if the file doesn't exist.
  Future<void> deleteFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('File not found for deletion', filePath);
    }
    await file.delete();
  }

  /// Returns the file size in bytes.
  /// Throws [FileSystemException] if the file doesn't exist.
  Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('File not found', filePath);
    }
    return file.length();
  }

  /// Returns the last modified timestamp.
  /// Throws [FileSystemException] if the file doesn't exist.
  Future<DateTime> getLastModified(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('File not found', filePath);
    }
    return file.lastModified();
  }

  /// Extracts the file name from a full path.
  String getFileName(String filePath) {
    return p.basename(filePath);
  }

  /// Checks if a file path has a markdown extension (.md, .markdown).
  bool isMarkdownFile(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    return ext == '.md' || ext == '.markdown';
  }

  /// Returns the parent directory path.
  String getParentDirectory(String filePath) {
    return p.dirname(filePath);
  }

  /// Scans a directory for markdown files (.md, .markdown).
  /// Returns a sorted list of absolute file paths.
  /// Throws [FileSystemException] if the directory doesn't exist.
  Future<List<String>> listMarkdownFiles(String directoryPath) async {
    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      throw FileSystemException('Directory not found', directoryPath);
    }
    final files = <String>[];
    await for (final entity in dir.list(recursive: false, followLinks: false)) {
      if (entity is File && isMarkdownFile(entity.path)) {
        files.add(entity.path);
      }
    }
    files.sort(
      (a, b) =>
          p.basename(a).toLowerCase().compareTo(p.basename(b).toLowerCase()),
    );
    return files;
  }
}
