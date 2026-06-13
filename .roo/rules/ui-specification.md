# UI Specification — Single Source of Truth

> This file defines the user interface specification for the project.
> ZooCode uses this as the authoritative reference when generating or modifying UI code.
> **Edit this file to reflect UI changes** — the AI agent will update code accordingly.

**Technology:** Flutter (Dart)
**Last Updated:** 2026-06-13 14:40

---

## Pages / Views

### Main Editor Screen

**Route:** `/`

Primary interface with markdown editor and optional preview pane

#### Components

| Component | Type | Description |
|-----------|------|-------------|
| `MenuBar` | `navigation` | Native menu bar with File, Edit, Format, View, Help menus. Fully localized (DE/EN). Includes keyboard shortcuts for all operations. |
| `FormatToolbar` | `form` | Formatting toolbar above editor with 13 buttons: Bold, Italic, Strikethrough, Inline Code, Link, H1, H2, H3, Bullet List, Numbered List, Blockquote, Code Block, Horizontal Rule. Toggleable via View menu or Ctrl+T. |
| `EditorTextInput` | `form` | Main text editor with monospace font and markdown support |
| `SplitView` | `layout` | Resizable horizontal split view between editor and preview. Draggable divider with embedded quick-ratio buttons (Editor Full, 50/50, Preview Full). |
| `MarkdownPreview` | `detail` | Live preview of rendered markdown using flutter_markdown. Reacts immediately to editor changes. |
| `MarkdownCheatSheet` | `overlay` | Draggable floating panel showing markdown syntax reference. Toggleable via Help → Syntax List (Ctrl+H). Syntax entries are clickable to copy to clipboard. |
| `StatusBar` | `detail` | Shows file path, word count, line count, character count, and unsaved modification status. Localized. |
| `FileDialog` | `modal` | Native file picker for opening and saving files |
| `RecentFilesMenu` | `list` | Quick access menu for recently opened files |

#### User Actions

- Open file via dialog (Ctrl+O)
- Create new markdown file (Ctrl+N)
- Save current file (Ctrl+S)
- Save file with new name/location (Ctrl+Shift+S)
- Edit markdown content
- Apply formatting via toolbar buttons or keyboard shortcuts
- Toggle preview pane visibility (Ctrl+P)
- Toggle formatting toolbar visibility (Ctrl+T)
- Toggle syntax list (Ctrl+H)
- Resize editor/preview split by dragging divider
- Set quick split ratios (Editor Full, 50/50, Preview Full)
- Switch language between Deutsch and English
- Change theme (light/dark)
- Undo/redo operations (Ctrl+Z, Ctrl+Shift+Z)
- Access recent files

---

## Navigation Structure

- **structure:** Single-window desktop application with native menu bar navigation:
  - **Datei/File:** Neu, Öffnen, Speichern, Speichern unter, Beenden
  - **Bearbeiten/Edit:** Rückgängig, Wiederholen, Alles auswählen
  - **Formatierung:** Fett, Kursiv, Durchgestrichen, Inline-Code, Link, H1-H3, Listen, Zitat, Code-Block, Trennlinie
  - **Ansicht/View:** Vorschau, Formatierungsleiste, Thema wechseln, Editor Vollbild, 50/50, Vorschau Vollbild, Sprache (DE/EN)
  - **Hilfe/Help:** Syntax-Liste, Über MLEdit

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| Ctrl+N | New file |
| Ctrl+O | Open file |
| Ctrl+S | Save |
| Ctrl+Shift+S | Save As |
| Ctrl+Q | Exit |
| Ctrl+Z | Undo |
| Ctrl+Shift+Z | Redo |
| Ctrl+A | Select All |
| Ctrl+B | Bold |
| Ctrl+I | Italic |
| Ctrl+Shift+X | Strikethrough |
| Ctrl+E | Inline Code |
| Ctrl+K | Link |
| Ctrl+1 | Heading 1 |
| Ctrl+2 | Heading 2 |
| Ctrl+3 | Heading 3 |
| Ctrl+P | Toggle Preview |
| Ctrl+T | Toggle Format Toolbar |
| Ctrl+H | Toggle Syntax List |

## Localization

- **System:** `lib/core/l10n/app_strings.dart` with `AppStrings.of(locale)`
- **Provider:** `localeProvider` (StateProvider<String>, default: 'de')
- **Languages:** Deutsch (de), English (en)
- **Switch:** View → Language → Deutsch / English
- **Scope:** All menu items, tooltips, status bar, dialogs, cheat sheet, feedback messages

## Theme & Styling

- **description:** Clean, modern desktop interface supporting light/dark themes with system preference detection. Uses Google Fonts (Inter for UI, JetBrains Mono for editor) for typography. Responsive layout that adapts to window resizing via resizable SplitView. Material Design 3 with desktop-appropriate UX patterns.

---

## How to Modify This Specification

1. Edit the page/component definitions above
2. ZooCode will detect changes to this file and update:
   - UI component files (widgets, pages, views)
   - Routing configuration
   - Navigation components
   - Style/theme files
