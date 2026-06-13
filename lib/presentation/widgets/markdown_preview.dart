import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown/markdown.dart' as md;

import '../../core/l10n/app_strings.dart';
import '../providers/app_providers.dart';

/// Widget that renders markdown content as formatted Flutter widgets.
///
/// Uses the flutter_markdown package for rendering.
/// Displays a split-view preview of the editor content.
class MarkdownPreviewWidget extends ConsumerWidget {
  final String markdownContent;

  const MarkdownPreviewWidget({super.key, required this.markdownContent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    return Container(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Preview header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF252526) : const Color(0xFFF3F3F3),
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? const Color(0xFF3C3C3C)
                      : const Color(0xFFE0E0E0),
                ),
              ),
            ),
            child: Text(
              strings.previewTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? const Color(0xFFCCCCCC)
                    : const Color(0xFF6B6B6B),
              ),
            ),
          ),
          // Markdown content
          Expanded(
            child: markdownContent.isEmpty
                ? Center(
                    child: Text(
                      strings.previewPlaceholder,
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF6B6B6B)
                            : const Color(0xFFB0B0B0),
                        fontSize: 14,
                      ),
                    ),
                  )
                : Markdown(
                    data: markdownContent,
                    selectable: true,
                    extensionSet: md.ExtensionSet.gitHubFlavored,
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: isDark
                            ? const Color(0xFFD4D4D4)
                            : const Color(0xFF1E1E1E),
                      ),
                      code: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        backgroundColor: isDark
                            ? const Color(0xFF2D2D2D)
                            : const Color(0xFFF5F5F5),
                        color: isDark
                            ? const Color(0xFFCE9178)
                            : const Color(0xFFA31515),
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2D2D2D)
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      blockquoteDecoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: isDark
                                ? const Color(0xFF90CAF9)
                                : const Color(0xFF1565C0),
                            width: 3,
                          ),
                        ),
                      ),
                      h1: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFD4D4D4)
                            : const Color(0xFF1E1E1E),
                      ),
                      h2: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFD4D4D4)
                            : const Color(0xFF1E1E1E),
                      ),
                      h3: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFD4D4D4)
                            : const Color(0xFF1E1E1E),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
