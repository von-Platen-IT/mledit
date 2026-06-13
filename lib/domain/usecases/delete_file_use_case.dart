import '../../data/repositories/file_repository.dart';
import '../../data/services/recent_files_service.dart';

/// Use case for deleting a markdown file from disk.
///
/// Orchestrates file deletion and removal from recent files list.
class DeleteFileUseCase {
  final FileRepository _fileRepository;
  final RecentFilesService _recentFilesService;

  DeleteFileUseCase(this._fileRepository, this._recentFilesService);

  /// Executes the deletion of the file at [filePath].
  ///
  /// Also removes the file from the recent files list.
  /// Throws [DeleteFileException] on failure.
  Future<void> execute(String filePath) async {
    try {
      await _fileRepository.deleteFile(filePath);
      await _recentFilesService.removeRecentFile(filePath);
    } catch (e) {
      throw DeleteFileException('Failed to delete file: $e');
    }
  }
}

/// Exception specific to the DeleteFile use case.
class DeleteFileException implements Exception {
  final String message;
  DeleteFileException(this.message);

  @override
  String toString() => 'DeleteFileException: $message';
}
