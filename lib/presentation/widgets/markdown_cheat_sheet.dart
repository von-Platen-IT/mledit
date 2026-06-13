import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../providers/app_providers.dart';

/// A compact, draggable floating panel showing a Markdown formatting cheat sheet.
///
/// Designed to be positioned next to the editor for quick reference.
/// Can be moved, resized, and closed by the user.
class MarkdownCheatSheet extends ConsumerStatefulWidget {
  final VoidCallback onClose;

  const MarkdownCheatSheet({super.key, required this.onClose});

  @override
  ConsumerState<MarkdownCheatSheet> createState() => _MarkdownCheatSheetState();
}

class _MarkdownCheatSheetState extends ConsumerState<MarkdownCheatSheet> {
  Offset _position = const Offset(100, 100);
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final headerBg = isDark ? const Color(0xFF252526) : const Color(0xFFF3F3F3);
    final borderColor = isDark
        ? const Color(0xFF3C3C3C)
        : const Color(0xFFE0E0E0);
    final textColor = isDark
        ? const Color(0xFFD4D4D4)
        : const Color(0xFF1E1E1E);
    final codeBg = isDark ? const Color(0xFF2D2D2D) : const Color(0xFFF5F5F5);
    final codeColor = isDark
        ? const Color(0xFFCE9178)
        : const Color(0xFFA31515);
    final dimColor = isDark ? const Color(0xFF808080) : const Color(0xFF6B6B6B);

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        color: bgColor,
        child: Container(
          width: 340,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ─── Header (draggable) ────────────────────────────
              GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _position += details.delta;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: headerBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                    ),
                    border: Border(bottom: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.menu_book, size: 14, color: dimColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          strings.cheatSheetTitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                      // Collapse toggle
                      InkWell(
                        onTap: () => setState(() => _isExpanded = !_isExpanded),
                        child: Icon(
                          _isExpanded ? Icons.unfold_less : Icons.unfold_more,
                          size: 16,
                          color: dimColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Close
                      InkWell(
                        onTap: widget.onClose,
                        child: Icon(Icons.close, size: 16, color: dimColor),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Content ───────────────────────────────────────
              if (_isExpanded)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 520),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Section(
                          title: strings.cheatSectionText,
                          entries: [
                            _CheatEntry(
                              syntax: '**bold**',
                              result: strings.cheatResultBold,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '*italic*',
                              result: strings.cheatResultItalic,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '~~strike~~',
                              result: strings.cheatResultStrike,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '`code`',
                              result: strings.cheatResultCode,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionHeadings,
                          entries: [
                            _CheatEntry(
                              syntax: '# Heading 1',
                              result: '',
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '## Heading 2',
                              result: '',
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '### Heading 3',
                              result: '',
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '#### Heading 4-6',
                              result: '',
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionLists,
                          entries: [
                            _CheatEntry(
                              syntax: '- item',
                              result: strings.cheatResultUnordered,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '1. item',
                              result: strings.cheatResultOrdered,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '- [ ] task',
                              result: strings.cheatResultCheckbox,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '- [x] done',
                              result: strings.cheatResultDone,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionLinks,
                          entries: [
                            _CheatEntry(
                              syntax: '[text](url)',
                              result: strings.cheatResultLink,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '![alt](url)',
                              result: strings.cheatResultImage,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionBlocks,
                          entries: [
                            _CheatEntry(
                              syntax: '> quote',
                              result: strings.cheatResultQuote,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '```',
                              result: strings.cheatResultCodeBlock,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '---',
                              result: strings.cheatResultDivider,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionTables,
                          entries: [
                            _CheatEntry(
                              syntax: '| A | B |',
                              result: strings.cheatResultTable,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                            _CheatEntry(
                              syntax: '|---|---|',
                              result: strings.cheatResultSeparator,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                        _Section(
                          title: strings.cheatSectionEscapes,
                          entries: [
                            _CheatEntry(
                              syntax: '\\* escaped',
                              result: strings.cheatResultSpecial,
                              codeBg: codeBg,
                              codeColor: codeColor,
                              textColor: textColor,
                              copiedText: strings.feedbackCopied,
                            ),
                          ],
                          dimColor: dimColor,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<_CheatEntry> entries;
  final Color dimColor;

  const _Section({
    required this.title,
    required this.entries,
    required this.dimColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: dimColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          ...entries,
        ],
      ),
    );
  }
}

class _CheatEntry extends StatelessWidget {
  final String syntax;
  final String result;
  final Color codeBg;
  final Color codeColor;
  final Color textColor;
  final String copiedText;

  const _CheatEntry({
    required this.syntax,
    required this.result,
    required this.codeBg,
    required this.codeColor,
    required this.textColor,
    required this.copiedText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        children: [
          // Syntax
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: syntax));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$copiedText $syntax'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: codeBg,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                syntax,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: codeColor,
                ),
              ),
            ),
          ),
          if (result.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              '→ $result',
              style: TextStyle(
                fontSize: 11,
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
