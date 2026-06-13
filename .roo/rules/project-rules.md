# Project Development Rules

> These rules guide ZooCode's behavior when working on this project.

---

## General Project Rules

1. Follow Clean Architecture principles with strict layer separation (data, domain, presentation)

2. Use Riverpod for all state management with proper provider scoping and lifecycle management

3. Implement proper error handling for all file operations with user-friendly feedback

4. Ensure cross-platform compatibility for Windows, macOS, and Linux desktop environments

5. Use UTF-8 encoding for all markdown files and handle large files (>10MB) with appropriate warnings

6. Implement keyboard shortcuts following desktop conventions (Ctrl+O, Ctrl+S, Ctrl+N, etc.)

7. Follow Flutter desktop best practices with native menu bars and window management

8. Write comprehensive tests for all layers: unit tests for repositories and use cases, widget tests for UI components

9. Use the path package for all file system path operations to ensure cross-platform compatibility

10. Implement debounced auto-save functionality with configurable intervals

11. Support both light and dark themes with system preference detection

12. Ensure responsive UI that adapts to window resizing and different screen sizes

13. Use proper dependency injection through Riverpod providers for testability

14. Implement drag-and-drop support for opening markdown files

15. Follow Material Design 3 guidelines while maintaining desktop-appropriate UX patterns

16. Keep the codebase modular with single-responsibility classes and clear interfaces

17. Implement proper memory management and dispose of resources appropriately

18. Use meaningful error messages and provide actionable feedback to users

19. Maintain consistent code formatting and follow Dart/Flutter style guidelines

20. Implement proper validation for markdown files and handle edge cases gracefully

## Localization Rules

21. All user-facing strings MUST be localized using `AppStrings.of(locale)` from `lib/core/l10n/app_strings.dart`

22. Supported languages are Deutsch (de) and English (en), with Deutsch as the default

23. The active language is controlled by `localeProvider` (StateProvider<String>) in app_providers.dart

24. Language can be switched via View → Sprache/Language → Deutsch / English

25. Widgets that display localized text should either be ConsumerWidget or receive the locale as a constructor parameter

26. All new UI strings must be added to both `_GermanStrings` and `_EnglishStrings` in app_strings.dart

## Formatting Rules

27. Markdown formatting operations must support both selection-based and line-based application

28. Formatting keyboard shortcuts follow standard conventions: Ctrl+B (Bold), Ctrl+I (Italic), etc.

29. The format toolbar must be toggleable and its visibility state persisted via showFormatToolbarProvider

30. The syntax list (cheat sheet) must be a draggable floating overlay, toggleable via Ctrl+H

## Split View Rules

31. The editor/preview split must use the SplitView widget with a draggable divider

32. Quick-ratio buttons (Editor Full, 50/50, Preview Full) must be embedded in the divider

33. Split ratio must also be controllable via the View menu
