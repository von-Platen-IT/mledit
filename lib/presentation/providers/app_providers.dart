import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/markdown_file.dart';
import '../../data/models/recent_file.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/repositories/file_repository_impl.dart';
import '../../data/services/file_service.dart';
import '../../data/services/recent_files_service.dart';
import '../../data/services/settings_service.dart';
import '../../domain/usecases/create_new_file_use_case.dart';
import '../../domain/usecases/delete_file_use_case.dart';
import '../../domain/usecases/open_file_use_case.dart';
import '../../domain/usecases/save_file_use_case.dart';

// ─── Service Providers (singletons) ────────────────────────────────

/// Provides the [FileService] singleton.
final fileServiceProvider = Provider<FileService>((ref) {
  return FileService();
});

/// Provides the [SettingsService] singleton.
final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

/// Provides the [RecentFilesService] singleton.
final recentFilesServiceProvider = Provider<RecentFilesService>((ref) {
  final fileService = ref.watch(fileServiceProvider);
  return RecentFilesService(fileService);
});

// ─── Repository Providers ──────────────────────────────────────────

/// Provides the [FileRepository] singleton (implementation).
final fileRepositoryProvider = Provider<FileRepository>((ref) {
  final fileService = ref.watch(fileServiceProvider);
  return FileRepositoryImpl(fileService);
});

// ─── Use Case Providers ────────────────────────────────────────────

/// Provides the [OpenFileUseCase].
final openFileUseCaseProvider = Provider<OpenFileUseCase>((ref) {
  final repo = ref.watch(fileRepositoryProvider);
  final fileService = ref.watch(fileServiceProvider);
  final recentService = ref.watch(recentFilesServiceProvider);
  return OpenFileUseCase(repo, fileService, recentService);
});

/// Provides the [SaveFileUseCase].
final saveFileUseCaseProvider = Provider<SaveFileUseCase>((ref) {
  final repo = ref.watch(fileRepositoryProvider);
  final recentService = ref.watch(recentFilesServiceProvider);
  return SaveFileUseCase(repo, recentService);
});

/// Provides the [CreateNewFileUseCase].
final createNewFileUseCaseProvider = Provider<CreateNewFileUseCase>((ref) {
  final repo = ref.watch(fileRepositoryProvider);
  return CreateNewFileUseCase(repo);
});

/// Provides the [DeleteFileUseCase].
final deleteFileUseCaseProvider = Provider<DeleteFileUseCase>((ref) {
  final repo = ref.watch(fileRepositoryProvider);
  final recentService = ref.watch(recentFilesServiceProvider);
  return DeleteFileUseCase(repo, recentService);
});

// ─── State Notifiers ───────────────────────────────────────────────

/// Notifier managing the currently opened [MarkdownFile].
///
/// Holds the active file or null if no file is open.
class CurrentFileNotifier extends StateNotifier<MarkdownFile?> {
  CurrentFileNotifier() : super(null);

  /// Sets the current file.
  void setFile(MarkdownFile file) => state = file;

  /// Clears the current file.
  void clearFile() => state = null;

  /// Updates the current file's content and marks it as modified.
  void updateContent(String newContent) {
    if (state == null) return;
    state = state!.copyWith(
      content: newContent,
      hasUnsavedChanges: true,
      size: newContent.length,
    );
  }

  /// Marks the current file as saved (no unsaved changes).
  void markSaved() {
    if (state == null) return;
    state = state!.copyWith(
      hasUnsavedChanges: false,
      lastModified: DateTime.now(),
    );
  }

  /// Updates the file path (after Save As).
  void updatePath(String newPath) {
    if (state == null) return;
    state = state!.copyWith(path: newPath);
  }
}

/// Notifier managing the editor text content.
///
/// Decoupled from the file model for efficient widget rebuilds.
class EditorContentNotifier extends StateNotifier<String> {
  EditorContentNotifier() : super('');

  /// Sets the editor content.
  void setContent(String content) => state = content;

  /// Clears the editor content.
  void clear() => state = '';
}

/// Notifier managing the [AppSettings].
class SettingsNotifier extends StateNotifier<AppSettings> {
  final SettingsService _settingsService;

  SettingsNotifier(this._settingsService) : super(AppSettings.defaults());

  /// Loads settings from persistent storage.
  Future<void> loadSettings() async {
    state = await _settingsService.loadSettings();
  }

  /// Updates the theme.
  Future<void> setTheme(String theme) async {
    state = state.copyWith(theme: theme);
    await _settingsService.saveSettings(state);
  }

