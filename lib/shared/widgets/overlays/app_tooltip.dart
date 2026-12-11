import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed [Tooltip] wrapper.
///
/// Provide [richMessage] for styled content; [message] is still required and
/// is used as the plain fallback text when [richMessage] is null.
///
/// ```dart
/// AppTooltip(
///   message: 'Copy link',
///   child: IconButton(icon: const Icon(Icons.link), onPressed: copy),
/// )
/// ```
class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.child,
    this.richMessage,
    this.preferBelow = true,
    this.waitDuration,
    this.showDuration,
    this.triggerMode,
    this.backgroundColor,
    this.textColor,
    this.borderRadius,
    this.padding,
  });

  /// Plain tooltip text.
  final String message;

  /// Widget the tooltip is attached to.
  final Widget child;

  /// Rich content; takes precedence over [message] when set.
  final InlineSpan? richMessage;

  /// Show below the child when there is room.
  final bool preferBelow;

  /// Hover delay before showing.
  final Duration? waitDuration;

  /// How long the tooltip stays visible after a long press / tap.
  final Duration? showDuration;

  /// How the tooltip is triggered on touch devices.
  final TooltipTriggerMode? triggerMode;

  /// Background color override (defaults to `inverseSurface`).
  final Color? backgroundColor;

  /// Text color override (defaults to `onInverseSurface`).
  final Color? textColor;

  /// Radius override.
  final BorderRadius? borderRadius;

  /// Padding override.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: richMessage == null ? message : null,
      richMessage: richMessage,
      preferBelow: preferBelow,
      waitDuration: waitDuration ?? AppDurations.slow,
      showDuration: showDuration,
      triggerMode: triggerMode,
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.colors.inverseSurface,
        borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.md),
      ),
      textStyle: context.textStyles.bodySmall?.copyWith(
        color: textColor ?? context.colors.onInverseSurface,
      ),
      child: child,
    );
  }
}
