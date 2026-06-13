import 'package:flutter/services.dart';

/// Defines a markdown formatting operation.
class FormatAction {
  final String name;
  final String prefix;
  final String suffix;
  final String? linePrefix;
  final bool isBlockFormat;

  const FormatAction({
    required this.name,
    this.prefix = '',
    this.suffix = '',
    this.linePrefix,
    this.isBlockFormat = false,
  });

  /// Inline format: wraps selection with prefix/suffix.
  const FormatAction.inline({
    required this.name,
    required this.prefix,
    required this.suffix,
  }) : linePrefix = null,
       isBlockFormat = false;

  /// Block/line format: prepends linePrefix to each line.
  const FormatAction.block({required this.name, required this.linePrefix})
    : prefix = '',
      suffix = '',
      isBlockFormat = true;
}

/// Predefined markdown formatting actions.
class MarkdownFormats {
  MarkdownFormats._();

  static const bold = FormatAction.inline(
    name: 'Bold',
    prefix: '**',
    suffix: '**',
  );

  static const italic = FormatAction.inline(
    name: 'Italic',
    prefix: '*',
    suffix: '*',
  );

  static const strikethrough = FormatAction.inline(
    name: 'Strikethrough',
    prefix: '~~',
    suffix: '~~',
  );

  static const inlineCode = FormatAction.inline(
    name: 'Inline Code',
    prefix: '`',
    suffix: '`',
  );

  static const link = FormatAction.inline(
    name: 'Link',
    prefix: '[',
    suffix: '](url)',
  );

  static const heading1 = FormatAction.block(
    name: 'Heading 1',
    linePrefix: '# ',
  );

  static const heading2 = FormatAction.block(
    name: 'Heading 2',
    linePrefix: '## ',
  );

  static const heading3 = FormatAction.block(
    name: 'Heading 3',
    linePrefix: '### ',
  );

  static const bulletList = FormatAction.block(
    name: 'Bullet List',
    linePrefix: '- ',
  );

  static const numberedList = FormatAction.block(
    name: 'Numbered List',
    linePrefix: '1. ',
  );

  static const blockquote = FormatAction.block(
    name: 'Blockquote',
    linePrefix: '> ',
  );

  static const codeBlock = FormatAction(
    name: 'Code Block',
    prefix: '```\n',
    suffix: '\n```',
    isBlockFormat: false,
  );

  static const horizontalRule = FormatAction(
    name: 'Horizontal Rule',
    linePrefix: '\n---\n',
    isBlockFormat: true,
  );

  /// All formatting actions for toolbar display.
  static const List<FormatAction> allInline = [
    bold,
    italic,
    strikethrough,
    inlineCode,
    link,
  ];

  static const List<FormatAction> allBlock = [
    heading1,
    heading2,
    heading3,
    bulletList,
    numberedList,
    blockquote,
    codeBlock,
    horizontalRule,
  ];

  static const List<FormatAction> all = [...allInline, ...allBlock];
}

/// Result of applying a format action.
class FormatResult {
  final String newText;
  final int newCursorPosition;
  final int newSelectionStart;
  final int newSelectionEnd;

  const FormatResult({
    required this.newText,
    required this.newCursorPosition,
    required this.newSelectionStart,
    required this.newSelectionEnd,
  });
}

/// Utility class for applying markdown formatting to text.
///
/// Handles both selection-based formatting (wrap selected text)
/// and line-based formatting (apply to current line when no selection).
class FormattingUtils {
  FormattingUtils._();

  /// Applies a [FormatAction] to the given text.
  ///
  /// [text] — the full editor content.
  /// [selection] — the current text selection.
  /// [action] — the format action to apply.
  ///
  /// Returns a [FormatResult] with the new text and cursor positions.
  static FormatResult applyFormat({
    required String text,
    required TextSelection selection,
    required FormatAction action,
  }) {
    final selectedText = selection.textInside(text);
    final hasSelection = selection.isValid && selection.start != selection.end;

    if (hasSelection && selectedText.isNotEmpty) {
      return _applyToSelection(text, selection, action);
    } else {
      return _applyToCurrentLine(text, selection, action);
    }
  }

  /// Applies formatting to the currently selected text.
  static FormatResult _applyToSelection(
    String text,
    TextSelection selection,
    FormatAction action,
  ) {
    final start = selection.start;
    final end = selection.end;
    final selectedText = selection.textInside(text);

    if (action.isBlockFormat && action.linePrefix != null) {
      // Block format: apply line prefix to each selected line
      return _applyBlockFormatToSelection(text, selection, action);
    }

    // Inline format: wrap selection
    final before = text.substring(0, start);
    final after = text.substring(end);
    final wrapped = '${action.prefix}$selectedText${action.suffix}';

    final newText = '$before$wrapped$after';
    final newStart = start + action.prefix.length;
    final newEnd = newStart + selectedText.length;

    return FormatResult(
      newText: newText,
      newCursorPosition: newEnd,
      newSelectionStart: newStart,
      newSelectionEnd: newEnd,
    );
  }

