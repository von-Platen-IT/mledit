import 'package:shared_preferences/shared_preferences.dart';
import '../models/recent_file.dart';
import 'file_service.dart';

/// Service for managing the list of recently opened files.
///
/// Persists the recent files list using SharedPreferences.
/// Thread-safe via async operations.
class RecentFilesService {
  static const String _storageKey = 'recent_files';
  static const int _maxRecentFiles = 10;

  final FileService _fileService;

  RecentFilesService(this._fileService);

  /// Loads the list of recently opened files from persistent storage.
  /// Verifies each file still exists on disk.
  Future<List<RecentFile>> loadRecentFiles() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr == null || jsonStr.isEmpty) {
        return [];
      }

      final files = RecentFile.decodeList(jsonStr);

      // Verify existence of each file concurrently
      final verifiedFiles = await Future.wait(
        files.map((f) async {
          final exists = await _fileService.fileExists(f.path);
          return f.copyWith(exists: exists);
        }),
      );

      return verifiedFiles;
    } catch (e) {
      return [];
    }
  }

  /// Adds a file to the recent files list.
  /// Moves the file to the top if it already exists.
  Future<void> addRecentFile(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    List<RecentFile> files = [];
    if (jsonStr != null && jsonStr.isNotEmpty) {
      files = RecentFile.decodeList(jsonStr);
    }

    // Remove existing entry for this path
    files.removeWhere((f) => f.path == filePath);

    // Add to the beginning
    files.insert(
      0,
      RecentFile(
        path: filePath,
        name: _fileService.getFileName(filePath),
        lastOpened: DateTime.now(),
      ),
    );

    // Trim to max count
    if (files.length > _maxRecentFiles) {
      files = files.sublist(0, _maxRecentFiles);
    }

    await prefs.setString(_storageKey, RecentFile.encodeList(files));
  }

  /// Removes a specific file from the recent files list.
  Future<void> removeRecentFile(String filePath) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null || jsonStr.isEmpty) return;

    final files = RecentFile.decodeList(jsonStr);
    files.removeWhere((f) => f.path == filePath);
    await prefs.setString(_storageKey, RecentFile.encodeList(files));
  }

  /// Clears the entire recent files list.
  Future<void> clearRecentFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
