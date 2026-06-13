import '../models/markdown_file.dart';

/// Abstract repository interface for file operations.
///
/// Defines the contract for file I/O, decoupling the domain layer
/// from the concrete implementation. This enables testability
/// through dependency injection.
abstract class FileRepository {
  /// Opens a markdown file from the given [filePath] and returns a [MarkdownFile].
  /// Throws [FileRepositoryException] on failure.
  Future<MarkdownFile> openFile(String filePath);

  /// Saves the [markdownFile] to disk.
  /// If the file has no path, throws [FileRepositoryException].
  Future<void> saveFile(MarkdownFile markdownFile);

  /// Saves the [markdownFile] to the specified [newPath] (Save As).
  Future<void> saveFileAs(MarkdownFile markdownFile, String newPath);

  /// Creates a new empty markdown file in memory (not saved to disk yet).
  MarkdownFile createNewFile();

  /// Deletes the file at [filePath] from disk.
  Future<void> deleteFile(String filePath);

  /// Checks whether a file exists at [filePath].
  Future<bool> fileExists(String filePath);

  /// Returns the file size in bytes for the given [filePath].
  Future<int> getFileSize(String filePath);
}
