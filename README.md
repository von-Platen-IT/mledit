# MD-Editor Desktop-Anwendung – Technische Spezifikation

## 1. Projektübersicht

**Ziel:** Eine plattformunabhängige Desktop-Anwendung zum Öffnen, Bearbeiten und Speichern von Markdown-Dateien (.md).

**Plattformen:** Windows, macOS, Linux
**Framework:** Flutter (3.41+)
**State Management:** Riverpod
**Architektur:** Clean Architecture mit OOP-Prinzipien
**Sprachen:** Deutsch, Englisch (umschaltbar über Menü)

---

## 2. Technische Anforderungen

### Projektstruktur
```
lib/
├── main.dart
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── l10n/
│   │   └── app_strings.dart          # Lokalisierung (DE/EN)
│   └── utils/
│       ├── file_utils.dart
│       └── formatting_utils.dart      # Markdown-Formatierungslogik
├── data/
│   ├── models/
│   │   ├── markdown_file.dart
│   │   ├── editor_state.dart
│   │   ├── recent_file.dart
│   │   └── app_settings.dart
│   ├── repositories/
│   │   ├── file_repository.dart       # Abstrakt
│   │   └── file_repository_impl.dart  # Implementierung
│   └── services/
│       ├── file_service.dart
│       ├── recent_files_service.dart
│       └── settings_service.dart
├── domain/
│   ├── entities/
│   │   └── markdown_file_entity.dart
│   └── usecases/
│       ├── open_file_use_case.dart
│       ├── save_file_use_case.dart
│       ├── create_new_file_use_case.dart
│       └── delete_file_use_case.dart
└── presentation/
    ├── providers/
    │   └── app_providers.dart
    ├── screens/
    │   └── main_screen.dart
    ├── widgets/
    │   ├── editor_text_input.dart
    │   ├── format_toolbar.dart        # Formatierungsleiste
    │   ├── markdown_cheat_sheet.dart   # Syntax-Liste (draggable)
    │   ├── markdown_preview.dart
    │   ├── menu_bar.dart              # DE/EN Menü + Shortcuts
    │   ├── split_view.dart            # Resizable Split-View
    │   └── status_bar.dart
    └── theme/
        └── app_theme.dart
```

### Dependencies (pubspec.yaml)
- **flutter_riverpod** – State Management
- **file_picker** – Dateiauswahl Dialog
- **path_provider** – Plattformspezifische Pfade
- **path** – OS-unabhängige Pfad-Manipulation
- **markdown** – Markdown Parsing
- **flutter_markdown** – Live-Preview Rendering
- **google_fonts** – Typografie
- **uuid** – Eindeutige IDs für Session-Management
- **shared_preferences** – Persistente Einstellungen
- **window_manager** – Fenster-Management

---

## 3. Kernarchitektur

### 3.1 Data Layer (data/)

**Models:**
- `MarkdownFile` – Repräsentation einer MD-Datei mit Metadaten (Pfad, Datum, Größe, Inhalt, Änderungsstatus)
- `EditorState` – Zustand des Editors (aktueller Dateipfad, Inhalt, ungespeicherte Änderungen)
- `RecentFile` – Zuletzt geöffnete Dateien (JSON-serialisierbar)
- `AppSettings` – App-Konfiguration (Thema, Schriftgröße, Auto-Save, Sprache)

**Repositories:**
- `FileRepository` – Abstraktion für Dateioperationen (unabhängig von Plattform)
- Implementierung: `FileRepositoryImpl` – Nutzt `File` aus dart:io für echte Dateisystem-Operationen

**Services:**
- `FileService` – Low-Level Datei-I/O (read, write, exists, delete)
- `RecentFilesService` – Verwaltet zuletzt geöffnete Dateien (SharedPreferences)
- `SettingsService` – Persistiert App-Einstellungen (SharedPreferences)

### 3.2 Domain Layer (domain/)

**Entities:**
- `MarkdownFileEntity` – Geschäftslogik-relevante Eigenschaften einer MD-Datei (Berechnungen, Validierung)

**UseCases:**
- `OpenFileUseCase` – Öffnet eine MD-Datei, validiert Inhalt und Größe
- `SaveFileUseCase` – Speichert Änderungen mit Fehlerbehandlung (Save + Save As)
- `CreateNewFileUseCase` – Erstellt neue leere MD-Datei
- `DeleteFileUseCase` – Löscht eine Datei vom Dateisystem und aus Recent Files

### 3.3 Presentation Layer (presentation/)