  /// Updates the font size.
  Future<void> setFontSize(double fontSize) async {
    state = state.copyWith(fontSize: fontSize);
    await _settingsService.saveSettings(state);
  }

  /// Toggles auto-save.
  Future<void> toggleAutoSave() async {
    state = state.copyWith(autoSave: !state.autoSave);
    await _settingsService.saveSettings(state);
  }

  /// Toggles preview pane.
  Future<void> togglePreview() async {
    state = state.copyWith(showPreview: !state.showPreview);
    await _settingsService.saveSettings(state);
  }

  /// Updates the entire settings.
  Future<void> updateSettings(AppSettings newSettings) async {
    state = newSettings;
    await _settingsService.saveSettings(state);
  }
}

/// Notifier managing recent files.
class RecentFilesNotifier extends StateNotifier<AsyncValue<List<RecentFile>>> {
  final RecentFilesService _recentFilesService;

  RecentFilesNotifier(this._recentFilesService)
    : super(const AsyncValue.loading());

  /// Loads recent files from storage.
  Future<void> loadRecentFiles() async {
    state = const AsyncValue.loading();
    try {
      final files = await _recentFilesService.loadRecentFiles();
      state = AsyncValue.data(files);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Refreshes the recent files list.
  Future<void> refresh() async {
    await loadRecentFiles();
  }

  /// Clears all recent files.
  Future<void> clearAll() async {
    await _recentFilesService.clearRecentFiles();
    state = const AsyncValue.data([]);
  }
}

/// Notifier for feedback messages (errors, success, etc.).
class FeedbackNotifier extends StateNotifier<String?> {
  FeedbackNotifier() : super(null);

  /// Shows a feedback message.
  void show(String message) => state = message;

  /// Clears the feedback message.
  void clear() => state = null;
}

// ─── State Providers ───────────────────────────────────────────────

/// Provider for the currently opened file.
final currentFileProvider =
    StateNotifierProvider<CurrentFileNotifier, MarkdownFile?>((ref) {
      return CurrentFileNotifier();
    });

/// Provider for the editor text content.
final editorContentProvider =
    StateNotifierProvider<EditorContentNotifier, String>((ref) {
      return EditorContentNotifier();
    });

/// Provider for application settings.
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  final settingsService = ref.watch(settingsServiceProvider);
  return SettingsNotifier(settingsService);
});

/// Provider for recent files.
final recentFilesProvider =
    StateNotifierProvider<RecentFilesNotifier, AsyncValue<List<RecentFile>>>((
      ref,
    ) {
      final recentFilesService = ref.watch(recentFilesServiceProvider);
      return RecentFilesNotifier(recentFilesService);
    });

/// Provider for feedback messages.
final feedbackProvider = StateNotifierProvider<FeedbackNotifier, String?>((
  ref,
) {
  return FeedbackNotifier();
});

/// Whether the format toolbar is visible.
final showFormatToolbarProvider = StateProvider<bool>((ref) => true);

/// Whether the Markdown cheat sheet panel is visible.
final showCheatSheetProvider = StateProvider<bool>((ref) => false);

/// Current UI language locale code ('de' or 'en').
final localeProvider = StateProvider<String>((ref) => 'de');

/// Currently opened folder path (null if no folder is open).
final currentFolderProvider = StateProvider<String?>((ref) => null);

/// List of markdown file paths in the currently opened folder.
final folderFilesProvider = StateProvider<List<String>>((ref) => []);

// ─── Computed Providers ────────────────────────────────────────────

/// Whether the current file has unsaved changes.
final hasUnsavedChangesProvider = Provider<bool>((ref) {
  final file = ref.watch(currentFileProvider);
  return file?.hasUnsavedChanges ?? false;
});

/// The current file's display title (includes unsaved indicator).
final currentFileTitleProvider = Provider<String>((ref) {
  final file = ref.watch(currentFileProvider);
  if (file == null) return 'MLEdit';
  final suffix = file.hasUnsavedChanges ? ' •' : '';
  return '${file.name}$suffix — MLEdit';
});

/// Word count of the current editor content.
final wordCountProvider = Provider<int>((ref) {
  final content = ref.watch(editorContentProvider);
  if (content.trim().isEmpty) return 0;
  return content.trim().split(RegExp(r'\s+')).length;
});

/// Line count of the current editor content.
final lineCountProvider = Provider<int>((ref) {
  final content = ref.watch(editorContentProvider);
  if (content.isEmpty) return 0;
  return '\n'.allMatches(content).length + 1;
});

/// Character count of the current editor content.
final characterCountProvider = Provider<int>((ref) {
  return ref.watch(editorContentProvider).length;
});
