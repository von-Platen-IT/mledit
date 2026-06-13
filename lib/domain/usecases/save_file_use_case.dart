import '../../data/models/markdown_file.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/services/recent_files_service.dart';

/// Use case for saving a markdown file.
///
/// Handles both save (existing path) and save-as (new path) operations.
/// Returns the updated [MarkdownFile] with cleared unsaved changes flag.
class SaveFileUseCase {
  final FileRepository _fileRepository;
  final RecentFilesService _recentFilesService;

  SaveFileUseCase(this._fileRepository, this._recentFilesService);

  /// Saves the file to its existing path.
  ///
  /// Throws [SaveFileException] if the file has no path assigned.
  /// Returns the updated [MarkdownFile] with [hasUnsavedChanges] set to false.
  Future<MarkdownFile> execute(MarkdownFile markdownFile) async {
    if (markdownFile.path == null) {
      throw SaveFileException(
        'File has no path. Use executeAs() for Save As functionality.',
      );
    }

    try {
      await _fileRepository.saveFile(markdownFile);

      // Track in recent files
      await _recentFilesService.addRecentFile(markdownFile.path!);

      // Return updated model with cleared unsaved changes
      return markdownFile.copyWith(
        hasUnsavedChanges: false,
        lastModified: DateTime.now(),
        size: markdownFile.content.length,
      );
    } catch (e) {
      throw SaveFileException('Failed to save file: $e');
    }
  }

  /// Saves the file to a new path (Save As).
  ///
  /// Returns the updated [MarkdownFile] with the new path and
  /// cleared unsaved changes flag.
  Future<MarkdownFile> executeAs(
    MarkdownFile markdownFile,
    String newPath,
  ) async {
    try {
      await _fileRepository.saveFileAs(markdownFile, newPath);

      // Track in recent files
      await _recentFilesService.addRecentFile(newPath);

      return markdownFile.copyWith(
        path: newPath,
        hasUnsavedChanges: false,
        lastModified: DateTime.now(),
        size: markdownFile.content.length,
      );
    } catch (e) {
      throw SaveFileException('Failed to save file: $e');
    }
  }
}

/// Exception specific to the SaveFile use case.
class SaveFileException implements Exception {
  final String message;
  SaveFileException(this.message);

  @override
  String toString() => 'SaveFileException: $message';
}