**Providers (Riverpod):**
- `fileServiceProvider` – Singleton für FileService
- `fileRepositoryProvider` – Singleton für FileRepository
- `openFileUseCaseProvider` / `saveFileUseCaseProvider` / `createNewFileUseCaseProvider` / `deleteFileUseCaseProvider`
- `currentFileProvider` – StateNotifier<MarkdownFile?> für aktuell geöffnete Datei
- `editorContentProvider` – StateNotifier<String> für Editor-Inhalt (entkoppelt von Datei)
- `settingsProvider` – StateNotifier<AppSettings> für Einstellungen
- `recentFilesProvider` – AsyncValue<List<RecentFile>> für zuletzt geöffnete Dateien
- `feedbackProvider` – StateNotifier<String?> für Feedback-Meldungen
- `showFormatToolbarProvider` – StateProvider<bool> für Toolbar-Sichtbarkeit
- `showCheatSheetProvider` – StateProvider<bool> für Syntax-Liste Sichtbarkeit
- `localeProvider` – StateProvider<String> für aktuelle Sprache ('de'/'en')
- `hasUnsavedChangesProvider` / `currentFileTitleProvider` / `wordCountProvider` / `lineCountProvider` / `characterCountProvider` – Computed Provider

**Screens:**
- `MainScreen` – Hauptfenster mit Editor-Layout
  - Native Menüleiste (Datei, Bearbeiten, Formatierung, Ansicht, Hilfe)
  - Resizable Split-View: Editor (links) + optional Preview (rechts) mit draggable Divider
  - Formatierungsleiste über dem Editor (togglebar)
  - Statusleiste mit Dateipfad, Wortanzahl, Zeilenanzahl, Zeichenanzahl
  - Syntax-Liste als draggable Floating-Panel

**Widgets:**
- `EditorTextInput` – Text-Editor mit monospace Font
- `FormatToolbar` – Formatierungsleiste mit 13 Buttons (Bold, Italic, H1-H3, Listen, etc.)
- `MarkdownPreviewWidget` – Rendert Markdown als Flutter-Widgets (flutter_markdown)
- `MenuBarWidget` – Native Menüleiste mit DE/EN Lokalisierung + Keyboard-Shortcuts
- `StatusBar` – Zeigt Editor-Metadaten und Status (lokalisiert)
- `SplitView` – Resizable horizontaler Split mit Quick-Ratio-Buttons (Editor Full, 50/50, Preview Full)
- `MarkdownCheatSheet` – Draggable Syntax-Referenz mit Copy-to-Clipboard

---

## 4. Funktionale Anforderungen

### 4.1 Dateioperationen
1. **Öffnen:** Dateiauswahl-Dialog → Datei laden → In Editor anzeigen
2. **Speichern:** Inhalt schreiben → Änderungsstatus zurücksetzen → Feedback anzeigen
3. **Speichern unter:** Dialog für neuen Pfad → Datei erstellen/überschreiben
4. **Neu:** Editor leeren → Neustatus setzen
5. **Validierung:** Prüfe .md-Dateiendung; Warnung bei großen Dateien (>10MB)

### 4.2 Editor-Funktionalität
- **Formatierungsleiste:** Toolbar mit Buttons für Bold, Italic, Strikethrough, Inline Code, Link, H1-H3, Listen, Blockquote, Code Block, Trennlinie
- **Formatierungslogik:** Selektionsbasiert (markierter Text wird umschlossen) oder zeilenbasiert (gesamte aktuelle Zeile bei keiner Selektion)
- **Änderungsverfolgung:** Markiere ungespeicherte Änderungen im Titel (•-Symbol)
- **Undo/Redo:** Nutze Flutters eingebauten TextEditingController mit History
- **Auto-Save:** Konfigurierbarer Debounced Auto-Save (Standard 30s)

### 4.3 UI/UX
- **Responsive Layout:** Anpassung bei Fenstergrößenänderung
- **Dark/Light Mode:** System-Präferenz respektieren oder Manual-Schalter
- **Resizable Split-View:** Draggable Divider zwischen Editor und Preview mit Quick-Ratio-Buttons
- **Syntax-Liste:** Draggable Cheat Sheet mit allen Markdown-Formatierungen, Copy-to-Clipboard
- **Mehrsprachigkeit:** Deutsch und Englisch, umschaltbar über Ansicht → Sprache
- **Keyboard-Shortcuts:** Siehe Abschnitt 5

### 4.4 Keyboard-Shortcuts

| Shortcut | Aktion |
|----------|--------|
| `Ctrl+N` | Neue Datei |
| `Ctrl+O` | Öffnen |
| `Ctrl+S` | Speichern |
| `Ctrl+Shift+S` | Speichern unter |
| `Ctrl+Q` | Beenden |
| `Ctrl+Z` | Rückgängig |
| `Ctrl+Shift+Z` | Wiederholen |
| `Ctrl+A` | Alles auswählen |
| `Ctrl+B` | **Fett** |
| `Ctrl+I` | *Kursiv* |
| `Ctrl+Shift+X` | ~~Durchgestrichen~~ |
| `Ctrl+E` | `Inline-Code` |
| `Ctrl+K` | Link einfügen |
| `Ctrl+1` | Heading 1 |
| `Ctrl+2` | Heading 2 |
| `Ctrl+3` | Heading 3 |
| `Ctrl+P` | Vorschau ein/aus |
| `Ctrl+T` | Formatierungsleiste ein/aus |
| `Ctrl+H` | Syntax-Liste ein/aus |

---

## 5. State Management (Riverpod)

