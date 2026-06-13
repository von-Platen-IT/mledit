import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../providers/app_providers.dart';

/// Status bar widget at the bottom of the editor.
///
/// Displays: file path, cursor position, word count, line count,
/// character count, and unsaved changes indicator.
class StatusBar extends ConsumerWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentFile = ref.watch(currentFileProvider);
    final wordCount = ref.watch(wordCountProvider);
    final lineCount = ref.watch(lineCountProvider);
    final charCount = ref.watch(characterCountProvider);
    final hasUnsaved = ref.watch(hasUnsavedChangesProvider);
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    final textColor = isDark
        ? const Color(0xFF808080)
        : const Color(0xFF6B6B6B);
    final bgColor = isDark ? const Color(0xFF252526) : const Color(0xFFF3F3F3);
    final borderColor = isDark
        ? const Color(0xFF3C3C3C)
        : const Color(0xFFE0E0E0);

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        children: [
          // File path / name
          Icon(
            currentFile != null && currentFile.hasUnsavedChanges
                ? Icons.circle
                : Icons.description,
            size: 10,
            color: currentFile != null && currentFile.hasUnsavedChanges
                ? Colors.orange
                : textColor,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              currentFile?.path ?? currentFile?.name ?? strings.statusNoFile,
              style: TextStyle(fontSize: 12, color: textColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Unsaved indicator
          if (hasUnsaved) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                strings.statusUnsaved,
                style: TextStyle(fontSize: 11, color: Colors.orange.shade300),
              ),
            ),
            const SizedBox(width: 12),
          ],

          // Word count
          _StatusItem(
            icon: Icons.text_fields,
            label: '$wordCount ${strings.statusWords}',
            color: textColor,
          ),
          _separator(borderColor),

          // Line count
          _StatusItem(
            icon: Icons.format_list_numbered,
            label: '$lineCount ${strings.statusLines}',
            color: textColor,
          ),
          _separator(borderColor),

          // Character count
          _StatusItem(
            icon: Icons.abc,
            label: '$charCount ${strings.statusChars}',
            color: textColor,
          ),
        ],
      ),
    );
  }

  Widget _separator(Color color) => Container(
    height: 14,
    width: 1,
    margin: const EdgeInsets.symmetric(horizontal: 8),
    color: color,
  );
}

class _StatusItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
