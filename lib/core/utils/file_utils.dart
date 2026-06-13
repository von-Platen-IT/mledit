import 'package:path/path.dart' as p;

/// Utility functions for file operations.
class FileUtils {
  FileUtils._();

  /// Checks if a file path has a markdown extension.
  static bool isMarkdownFile(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    return ext == '.md' || ext == '.markdown';
  }

  /// Extracts the file name without extension.
  static String getFileNameWithoutExtension(String filePath) {
    return p.basenameWithoutExtension(filePath);
  }

  /// Extracts the file name with extension.
  static String getFileName(String filePath) {
    return p.basename(filePath);
  }

  /// Returns the file extension (including dot).
  static String getExtension(String filePath) {
    return p.extension(filePath);
  }

  /// Returns the parent directory path.
  static String getParentPath(String filePath) {
    return p.dirname(filePath);
  }

  /// Joins path segments in a platform-independent way.
  static String joinPaths(String part1, [String? part2, String? part3]) {
    return p.join(part1, part2 ?? '', part3 ?? '');
  }

  /// Formats file size to human-readable string.
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