### Editor-State Flow
```
Benutzer öffnet Datei
    ↓
FileRepository.openFile() → MarkdownFile geladen
    ↓
CurrentFileNotifier aktualisiert
    ↓
EditorContentNotifier mit Inhalt gefüllt
    ↓
UI re-rendert
    ↓
Benutzer bearbeitet Text → EditorContentNotifier aktualisiert
    ↓
UnsavedChangesProvider zeigt Status
    ↓
Speichern → SaveFileUseCase → CurrentFileNotifier + UnsavedChangesProvider reset
```

### Provider-Verantwortlichkeiten
- **FileRepository:** Datei-I/O Abstraktionsschicht
- **CurrentFile:** Welche Datei ist aktuell offen?
- **EditorContent:** Was ist der aktuelle Textinhalt?
- **UnsavedChanges:** Berechnete Eigenschaft (Content ≠ Dateiinhalt)
- **RecentFiles:** Für Quick-Access-Menü
- **Settings:** App-Konfiguration (Thema, Sprache, Auto-Save, Schrift)
- **locale:** Aktuelle UI-Sprache ('de' oder 'en')
- **showFormatToolbar:** Sichtbarkeit der Formatierungsleiste
- **showCheatSheet:** Sichtbarkeit der Syntax-Liste

---

## 6. Fehlerbehandlung

**Fehlertypen:**
- `FileRepositoryException` – Allgemeine Dateioperation-Fehler
- `OpenFileException` – Fehler beim Öffnen (nicht gefunden, ungültig, zu groß)
- `SaveFileException` – Fehler beim Speichern (kein Pfad, Berechtigung)
- `DeleteFileException` – Fehler beim Löschen

**Benutzer-Feedback:**
- Snackbars für erfolgreiche Operationen (Datei gespeichert)
- Snackbars mit Fehlermeldungen (rot) bei Fehlern
- Lokalisierte Fehlermeldungen (DE/EN)

---

## 7. Lokalisierung

### System
- **Datei:** `lib/core/l10n/app_strings.dart`
- **Provider:** `localeProvider` (StateProvider<String>, Standard: 'de')
- **Umschaltung:** Ansicht → Sprache → Deutsch / English
- **Umfang:** 120+ übersetzte Strings (Menüs, Tooltips, Status, Dialoge, Cheat Sheet, Feedback)

### Unterstützte Sprachen
- **Deutsch (de)** – Standard
- **English (en)**

---

## 8. Technische Details

### Dateisystem-Abstraktionen
- **Pfad-Handling:** Nutze `path` Package für OS-unabhängige Pfad-Manipulation
- **Encoding:** UTF-8 standardmäßig für alle Markdown-Dateien
- **Locking:** Einfaches Check vor Überschreiben

### Performance
- UI-Responsiveness: Synchrone Formatierungsoperationen ohne Blocking
- Debouncing für Auto-Save (30s Standard, konfigurierbar)
- Lazy-Loading für sehr große Dateien (>5MB Warnung, >10MB Blockierung)

### Desktop-Spezifische Anforderungen
- **Window Manager:** Fensterposition/größe persistieren
- **Fenster-Icon:** Benutzerdefiniertes App-Icon
- **Native Menüleiste:** File, Edit, Format, View, Help mit Keyboard-Shortcuts

---

## 9. Testing-Strategie

- **Unit Tests:** FileRepository, UseCases, FormattingUtils
- **Widget Tests:** EditorScreen, MenuBar, FormatToolbar, SplitView
- **Integration Tests:** Öffnen → Bearbeiten → Formatieren → Speichern Workflow
- **Mock-Daten:** Fixture .md-Dateien für Tests

---

## 10. Status der Implementierung

### Implementiert ✅
- Clean Architecture (Data, Domain, Presentation Layer)
- Dateioperationen (Öffnen, Speichern, Speichern unter, Neu)
- Editor mit Änderungsverfolgung
- Formatierungsleiste mit 13 Format-Buttons
- Formatierungslogik (selektionsbasiert und zeilenbasiert)
- Resizable Split-View (Editor + Preview) mit Quick-Ratio-Buttons
- Syntax-Liste (draggable Cheat Sheet mit Copy-to-Clipboard)
- Native Menüleiste mit Keyboard-Shortcuts (20+ Shortcuts)
- Dark/Light Theme mit System-Präferenz
- Statusleiste (Wortanzahl, Zeilen, Zeichen, Änderungsstatus)
- Mehrsprachigkeit (DE/EN) mit Menü-Sprachumschaltung
- Auto-Save mit konfigurierbarem Intervall
- Recent Files mit Persistierung
- App-Einstellungen Persistierung (SharedPreferences)
- Fehlerbehandlung mit lokalisierten Benutzer-Feedback

### Optional / Geplant
- Drag & Drop Datei-Öffnung
- Suchfunktion (Strg+F)
- Syntax-Highlighting im Editor
- Export zu HTML/PDF
- Plugin-System
- Window-Position Persistierung
- Unit/Widget/Integration Tests
