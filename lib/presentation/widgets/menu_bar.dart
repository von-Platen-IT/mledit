import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatting_utils.dart';
import '../providers/app_providers.dart';

/// Callback signatures for menu actions.
typedef MenuActionCallback = void Function();
typedef FormatActionCallback = void Function(FormatAction action);
typedef LanguageCallback = void Function(String localeCode);
typedef RecentFileCallback = void Function(String filePath);

/// Desktop menu bar widget with File, Edit, Format, View, and Help menus.
///
/// Provides keyboard shortcuts and standard desktop menu structure.
class MenuBarWidget extends ConsumerWidget implements PreferredSizeWidget {
  final MenuActionCallback onNewFile;
  final MenuActionCallback onOpenFile;
  final MenuActionCallback onSaveFile;
  final MenuActionCallback onSaveFileAs;
  final RecentFileCallback onOpenRecentFile;
  final MenuActionCallback onClearRecentFiles;
  final MenuActionCallback onOpenFolder;
  final MenuActionCallback onCloseFolder;
  final RecentFileCallback onOpenFolderFile;
  final MenuActionCallback onTogglePreview;
  final MenuActionCallback onToggleTheme;
  final MenuActionCallback onToggleToolbar;
  final FormatActionCallback onFormat;
  final MenuActionCallback onToggleCheatSheet;
  final MenuActionCallback onSetEditorFull;
  final MenuActionCallback onSetFiftyFifty;
  final MenuActionCallback onSetPreviewFull;
  final LanguageCallback onToggleLanguage;
  final List<dynamic> recentFiles;
  final List<String> folderFiles;
  final String? currentFolder;
  final bool showPreview;
  final bool showToolbar;
  final bool showCheatSheet;
  final bool hasUnsavedChanges;

