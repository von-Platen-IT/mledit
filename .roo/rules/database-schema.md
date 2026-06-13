# Database Schema — Single Source of Truth

> This file defines the database schema for the project.
> ZooCode uses this as the authoritative reference when generating or modifying database-related code.
> **Edit this file to reflect schema changes** — the AI agent will update code accordingly.

**Technology:** Flutter (Dart)
**Last Updated:** 2026-06-13 14:40

---

## Entities

### MarkdownFile

Represents a markdown file with metadata and content

#### Fields

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `id` | `String` | No | Unique identifier for the file session |
| `path` | `String` | Yes | File system path to the markdown file |
| `name` | `String` | No | Display name of the file |
| `content` | `String` | No | Raw markdown content |
| `lastModified` | `DateTime` | Yes | Last modification timestamp |
| `size` | `int` | No | File size in bytes |
| `hasUnsavedChanges` | `bool` | No | Whether the file has unsaved modifications |
| `encoding` | `String` | No | File encoding (default UTF-8) |

---

### EditorState

Current state of the markdown editor

#### Fields

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `currentFilePath` | `String` | Yes | Path of currently opened file |
| `editorContent` | `String` | No | Current text content in editor |
| `cursorPosition` | `int` | No | Current cursor position |
| `selectionStart` | `int` | Yes | Selection start position |
| `selectionEnd` | `int` | Yes | Selection end position |
| `isModified` | `bool` | No | Whether content has been modified |
| `wordCount` | `int` | No | Current word count |
| `lineCount` | `int` | No | Current line count |

#### Relationships

- **One To One** `MarkdownFile`: Current file being edited

---

### RecentFile

Recently opened markdown files for quick access

#### Fields

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `path` | `String` | No | Full file system path |
| `name` | `String` | No | Display name |
| `lastOpened` | `DateTime` | No | When the file was last opened |
| `exists` | `bool` | No | Whether the file still exists on disk |

---

### AppSettings

Application configuration and preferences

#### Fields

| Field | Type | Nullable | Description |
|-------|------|----------|-------------|
| `theme` | `String` | No | UI theme (light/dark/system) |
| `fontSize` | `double` | No | Editor font size |
| `fontFamily` | `String` | No | Editor font family |
| `autoSave` | `bool` | No | Enable auto-save feature |
| `autoSaveInterval` | `int` | No | Auto-save interval in seconds |
| `showPreview` | `bool` | No | Show markdown preview pane |
| `windowWidth` | `double` | Yes | Last window width |
| `windowHeight` | `double` | Yes | Last window height |
| `windowX` | `double` | Yes | Last window X position |
| `windowY` | `double` | Yes | Last window Y position |

---

## Additional Notes

This is a local desktop application with file-based storage. No traditional database is used - data is persisted through file operations and local preferences.

### Runtime State Providers (Riverpod, not persisted)

These are managed at runtime via Riverpod providers and are not persisted:

| Provider | Type | Description |
|----------|------|-------------|
| `localeProvider` | `StateProvider<String>` | Current UI language ('de' or 'en') |
| `showFormatToolbarProvider` | `StateProvider<bool>` | Format toolbar visibility |
| `showCheatSheetProvider` | `StateProvider<bool>` | Syntax list panel visibility |
| `currentFileProvider` | `StateNotifierProvider<MarkdownFile?>` | Currently open file |
| `editorContentProvider` | `StateNotifierProvider<String>` | Current editor text content |
| `feedbackProvider` | `StateNotifierProvider<String?>` | Feedback message |

---

## How to Modify This Schema

1. Edit the entity definitions above (add/remove/modify fields, relationships, etc.)
2. ZooCode will detect changes to this file and update:
   - Database migration files
   - Model/entity classes
   - API endpoints that interact with changed entities
   - Repository/data access layer code
