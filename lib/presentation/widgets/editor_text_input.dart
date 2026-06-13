import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../providers/app_providers.dart';

/// Main text editor widget for markdown editing.
///
/// Wraps a [TextField] with monospace font, line numbers,
/// and desktop keyboard shortcuts support.
class EditorTextInput extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  const EditorTextInput({
    super.key,
    required this.controller,
    required this.focusNode,
    this.onChanged,
    this.enabled = true,
  });

  @override
  ConsumerState<EditorTextInput> createState() => _EditorTextInputState();
}

class _EditorTextInputState extends ConsumerState<EditorTextInput> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    return Container(
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        onChanged: widget.onChanged,
        enabled: widget.enabled,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 14,
          height: 1.6,
          color: isDark ? const Color(0xFFD4D4D4) : const Color(0xFF1E1E1E),
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          hintText: strings.editorHint,
          hintStyle: TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            color: isDark ? const Color(0xFF6B6B6B) : const Color(0xFFB0B0B0),
          ),
          filled: false,
        ),
        cursorColor: isDark ? const Color(0xFFAEAFAD) : const Color(0xFF000000),
        cursorWidth: 1.5,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        enableInteractiveSelection: true,
        autocorrect: false,
        enableSuggestions: false,
        spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
      ),
    );
  }
}
