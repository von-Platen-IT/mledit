/// Localization system for MLEdit.
///
/// Provides German (de) and English (en) translations.
/// All UI strings are accessed via [AppStrings.of] or the static [current] getter.
class AppStrings {
  final String locale;

  const AppStrings(this.locale);

  static const _strings = {'de': _GermanStrings(), 'en': _EnglishStrings()};

  /// Returns the [AppStrings] for the given locale code.
  static AppStrings of(String locale) {
    return _strings[locale] ?? _strings['de']!;
  }

  // ─── File Menu ──────────────────────────────────────────────────
  String get menuFile => locale == 'de' ? 'Datei' : 'File';
  String get menuNew => locale == 'de' ? 'Neu' : 'New';
  String get menuOpen => locale == 'de' ? 'Öffnen...' : 'Open...';
  String get menuSave => locale == 'de' ? 'Speichern' : 'Save';
  String get menuSaveAs => locale == 'de' ? 'Speichern unter...' : 'Save As...';
  String get menuRecentFiles =>
      locale == 'de' ? 'Zuletzt geöffnet' : 'Recent Files';
  String get menuClearRecent => locale == 'de' ? 'Liste leeren' : 'Clear List';
  String get menuNoRecent =>
      locale == 'de' ? 'Keine zuletzt geöffneten Dateien' : 'No recent files';
  String get menuOpenFolder =>
      locale == 'de' ? 'Ordner öffnen...' : 'Open Folder...';
  String get menuFolderFiles =>
      locale == 'de' ? 'Ordner-Dateien' : 'Folder Files';
  String get menuNoFolder =>
      locale == 'de' ? 'Kein Ordner geöffnet' : 'No folder opened';
  String get menuCloseFolder =>
      locale == 'de' ? 'Ordner schließen' : 'Close Folder';
  String get menuExit => locale == 'de' ? 'Beenden' : 'Exit';

  // ─── Edit Menu ──────────────────────────────────────────────────
  String get menuEdit => locale == 'de' ? 'Bearbeiten' : 'Edit';
  String get menuUndo => locale == 'de' ? 'Rückgängig' : 'Undo';
  String get menuRedo => locale == 'de' ? 'Wiederholen' : 'Redo';
  String get menuSelectAll => locale == 'de' ? 'Alles auswählen' : 'Select All';

  // ─── Format Menu ────────────────────────────────────────────────
  String get menuFormat => locale == 'de' ? 'Formatierung' : 'Format';
  String get menuBold => locale == 'de' ? 'Fett' : 'Bold';
  String get menuItalic => locale == 'de' ? 'Kursiv' : 'Italic';
  String get menuStrikethrough =>
      locale == 'de' ? 'Durchgestrichen' : 'Strikethrough';
  String get menuInlineCode => locale == 'de' ? 'Inline-Code' : 'Inline Code';
  String get menuLink => locale == 'de' ? 'Link' : 'Link';
  String get menuHeading1 => 'Heading 1';
  String get menuHeading2 => 'Heading 2';
  String get menuHeading3 => 'Heading 3';
  String get menuBulletList => locale == 'de' ? 'Aufzählung' : 'Bullet List';
  String get menuNumberedList =>
      locale == 'de' ? 'Nummerierung' : 'Numbered List';
  String get menuBlockquote => locale == 'de' ? 'Zitat' : 'Blockquote';
  String get menuCodeBlock => locale == 'de' ? 'Code-Block' : 'Code Block';
  String get menuHorizontalRule =>
      locale == 'de' ? 'Trennlinie' : 'Horizontal Rule';

  // ─── View Menu ──────────────────────────────────────────────────
  String get menuView => locale == 'de' ? 'Ansicht' : 'View';
  String get menuPreview => locale == 'de' ? 'Vorschau' : 'Preview';
  String get menuFormatToolbar =>
      locale == 'de' ? 'Formatierungsleiste' : 'Formatting Toolbar';
  String get menuToggleTheme =>
      locale == 'de' ? 'Thema wechseln' : 'Toggle Theme';
  String get menuEditorFull =>
      locale == 'de' ? 'Editor Vollbild' : 'Editor Full';
  String get menuSplit50 => '50/50 Split';
  String get menuPreviewFull =>
      locale == 'de' ? 'Vorschau Vollbild' : 'Preview Full';
  String get menuLanguage => locale == 'de' ? 'Sprache' : 'Language';

