import 'dart:io';

import '../models/markdown_file.dart';
import '../services/file_service.dart';
import 'file_repository.dart';

/// Concrete implementation of [FileRepository].
///
/// Delegates low-level I/O to [FileService] and handles
/// data transformation between raw file data and domain models.
class FileRepositoryImpl implements FileRepository {
  final FileService _fileService;

  FileRepositoryImpl(this._fileService);

  @override
  Future<MarkdownFile> openFile(String filePath) async {
    try {
      final content = await _fileService.readFile(filePath);
      final lastModified = await _fileService.getLastModified(filePath);
      final fileName = _fileService.getFileName(filePath);

      return MarkdownFile.fromFile(
        path: filePath,
        name: fileName,
        content: content,
        lastModified: lastModified,
      );
    } on FileSystemException catch (e) {
      throw FileRepositoryException('Failed to open file: ${e.message}', e);
    } catch (e) {
      throw FileRepositoryException('Unexpected error opening file: $e');
    }
  }

  @override
  Future<void> saveFile(MarkdownFile markdownFile) async {
    if (markdownFile.path == null) {
      throw FileRepositoryException(
        'Cannot save file without a path. Use saveFileAs instead.',
      );
    }
    try {
      await _fileService.writeFile(markdownFile.path!, markdownFile.content);
    } on FileSystemException catch (e) {
      throw FileRepositoryException('Failed to save file: ${e.message}', e);
    } catch (e) {
      throw FileRepositoryException('Unexpected error saving file: $e');
    }
  }

  @override
  Future<void> saveFileAs(MarkdownFile markdownFile, String newPath) async {
    try {
      await _fileService.writeFile(newPath, markdownFile.content);
    } on FileSystemException catch (e) {
      throw FileRepositoryException('Failed to save file: ${e.message}', e);
    } catch (e) {
      throw FileRepositoryException('Unexpected error saving file: $e');
    }
  }

  @override
  MarkdownFile createNewFile() {
    return MarkdownFile.empty();
  }

  @override
  Future<void> deleteFile(String filePath) async {
    try {
      await _fileService.deleteFile(filePath);
    } on FileSystemException catch (e) {
      throw FileRepositoryException('Failed to delete file: ${e.message}', e);
    } catch (e) {
      throw FileRepositoryException('Unexpected error deleting file: $e');
    }
  }

  @override
  Future<bool> fileExists(String filePath) async {
    return _fileService.fileExists(filePath);
  }

  @override
  Future<int> getFileSize(String filePath) async {
    try {
      return await _fileService.getFileSize(filePath);
    } on FileSystemException catch (e) {
      throw FileRepositoryException('Failed to get file size: ${e.message}', e);
    }
  }
}

/// Exception thrown by [FileRepositoryImpl] operations.
class FileRepositoryException implements Exception {
  final String message;
  final Object? cause;

  FileRepositoryException(this.message, [this.cause]);

  @override
  String toString() => 'FileRepositoryException: $message';
}