  const MenuBarWidget({
    super.key,
    required this.onNewFile,
    required this.onOpenFile,
    required this.onSaveFile,
    required this.onSaveFileAs,
    required this.onOpenRecentFile,
    required this.onClearRecentFiles,
    required this.onOpenFolder,
    required this.onCloseFolder,
    required this.onOpenFolderFile,
    required this.onTogglePreview,
    required this.onToggleTheme,
    required this.onToggleToolbar,
    required this.onFormat,
    required this.onToggleCheatSheet,
    required this.onSetEditorFull,
    required this.onSetFiftyFifty,
    required this.onSetPreviewFull,
    required this.onToggleLanguage,
    required this.recentFiles,
    required this.folderFiles,
    this.currentFolder,
    required this.showPreview,
    required this.showToolbar,
    required this.showCheatSheet,
    required this.hasUnsavedChanges,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    return MenuBar(
      children: [
        // ─── File Menu ────────────────────────────────────────────
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyN,
                control: true,
              ),
              onPressed: onNewFile,
              child: MenuActionItem(
                label: strings.menuNew,
                shortcut: strings.shortcutNew,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyO,
                control: true,
              ),
              onPressed: onOpenFile,
              child: MenuActionItem(
                label: strings.menuOpen,
                shortcut: strings.shortcutOpen,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyS,
                control: true,
              ),
              onPressed: onSaveFile,
              child: MenuActionItem(
                label: strings.menuSave,
                shortcut: strings.shortcutSave,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyS,
                control: true,
                shift: true,
              ),
              onPressed: onSaveFileAs,
              child: MenuActionItem(
                label: strings.menuSaveAs,
                shortcut: strings.shortcutSaveAs,
              ),
            ),

            // ─── Open Folder + Folder Files ───────────────────────
            const Divider(height: 1),
            MenuItemButton(
              onPressed: onOpenFolder,
              child: MenuActionItem(label: strings.menuOpenFolder),
            ),
            if (currentFolder != null)
              SubmenuButton(
                menuChildren: folderFiles.isEmpty
                    ? [
                        MenuItemButton(
                          onPressed: null,
                          child: Text(
                            'No .md files found',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.color
                                  ?.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ]
                    : [
                        ...folderFiles.map(
                          (filePath) => MenuItemButton(
                            onPressed: () => onOpenFolderFile(filePath),
                            child: SizedBox(
                              width: 220,
                              child: Row(
                                children: [
                                  const Icon(Icons.description, size: 14),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      filePath.split('/').last,
                                      style: const TextStyle(fontSize: 13),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        MenuItemButton(
                          onPressed: onCloseFolder,
                          child: MenuActionItem(label: strings.menuCloseFolder),
                        ),
                      ],
                child: Text(
                  '${strings.menuFolderFiles} (${folderFiles.length})',
                ),
              ),

            // ─── Recent Files Submenu ─────────────────────────────
            const Divider(height: 1),
            SubmenuButton(
              menuChildren: recentFiles.isEmpty
                  ? [
                      MenuItemButton(
                        onPressed: null,
                        child: Text(
                          strings.menuNoRecent,
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).textTheme.bodySmall?.color
                                ?.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ]
                  : [
                      ...recentFiles.map(
                        (file) => MenuItemButton(
                          onPressed: () =>
                              onOpenRecentFile(file.path as String),
                          child: SizedBox(
                            width: 220,
                            child: Row(
                              children: [
                                Icon(
                                  file.exists as bool
                                      ? Icons.description
                                      : Icons.warning_amber,
                                  size: 14,
                                  color: file.exists as bool
                                      ? null
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    file.name as String,
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      MenuItemButton(
                        onPressed: onClearRecentFiles,
                        child: MenuActionItem(label: strings.menuClearRecent),
                      ),
                    ],
              child: Text(strings.menuRecentFiles),
            ),

            const Divider(height: 1),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyQ,
                control: true,
              ),
              onPressed: () => _confirmExit(context, strings),
              child: MenuActionItem(
                label: strings.menuExit,
                shortcut: strings.shortcutExit,
              ),
            ),
          ],
          child: Text(strings.menuFile),
        ),

        // ─── Edit Menu ────────────────────────────────────────────
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyZ,
                control: true,
              ),
              onPressed: () {
                // Undo is handled by TextEditingController natively
              },
              child: MenuActionItem(
                label: strings.menuUndo,
                shortcut: strings.shortcutUndo,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyZ,
                control: true,
                shift: true,
              ),
              onPressed: () {
                // Redo is handled by TextEditingController natively
              },
              child: MenuActionItem(
                label: strings.menuRedo,
                shortcut: strings.shortcutRedo,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyA,
                control: true,
              ),
              onPressed: () {
                // Select all handled by TextEditingController
              },
              child: MenuActionItem(
                label: strings.menuSelectAll,
                shortcut: strings.shortcutSelectAll,
              ),
            ),
          ],
          child: Text(strings.menuEdit),
        ),

        // ─── Format Menu ──────────────────────────────────────────
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyB,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.bold),
              child: MenuActionItem(
                label: strings.menuBold,
                shortcut: strings.shortcutBold,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyI,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.italic),
              child: MenuActionItem(
                label: strings.menuItalic,
                shortcut: strings.shortcutItalic,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyX,
                control: true,
                shift: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.strikethrough),
              child: MenuActionItem(
                label: strings.menuStrikethrough,
                shortcut: strings.shortcutStrikethrough,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyE,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.inlineCode),
              child: MenuActionItem(
                label: strings.menuInlineCode,
                shortcut: strings.shortcutCode,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyK,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.link),
              child: MenuActionItem(
                label: strings.menuLink,
                shortcut: strings.shortcutLink,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.digit1,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.heading1),
              child: MenuActionItem(
                label: strings.menuHeading1,
                shortcut: strings.shortcutHeading1,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.digit2,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.heading2),
              child: MenuActionItem(
                label: strings.menuHeading2,
                shortcut: strings.shortcutHeading2,
              ),
            ),
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.digit3,
                control: true,
              ),
              onPressed: () => onFormat(MarkdownFormats.heading3),
              child: MenuActionItem(
                label: strings.menuHeading3,
                shortcut: strings.shortcutHeading3,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              onPressed: () => onFormat(MarkdownFormats.bulletList),
              child: MenuActionItem(
                label: strings.menuBulletList,
                shortcut: '• ',
              ),
            ),
            MenuItemButton(
              onPressed: () => onFormat(MarkdownFormats.numberedList),
              child: MenuActionItem(
                label: strings.menuNumberedList,
                shortcut: '1. ',
              ),
            ),
            MenuItemButton(
              onPressed: () => onFormat(MarkdownFormats.blockquote),
              child: MenuActionItem(
                label: strings.menuBlockquote,
                shortcut: '> ',
              ),
            ),
            MenuItemButton(
              onPressed: () => onFormat(MarkdownFormats.codeBlock),
              child: MenuActionItem(
                label: strings.menuCodeBlock,
                shortcut: '```',
              ),
            ),
            MenuItemButton(
              onPressed: () => onFormat(MarkdownFormats.horizontalRule),
              child: MenuActionItem(
                label: strings.menuHorizontalRule,
                shortcut: '---',
              ),
            ),
          ],
          child: Text(strings.menuFormat),
        ),

        // ─── View Menu ────────────────────────────────────────────
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              shortcut: const SingleActivator(
                LogicalKeyboardKey.keyP,
                control: true,
              ),
              onPressed: onTogglePreview,
              child: MenuActionItem(
                label: showPreview
                    ? '✓ ${strings.menuPreview}'
                    : '  ${strings.menuPreview}',
                shortcut: strings.shortcutPreview,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              onPressed: onToggleToolbar,
              child: MenuActionItem(
                label: showToolbar
                    ? '✓ ${strings.menuFormatToolbar}'
                    : '  ${strings.menuFormatToolbar}',
                shortcut: strings.shortcutToolbar,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              onPressed: onToggleTheme,
              child: MenuActionItem(label: strings.menuToggleTheme),
            ),
            const Divider(height: 1),
            MenuItemButton(
              onPressed: onSetEditorFull,
              child: MenuActionItem(label: strings.menuEditorFull),
            ),
            MenuItemButton(
              onPressed: onSetFiftyFifty,
              child: MenuActionItem(label: strings.menuSplit50),
            ),
            MenuItemButton(
              onPressed: onSetPreviewFull,
              child: MenuActionItem(label: strings.menuPreviewFull),
            ),
            const Divider(height: 1),
            // Language submenu
            SubmenuButton(
              menuChildren: [
                MenuItemButton(
                  onPressed: () => onToggleLanguage('de'),
                  child: MenuActionItem(
                    label: locale == 'de' ? '✓ Deutsch' : '  Deutsch',
                  ),
                ),
                MenuItemButton(
                  onPressed: () => onToggleLanguage('en'),
                  child: MenuActionItem(
                    label: locale == 'en' ? '✓ English' : '  English',
                  ),
                ),
              ],
              child: Text(strings.menuLanguage),
            ),
          ],
          child: Text(strings.menuView),
        ),

        // ─── Help Menu ────────────────────────────────────────────
        SubmenuButton(
          menuChildren: [
            MenuItemButton(
              onPressed: onToggleCheatSheet,
              child: MenuActionItem(
                label: showCheatSheet
                    ? '✓ ${strings.menuSyntaxList}'
                    : '  ${strings.menuSyntaxList}',
                shortcut: strings.shortcutCheatSheet,
              ),
            ),
            const Divider(height: 1),
            MenuItemButton(
              onPressed: () => _showAboutDialog(context, strings),
              child: MenuActionItem(label: strings.menuAbout),
            ),
          ],
          child: Text(strings.menuHelp),
        ),
      ],
    );
  }

  void _confirmExit(BuildContext context, AppStrings strings) {
    if (hasUnsavedChanges) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(strings.dialogUnsavedTitle),
          content: Text(strings.dialogUnsavedContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.dialogCancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                SystemNavigator.pop();
              },
              child: Text(strings.dialogExit),
            ),
          ],
        ),
      );
    } else {
      SystemNavigator.pop();
    }
  }

  void _showAboutDialog(BuildContext context, AppStrings strings) {
    showAboutDialog(
      context: context,
      applicationName: 'MLEdit',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2026 MLEdit — A Markdown Editor',
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(strings.dialogAboutDesc),
        ),
      ],
    );
  }
}

/// Menu action item with aligned label and shortcut text.
class MenuActionItem extends StatelessWidget {
  final String label;
  final String? shortcut;

  const MenuActionItem({super.key, required this.label, this.shortcut});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          if (shortcut != null)
            Text(
              shortcut!,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(
                  context,
                ).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }
}