  // ─── Help Menu ──────────────────────────────────────────────────
  String get menuHelp => locale == 'de' ? 'Hilfe' : 'Help';
  String get menuSyntaxList => locale == 'de' ? 'Syntax-Liste' : 'Syntax List';
  String get menuAbout => locale == 'de' ? 'Über MLEdit' : 'About MLEdit';

  // ─── Toolbar Tooltips ───────────────────────────────────────────
  String get tooltipBold =>
      locale == 'de' ? 'Fett (**Text**)' : 'Bold (**text**)';
  String get tooltipItalic =>
      locale == 'de' ? 'Kursiv (*Text*)' : 'Italic (*text*)';
  String get tooltipStrikethrough => locale == 'de'
      ? 'Durchgestrichen (~~Text~~)'
      : 'Strikethrough (~~text~~)';
  String get tooltipInlineCode =>
      locale == 'de' ? 'Inline-Code (`Code`)' : 'Inline Code (`code`)';
  String get tooltipLink => locale == 'de' ? 'Link' : 'Link';
  String get tooltipHeading1 => 'Heading 1';
  String get tooltipHeading2 => 'Heading 2';
  String get tooltipHeading3 => 'Heading 3';
  String get tooltipBulletList => locale == 'de' ? 'Aufzählung' : 'Bullet List';
  String get tooltipNumberedList =>
      locale == 'de' ? 'Nummerierung' : 'Numbered List';
  String get tooltipBlockquote => locale == 'de' ? 'Zitat' : 'Blockquote';
  String get tooltipCodeBlock => locale == 'de' ? 'Code-Block' : 'Code Block';
  String get tooltipHorizontalRule =>
      locale == 'de' ? 'Trennlinie' : 'Horizontal Rule';
  String get tooltipHideToolbar => locale == 'de'
      ? 'Formatierungsleiste ausblenden'
      : 'Hide Formatting Toolbar';

  // ─── Status Bar ─────────────────────────────────────────────────
  String get statusWords => locale == 'de' ? 'Wörter' : 'words';
  String get statusLines => locale == 'de' ? 'Zeilen' : 'lines';
  String get statusChars => locale == 'de' ? 'Zeichen' : 'chars';
  String get statusUnsaved => locale == 'de' ? 'Ungespeichert' : 'Unsaved';
  String get statusNoFile =>
      locale == 'de' ? 'Keine Datei geöffnet' : 'No file open';

  // ─── Editor ─────────────────────────────────────────────────────
  String get editorHint =>
      locale == 'de' ? 'Markdown eingeben...' : 'Start typing markdown...';
  String get previewTitle => locale == 'de' ? 'Vorschau' : 'Preview';
  String get previewPlaceholder => locale == 'de'
      ? 'Vorschau erscheint hier...'
      : 'Preview will appear here...';

  // ─── Cheat Sheet ────────────────────────────────────────────────
  String get cheatSheetTitle => locale == 'de' ? 'Syntax-Liste' : 'Syntax List';
  String get cheatSectionText =>
      locale == 'de' ? 'Textformatierung' : 'Text Formatting';
  String get cheatSectionHeadings =>
      locale == 'de' ? 'Überschriften' : 'Headings';
  String get cheatSectionLists => locale == 'de' ? 'Listen' : 'Lists';
  String get cheatSectionLinks =>
      locale == 'de' ? 'Links & Medien' : 'Links & Media';
  String get cheatSectionBlocks => locale == 'de' ? 'Blöcke' : 'Blocks';
  String get cheatSectionTables => locale == 'de' ? 'Tabellen' : 'Tables';
  String get cheatSectionEscapes => locale == 'de' ? 'Ersetzungen' : 'Escapes';
  String get cheatResultBold => locale == 'de' ? 'Fetter Text' : 'Bold text';
  String get cheatResultItalic =>
      locale == 'de' ? 'Kursiver Text' : 'Italic text';
  String get cheatResultStrike =>
      locale == 'de' ? 'Durchgestrichen' : 'Strikethrough';
  String get cheatResultCode => locale == 'de' ? 'Inline-Code' : 'Inline code';
  String get cheatResultUnordered =>
      locale == 'de' ? 'Ungeordnet' : 'Unordered';
  String get cheatResultOrdered => locale == 'de' ? 'Geordnet' : 'Ordered';
  String get cheatResultCheckbox => locale == 'de' ? 'Checkbox' : 'Checkbox';
  String get cheatResultDone => locale == 'de' ? 'Erledigt' : 'Done';
  String get cheatResultLink => locale == 'de' ? 'Link' : 'Link';
  String get cheatResultImage => locale == 'de' ? 'Bild' : 'Image';
  String get cheatResultQuote => locale == 'de' ? 'Blockzitat' : 'Blockquote';
  String get cheatResultCodeBlock =>
      locale == 'de' ? 'Code-Block' : 'Code block';
  String get cheatResultDivider => locale == 'de' ? 'Trennlinie' : 'Divider';
  String get cheatResultTable => locale == 'de' ? 'Tabelle' : 'Table';
  String get cheatResultSeparator =>
      locale == 'de' ? 'Trennzeile' : 'Separator';
  String get cheatResultSpecial =>
      locale == 'de' ? 'Sonderzeichen' : 'Special chars';