  /// Applies a block format to selected lines.
  static FormatResult _applyBlockFormatToSelection(
    String text,
    TextSelection selection,
    FormatAction action,
  ) {
    final start = selection.start;
    final end = selection.end;

    // Find line boundaries
    final lineStart = _findLineStart(text, start);
    final lineEnd = _findLineEnd(text, end);

    final selectedLines = text.substring(lineStart, lineEnd);
    final lines = selectedLines.split('\n');
    final prefix = action.linePrefix!;

    // Toggle: if all lines already have prefix, remove it
    final allHavePrefix = lines.every(
      (line) => line.startsWith(prefix) || line.isEmpty,
    );

    final processedLines = lines.map((line) {
      if (line.isEmpty) return line;
      if (allHavePrefix) {
        return line.startsWith(prefix) ? line.substring(prefix.length) : line;
      }
      return '$prefix$line';
    }).toList();

    final processedText = processedLines.join('\n');
    final before = text.substring(0, lineStart);
    final after = text.substring(lineEnd);

    final newText = '$before$processedText$after';
    final offsetDiff = processedText.length - selectedLines.length;

    return FormatResult(
      newText: newText,
      newCursorPosition: end + offsetDiff,
      newSelectionStart:
          start + (allHavePrefix ? -prefix.length : prefix.length),
      newSelectionEnd: end + offsetDiff,
    );
  }

  /// Applies formatting to the current line (when no text is selected).
  static FormatResult _applyToCurrentLine(
    String text,
    TextSelection position,
    FormatAction action,
  ) {
    final cursorPos = position.isValid ? position.start : 0;

    // Find current line boundaries
    final lineStart = _findLineStart(text, cursorPos);
    final lineEnd = _findLineEnd(text, cursorPos);
    final currentLine = text.substring(lineStart, lineEnd);

    if (action.isBlockFormat && action.linePrefix != null) {
      return _applyBlockFormatToLine(
        text,
        lineStart,
        lineEnd,
        currentLine,
        action,
      );
    }

    // Inline format on whole line: wrap the line content
    final trimmedLine = currentLine.trim();
    if (trimmedLine.isEmpty) {
      // Insert placeholder
      final placeholder = '${action.prefix}text${action.suffix}';
      final before = text.substring(0, lineStart);
      final after = text.substring(lineEnd);
      final newText = '$before$placeholder$after';
      return FormatResult(
        newText: newText,
        newCursorPosition: lineStart + action.prefix.length,
        newSelectionStart: lineStart + action.prefix.length,
        newSelectionEnd: lineStart + action.prefix.length + 4, // "text"
      );
    }

    // Wrap the entire line content
    final before = text.substring(0, lineStart);
    final after = text.substring(lineEnd);
    final wrapped = '${action.prefix}$trimmedLine${action.suffix}';
    final newText = '$before$wrapped$after';

    final newStart = lineStart + action.prefix.length;
    final newEnd = newStart + trimmedLine.length;

    return FormatResult(
      newText: newText,
      newCursorPosition: newEnd,
      newSelectionStart: newStart,
      newSelectionEnd: newEnd,
    );
  }

  /// Applies a block format to a single line.
  static FormatResult _applyBlockFormatToLine(
    String text,
    int lineStart,
    int lineEnd,
    String currentLine,
    FormatAction action,
  ) {
    final prefix = action.linePrefix!;
    final before = text.substring(0, lineStart);
    final after = text.substring(lineEnd);

    // Toggle behavior: if line already starts with prefix, remove it
    if (currentLine.startsWith(prefix)) {
      final stripped = currentLine.substring(prefix.length);
      final newText = '$before$stripped$after';
      return FormatResult(
        newText: newText,
        newCursorPosition: lineStart + stripped.length,
        newSelectionStart: lineStart,
        newSelectionEnd: lineStart + stripped.length,
      );
    }

    // Remove other heading prefixes for headings
    String cleanLine = currentLine;
    if (action.name.startsWith('Heading')) {
      cleanLine = _removeHeadingPrefix(currentLine);
    }

    final formatted = '$prefix$cleanLine';
    final newText = '$before$formatted$after';
    final offsetDiff = prefix.length - (currentLine.length - cleanLine.length);

    return FormatResult(
      newText: newText,
      newCursorPosition: cursorPos(lineStart, cleanLine.length, offsetDiff),
      newSelectionStart: lineStart + prefix.length,
      newSelectionEnd: lineStart + formatted.length,
    );
  }

  static int cursorPos(int lineStart, int lineLen, int offsetDiff) {
    return lineStart + lineLen + offsetDiff;
  }

  /// Finds the start of the line containing [position].
  static int _findLineStart(String text, int position) {
    if (position <= 0) return 0;
    final idx = text.lastIndexOf('\n', position - 1);
    return idx == -1 ? 0 : idx + 1;
  }

  /// Finds the end of the line containing [position] (before the newline).
  static int _findLineEnd(String text, int position) {
    if (position >= text.length) return text.length;
    final idx = text.indexOf('\n', position);
    return idx == -1 ? text.length : idx;
  }

  /// Removes any heading prefix (# ## ### etc.) from a line.
  static String _removeHeadingPrefix(String line) {
    return line.replaceFirst(RegExp(r'^#{1,6}\s*'), '');
  }
}
