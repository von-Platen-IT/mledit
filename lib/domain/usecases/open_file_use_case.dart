import '../../core/constants/app_constants.dart';
import '../../data/models/markdown_file.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/services/file_service.dart';
import '../../data/services/recent_files_service.dart';

/// Use case for opening a markdown file.
///
/// Orchestrates validation, file loading, and recent files tracking.
/// Returns the loaded [MarkdownFile] on success.
class OpenFileUseCase {
  final FileRepository _fileRepository;
  final FileService _fileService;
  final RecentFilesService _recentFilesService;

  OpenFileUseCase(
    this._fileRepository,
    this._fileService,
    this._recentFilesService,
  );

  /// Executes the file open operation.
  ///
  /// [filePath] — the absolute path to the file to open.
  /// Throws [OpenFileException] on validation or I/O errors.
  Future<MarkdownFile> execute(String filePath) async {
    // Validate file extension
    if (!_fileService.isMarkdownFile(filePath)) {
      throw OpenFileException(
        'Unsupported file format. Only .md and .markdown files are supported.',
      );
    }

    // Check file existence
    final exists = await _fileRepository.fileExists(filePath);
    if (!exists) {
      throw OpenFileException('File not found: $filePath');
    }

    // Check file size
    final fileSize = await _fileRepository.getFileSize(filePath);
    if (fileSize > AppConstants.maxFileSizeBytes) {
      throw OpenFileException(
        'File is too large (${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB). '
        'Maximum allowed size is ${AppConstants.maxFileSizeBytes ~/ (1024 * 1024)} MB.',
      );
    }

    // Open the file
    final markdownFile = await _fileRepository.openFile(filePath);

    // Track in recent files
    await _recentFilesService.addRecentFile(filePath);

    return markdownFile;
  }
}

/// Exception specific to the OpenFile use case.
class OpenFileException implements Exception {
  final String message;
  OpenFileException(this.message);

  @override
  String toString() => 'OpenFileException: $message';
}