  // ─── Split View ─────────────────────────────────────────────────
  String get splitEditorFull =>
      locale == 'de' ? 'Editor Vollbild' : 'Editor Full';
  String get split50 => '50/50';
  String get splitPreviewFull =>
      locale == 'de' ? 'Vorschau Vollbild' : 'Preview Full';

  // ─── Dialogs ────────────────────────────────────────────────────
  String get dialogUnsavedTitle =>
      locale == 'de' ? 'Ungespeicherte Änderungen' : 'Unsaved Changes';
  String get dialogUnsavedContent => locale == 'de'
      ? 'Sie haben ungespeicherte Änderungen. Möchten Sie wirklich beenden?'
      : 'You have unsaved changes. Are you sure you want to exit?';
  String get dialogCancel => locale == 'de' ? 'Abbrechen' : 'Cancel';
  String get dialogExit => locale == 'de' ? 'Beenden' : 'Exit';
  String get dialogAboutTitle =>
      locale == 'de' ? 'Über MLEdit' : 'About MLEdit';
  String get dialogAboutDesc => locale == 'de'
      ? 'Ein plattformübergreifender Markdown-Editor für den Desktop, erstellt mit Flutter.'
      : 'A cross-platform desktop Markdown editor built with Flutter.';

  // ─── File Operations Feedback ───────────────────────────────────
  String get feedbackFileSaved =>
      locale == 'de' ? 'Datei gespeichert' : 'File saved';
  String get feedbackFileSavedTo =>
      locale == 'de' ? 'Datei gespeichert unter' : 'File saved to';
  String get feedbackCopied => locale == 'de' ? 'Kopiert:' : 'Copied:';
  String get feedbackFailedOpen => locale == 'de'
      ? 'Datei konnte nicht geöffnet werden:'
      : 'Failed to open file:';
  String get feedbackFailedSave => locale == 'de'
      ? 'Datei konnte nicht gespeichert werden:'
      : 'Failed to save file:';
  String get feedbackFailedLoad => locale == 'de'
      ? 'Datei konnte nicht geladen werden:'
      : 'Failed to load file:';

  // ─── Keyboard Shortcuts ─────────────────────────────────────────
  String get shortcutNew => 'Ctrl+N';
  String get shortcutOpen => 'Ctrl+O';
  String get shortcutSave => 'Ctrl+S';
  String get shortcutSaveAs => 'Ctrl+Shift+S';
  String get shortcutExit => 'Ctrl+Q';
  String get shortcutUndo => 'Ctrl+Z';
  String get shortcutRedo => 'Ctrl+Shift+Z';
  String get shortcutSelectAll => 'Ctrl+A';
  String get shortcutPreview => 'Ctrl+P';
  String get shortcutToolbar => 'Ctrl+T';
  String get shortcutCheatSheet => 'Ctrl+H';
  String get shortcutBold => 'Ctrl+B';
  String get shortcutItalic => 'Ctrl+I';
  String get shortcutStrikethrough => 'Ctrl+Shift+X';
  String get shortcutCode => 'Ctrl+E';
  String get shortcutLink => 'Ctrl+K';
  String get shortcutHeading1 => 'Ctrl+1';
  String get shortcutHeading2 => 'Ctrl+2';
  String get shortcutHeading3 => 'Ctrl+3';
  String get shortcutBulletList => 'Ctrl+Shift+8';
  String get shortcutNumberedList => 'Ctrl+Shift+7';
  String get shortcutBlockquote => 'Ctrl+Shift+.';
  String get shortcutCodeBlock => 'Ctrl+Shift+`';

  // ─── App Title ──────────────────────────────────────────────────
  String get appName => 'MLEdit';
  String get untitledFile => locale == 'de' ? 'Unbenannt.md' : 'Untitled.md';
}

class _GermanStrings extends AppStrings {
  const _GermanStrings() : super('de');
}

class _EnglishStrings extends AppStrings {
  const _EnglishStrings() : super('en');
}
