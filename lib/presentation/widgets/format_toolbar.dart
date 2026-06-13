import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatting_utils.dart';
import '../providers/app_providers.dart';

/// Callback for format action with the selected [FormatAction].
typedef FormatCallback = void Function(FormatAction action);

/// Toolbar widget displaying formatting buttons.
///
/// Shows buttons for inline and block markdown formatting.
/// Can be toggled visible/hidden. Organized in logical groups
/// with dividers between inline and block formats.
class FormatToolbar extends ConsumerWidget {
  final FormatCallback onFormat;
  final VoidCallback onClose;

  const FormatToolbar({
    super.key,
    required this.onFormat,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    final bgColor = isDark ? const Color(0xFF252526) : const Color(0xFFF3F3F3);
    final borderColor = isDark
        ? const Color(0xFF3C3C3C)
        : const Color(0xFFE0E0E0);
    final iconColor = isDark
        ? const Color(0xFFCCCCCC)
        : const Color(0xFF444444);

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          // ─── Inline Format Buttons ──────────────────────────────
          _FormatButton(
            icon: Icons.format_bold,
            tooltip: strings.tooltipBold,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.bold),
          ),
          _FormatButton(
            icon: Icons.format_italic,
            tooltip: strings.tooltipItalic,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.italic),
          ),
          _FormatButton(
            icon: Icons.strikethrough_s,
            tooltip: strings.tooltipStrikethrough,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.strikethrough),
          ),
          _FormatButton(
            icon: Icons.code,
            tooltip: strings.tooltipInlineCode,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.inlineCode),
          ),
          _FormatButton(
            icon: Icons.link,
            tooltip: strings.tooltipLink,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.link),
          ),

          _ToolbarDivider(color: borderColor),

          // ─── Heading Buttons ────────────────────────────────────
          _FormatButton(
            label: 'H1',
            tooltip: strings.tooltipHeading1,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.heading1),
          ),
          _FormatButton(
            label: 'H2',
            tooltip: strings.tooltipHeading2,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.heading2),
          ),
          _FormatButton(
            label: 'H3',
            tooltip: strings.tooltipHeading3,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.heading3),
          ),

          _ToolbarDivider(color: borderColor),

          // ─── Block Format Buttons ───────────────────────────────
          _FormatButton(
            icon: Icons.format_list_bulleted,
            tooltip: strings.tooltipBulletList,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.bulletList),
          ),
          _FormatButton(
            icon: Icons.format_list_numbered,
            tooltip: strings.tooltipNumberedList,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.numberedList),
          ),
          _FormatButton(
            icon: Icons.format_quote,
            tooltip: strings.tooltipBlockquote,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.blockquote),
          ),
          _FormatButton(
            icon: Icons.data_object,
            tooltip: strings.tooltipCodeBlock,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.codeBlock),
          ),
          _FormatButton(
            icon: Icons.horizontal_rule,
            tooltip: strings.tooltipHorizontalRule,
            color: iconColor,
            onPressed: () => onFormat(MarkdownFormats.horizontalRule),
          ),

          const Spacer(),

          // Close button
          _FormatButton(
            icon: Icons.close,
            tooltip: strings.tooltipHideToolbar,
            color: iconColor,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// A single format button in the toolbar.
class _FormatButton extends StatelessWidget {
  final IconData? icon;
  final String? label;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _FormatButton({
    this.icon,
    this.label,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: SizedBox(
        width: 32,
        height: 32,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: Center(
            child: icon != null
                ? Icon(icon, size: 18, color: color)
                : Text(
                    label!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Vertical divider for the toolbar.
class _ToolbarDivider extends StatelessWidget {
  final Color color;

  const _ToolbarDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color,
    );
  }
}
