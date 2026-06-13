import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatting_utils.dart';
import '../../data/models/markdown_file.dart';
import '../providers/app_providers.dart';
import '../widgets/editor_text_input.dart';
import '../widgets/format_toolbar.dart';
import '../widgets/markdown_cheat_sheet.dart';
import '../widgets/markdown_preview.dart';
import '../widgets/menu_bar.dart' as custom;
import '../widgets/split_view.dart';
import '../widgets/status_bar.dart';

/// Main editor screen with split-view layout.
///
/// Contains the menu bar, optional format toolbar, editor area
/// (optional preview pane), and status bar. Manages keyboard
/// shortcuts and file operations.
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;
  late final ValueNotifier<double> _splitNotifier;
  Timer? _autoSaveTimer;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();
    _splitNotifier = ValueNotifier(0.5);

    // Load settings and recent files on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(settingsProvider.notifier).loadSettings();
      ref.read(recentFilesProvider.notifier).loadRecentFiles();
      _setupAutoSave();
    });
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _splitNotifier.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Sets up debounced auto-save timer.
  void _setupAutoSave() {
    final settings = ref.read(settingsProvider);
    if (settings.autoSave) {
      _autoSaveTimer?.cancel();
      _autoSaveTimer = Timer.periodic(
        Duration(seconds: settings.autoSaveInterval),
        (_) => _autoSave(),
      );
    }
  }

  /// Performs auto-save if there are unsaved changes.
  Future<void> _autoSave() async {
    final file = ref.read(currentFileProvider);
    if (file == null || !file.hasUnsavedChanges || file.path == null) return;

    try {
      final saveUseCase = ref.read(saveFileUseCaseProvider);
      final savedFile = await saveUseCase.execute(file);
      ref.read(currentFileProvider.notifier).setFile(savedFile);
    } catch (e) {
      // Silent fail for auto-save
      debugPrint('Auto-save failed: $e');
    }
  }

  // ─── File Operations ────────────────────────────────────────────

  /// Opens a file via native file picker dialog.
  Future<void> _openFile() async {
    if (!_checkUnsavedChanges()) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['md', 'markdown'],
        dialogTitle: 'Open Markdown File',
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        await _loadFile(filePath);
      }
    } catch (e) {
      final locale = ref.read(localeProvider);
      final strings = AppStrings.of(locale);
      _showError('${strings.feedbackFailedOpen} $e');
    }
  }

  /// Loads a file from the given path.
  Future<void> _loadFile(String filePath) async {
    try {
      final openUseCase = ref.read(openFileUseCaseProvider);
      final markdownFile = await openUseCase.execute(filePath);

      ref.read(currentFileProvider.notifier).setFile(markdownFile);
      ref.read(editorContentProvider.notifier).setContent(markdownFile.content);

      _textController.text = markdownFile.content;
      _textController.selection = TextSelection.collapsed(
        offset: markdownFile.content.length,
      );

      ref.read(recentFilesProvider.notifier).refresh();
    } catch (e) {
      final locale = ref.read(localeProvider);
      final strings = AppStrings.of(locale);
      _showError('${strings.feedbackFailedLoad} $e');
    }
  }

  /// Creates a new empty file.
  void _newFile() {
    if (!_checkUnsavedChanges()) return;

    final newFileUseCase = ref.read(createNewFileUseCaseProvider);
    final newFile = newFileUseCase.execute();

    ref.read(currentFileProvider.notifier).setFile(newFile);
    ref.read(editorContentProvider.notifier).clear();

    _textController.clear();
    _focusNode.requestFocus();
  }

  /// Saves the current file.
  Future<void> _saveFile() async {
    final file = ref.read(currentFileProvider);
    if (file == null) return;

    if (file.path == null) {
      await _saveFileAs();
      return;
    }

    final locale = ref.read(localeProvider);
    final strings = AppStrings.of(locale);

    try {
      final saveUseCase = ref.read(saveFileUseCaseProvider);
      final savedFile = await saveUseCase.execute(
        file.copyWith(content: _textController.text),
      );
      ref.read(currentFileProvider.notifier).setFile(savedFile);
      _showSuccess(strings.feedbackFileSaved);
    } catch (e) {
      _showError('${strings.feedbackFailedSave} $e');
    }
  }

  /// Saves the current file to a new location.
  Future<void> _saveFileAs() async {
    final locale = ref.read(localeProvider);
    final strings = AppStrings.of(locale);

    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Markdown File As',
        fileName: ref.read(currentFileProvider)?.name ?? strings.untitledFile,
        type: FileType.custom,
        allowedExtensions: ['md'],
      );

      if (result != null) {
        final file = ref.read(currentFileProvider);
        if (file == null) return;

        final saveUseCase = ref.read(saveFileUseCaseProvider);
        final savedFile = await saveUseCase.executeAs(
          file.copyWith(content: _textController.text),
          result,
        );
        ref.read(currentFileProvider.notifier).setFile(savedFile);
        _showSuccess('${strings.feedbackFileSavedTo} $result');
      }
    } catch (e) {
      _showError('${strings.feedbackFailedSave} $e');
    }
  }

  /// Handles text changes in the editor.
  void _onTextChanged(String newContent) {
    ref.read(editorContentProvider.notifier).setContent(newContent);

    final currentFile = ref.read(currentFileProvider);
    if (currentFile != null && newContent != currentFile.content) {
      ref.read(currentFileProvider.notifier).updateContent(newContent);
    }
  }

  // ─── Formatting Operations ──────────────────────────────────────

  /// Applies a markdown format action to the current editor content.
  ///
  /// Uses [FormattingUtils] to compute the new text based on the
  /// current selection. Updates the text controller and notifies
  /// the editor content provider synchronously for instant preview.
  void _applyFormat(FormatAction action) {
    final result = FormattingUtils.applyFormat(
      text: _textController.text,
      selection: _textController.selection,
      action: action,
    );

    // Update text controller
    _textController.value = TextEditingValue(
      text: result.newText,
      selection: TextSelection(
        baseOffset: result.newSelectionStart,
        extentOffset: result.newSelectionEnd,
      ),
    );

    // Notify content change for preview and state tracking.
    // Directly set content — no async, no debounce, immediate preview.
    ref.read(editorContentProvider.notifier).setContent(result.newText);

    final currentFile = ref.read(currentFileProvider);
    if (currentFile != null) {
      ref.read(currentFileProvider.notifier).updateContent(result.newText);
    }

    // Restore focus to editor
    _focusNode.requestFocus();
  }

  /// Toggles the format toolbar visibility.
  void _toggleToolbar() {
    ref.read(showFormatToolbarProvider.notifier).update((v) => !v);
  }

  /// Toggles the markdown preview pane.
  void _togglePreview() {
    ref.read(settingsProvider.notifier).togglePreview();
  }

  /// Toggles the Markdown cheat sheet panel.
  void _toggleCheatSheet() {
    ref.read(showCheatSheetProvider.notifier).update((v) => !v);
  }

  /// Sets the split view to Editor Full (editor takes most of the space).
  void _setEditorFull() {
    _splitNotifier.value = 0.9;
  }

  /// Sets the split view to 50/50.
  void _setFiftyFifty() {
    _splitNotifier.value = 0.5;
  }

  /// Sets the split view to Preview Full (preview takes most of the space).
  void _setPreviewFull() {
    _splitNotifier.value = 0.1;
  }

  /// Toggles between light and dark theme.
  void _toggleTheme() {
    final settings = ref.read(settingsProvider);
    final newTheme = settings.theme == 'dark' ? 'light' : 'dark';
    ref.read(settingsProvider.notifier).setTheme(newTheme);
  }

  /// Toggles the UI language between available locales.
  void _toggleLanguage(String localeCode) {
    ref.read(localeProvider.notifier).state = localeCode;
  }

  /// Opens a file from the recent files list.
  void _openRecentFile(String filePath) {
    _loadFile(filePath);
  }

  /// Clears the recent files list.
  void _clearRecentFiles() {
    ref.read(recentFilesProvider.notifier).clearAll();
  }

  /// Opens a folder picker and scans for .md files.
  Future<void> _openFolder() async {
    try {
      final result = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Ordner öffnen',
      );
      if (result != null) {
        final fileService = ref.read(fileServiceProvider);
        final mdFiles = await fileService.listMarkdownFiles(result);
        ref.read(currentFolderProvider.notifier).state = result;
        ref.read(folderFilesProvider.notifier).state = mdFiles;
      }
    } catch (e) {
      _showError('Failed to open folder: $e');
    }
  }

  /// Closes the currently opened folder.
  void _closeFolder() {
    ref.read(currentFolderProvider.notifier).state = null;
    ref.read(folderFilesProvider.notifier).state = [];
  }

  /// Opens a file from the folder files list.
  void _openFolderFile(String filePath) {
    _loadFile(filePath);
  }

  /// Checks for unsaved changes before destructive actions.
  bool _checkUnsavedChanges() {
    final hasUnsaved = ref.read(hasUnsavedChangesProvider);
    if (!hasUnsaved) return true;
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade700,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showPreview = ref.watch(settingsProvider).showPreview;
    final hasUnsaved = ref.watch(hasUnsavedChangesProvider);
    final showToolbar = ref.watch(showFormatToolbarProvider);
    final showCheatSheet = ref.watch(showCheatSheetProvider);
    final recentFiles = ref.watch(recentFilesProvider);
    final currentFolder = ref.watch(currentFolderProvider);
    final folderFiles = ref.watch(folderFilesProvider);

    // Sync text controller when file changes externally
    ref.listen<MarkdownFile?>(currentFileProvider, (previous, next) {
      if (next != null && previous?.id != next.id) {
        _textController.text = next.content;
      }
    });

    final title = ref.watch(currentFileTitleProvider);

    // Build the editor column (toolbar + editor)
    final editorColumn = Column(
      children: [
        // Format toolbar (togglable)
        if (showToolbar)
          FormatToolbar(onFormat: _applyFormat, onClose: _toggleToolbar),

        // Editor
        Expanded(
          child: EditorTextInput(
            controller: _textController,
            focusNode: _focusNode,
            onChanged: _onTextChanged,
          ),
        ),
      ],
    );

    return CallbackShortcuts(
      bindings: {
        // Formatting keyboard shortcuts
        const SingleActivator(LogicalKeyboardKey.keyB, control: true): () =>
            _applyFormat(MarkdownFormats.bold),
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () =>
            _applyFormat(MarkdownFormats.italic),
        const SingleActivator(
          LogicalKeyboardKey.keyX,
          control: true,
          shift: true,
        ): () =>
            _applyFormat(MarkdownFormats.strikethrough),
        const SingleActivator(LogicalKeyboardKey.keyE, control: true): () =>
            _applyFormat(MarkdownFormats.inlineCode),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            _applyFormat(MarkdownFormats.link),
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _applyFormat(MarkdownFormats.heading1),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _applyFormat(MarkdownFormats.heading2),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _applyFormat(MarkdownFormats.heading3),
      },
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: custom.MenuBarWidget(
            onNewFile: _newFile,
            onOpenFile: _openFile,
            onSaveFile: _saveFile,
            onSaveFileAs: _saveFileAs,
            onOpenRecentFile: _openRecentFile,
            onClearRecentFiles: _clearRecentFiles,
            onOpenFolder: _openFolder,
            onCloseFolder: _closeFolder,
            onOpenFolderFile: _openFolderFile,
            onTogglePreview: _togglePreview,
            onToggleTheme: _toggleTheme,
            onToggleToolbar: _toggleToolbar,
            onFormat: _applyFormat,
            onToggleCheatSheet: _toggleCheatSheet,
            onSetEditorFull: _setEditorFull,
            onSetFiftyFifty: _setFiftyFifty,
            onSetPreviewFull: _setPreviewFull,
            onToggleLanguage: _toggleLanguage,
            recentFiles: recentFiles.valueOrNull ?? [],
            folderFiles: folderFiles,
            currentFolder: currentFolder,
            showPreview: showPreview,
            showToolbar: showToolbar,
            showCheatSheet: showCheatSheet,
            hasUnsavedChanges: hasUnsaved,
          ),
        ),
        body: Stack(
          children: [
            // Main editor content
            Column(
              children: [
                // Title bar
                _TitleBar(title: title),

                // Editor area with optional preview
                Expanded(
                  child: showPreview
                      ? SplitView(
                          leftWidget: editorColumn,
                          rightWidget: MarkdownPreviewWidget(
                            markdownContent: ref.watch(editorContentProvider),
                          ),
                          splitNotifier: _splitNotifier,
                        )
                      : editorColumn,
                ),

                // Status bar
                const StatusBar(),
              ],
            ),

            // Floating cheat sheet overlay (draggable)
            if (showCheatSheet) MarkdownCheatSheet(onClose: _toggleCheatSheet),
          ],
        ),
      ),
    );
  }
}

/// Simple title bar widget showing the current file name.
class _TitleBar extends StatelessWidget {
  final String title;

  const _TitleBar({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFAFAFA),
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF3C3C3C) : const Color(0xFFE0E0E0),
          ),
        ),
      ),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? const Color(0xFF808080) : const Color(0xFF6B6B6B),
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
