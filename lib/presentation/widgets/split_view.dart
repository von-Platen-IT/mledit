import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../providers/app_providers.dart';

/// A resizable horizontal split view with a draggable divider.
///
/// Shows [leftWidget] and [rightWidget] side by side with a
/// draggable divider between them. Includes quick-access buttons
/// for common split ratios (Editor Full, 50/50, Preview Full).
///
/// The split ratio can be controlled externally via [splitNotifier].
class SplitView extends ConsumerStatefulWidget {
  final Widget leftWidget;
  final Widget rightWidget;

  /// Notifier for the left pane fraction (0.0 to 1.0).
  /// Can be used to control the split ratio from outside.
  final ValueNotifier<double>? splitNotifier;

  /// Initial fraction of the left pane (0.0 to 1.0). Default 0.5.
  final double initialLeftFraction;

  const SplitView({
    super.key,
    required this.leftWidget,
    required this.rightWidget,
    this.splitNotifier,
    this.initialLeftFraction = 0.5,
  });

  @override
  ConsumerState<SplitView> createState() => SplitViewState();
}

class SplitViewState extends ConsumerState<SplitView> {
  late double _leftFraction;
  late ValueNotifier<double> _notifier;

  @override
  void initState() {
    super.initState();
    _leftFraction = widget.initialLeftFraction.clamp(0.1, 0.9);
    _notifier = widget.splitNotifier ?? ValueNotifier(_leftFraction);
    _notifier.addListener(_onNotifierChanged);
  }

  @override
  void dispose() {
    _notifier.removeListener(_onNotifierChanged);
    if (widget.splitNotifier == null) {
      _notifier.dispose();
    }
    super.dispose();
  }

  void _onNotifierChanged() {
    if ((_notifier.value - _leftFraction).abs() > 0.001) {
      setState(() {
        _leftFraction = _notifier.value.clamp(0.1, 0.9);
      });
    }
  }

  /// Sets a specific split ratio from code.
  void setRatio(double fraction) {
    final clamped = fraction.clamp(0.1, 0.9);
    _notifier.value = clamped;
    setState(() {
      _leftFraction = clamped;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dividerColor = isDark
        ? const Color(0xFF3C3C3C)
        : const Color(0xFFE0E0E0);
    final hoverColor = isDark
        ? const Color(0xFF90CAF9)
        : const Color(0xFF1565C0);
    final locale = ref.watch(localeProvider);
    final strings = AppStrings.of(locale);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final dividerWidth = 6.0;
        final availableWidth = totalWidth - dividerWidth;
        final leftWidth = (availableWidth * _leftFraction).clamp(
          100.0,
          availableWidth - 100.0,
        );
        final rightWidth = availableWidth - leftWidth;

        return Row(
          children: [
            // Left pane (Editor)
            SizedBox(width: leftWidth, child: widget.leftWidget),

            // Draggable divider with ratio buttons
            GestureDetector(
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _leftFraction =
                      ((leftWidth + details.delta.dx) / availableWidth).clamp(
                        0.1,
                        0.9,
                      );
                  _notifier.value = _leftFraction;
                });
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: Container(
                  width: dividerWidth,
                  color: dividerColor,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Editor Full button (expand left)
                      _RatioButton(
                        icon: Icons.chevron_left,
                        tooltip: strings.splitEditorFull,
                        color: dividerColor,
                        hoverColor: hoverColor,
                        onTap: () => setRatio(0.9),
                      ),
                      const SizedBox(height: 2),
                      // 50/50 button
                      _RatioButton(
                        icon: Icons.drag_indicator,
                        tooltip: strings.split50,
                        color: dividerColor,
                        hoverColor: hoverColor,
                        onTap: () => setRatio(0.5),
                        size: 14,
                      ),
                      const SizedBox(height: 2),
                      // Preview Full button (expand right)
                      _RatioButton(
                        icon: Icons.chevron_right,
                        tooltip: strings.splitPreviewFull,
                        color: dividerColor,
                        hoverColor: hoverColor,
                        onTap: () => setRatio(0.1),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Right pane (Preview)
            SizedBox(width: rightWidth, child: widget.rightWidget),
          ],
        );
      },
    );
  }
}

/// Small circular button embedded in the divider.
class _RatioButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color hoverColor;
  final VoidCallback onTap;
  final double size;

  const _RatioButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.hoverColor,
    required this.onTap,
    this.size = 12,
  });

  @override
  State<_RatioButton> createState() => _RatioButtonState();
}

class _RatioButtonState extends State<_RatioButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: _hovered ? widget.hoverColor : Colors.transparent,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Icon(
              widget.icon,
              size: widget.size,
              color: _hovered
                  ? Colors.white
                  : widget.color.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
