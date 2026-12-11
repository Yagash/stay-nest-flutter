import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// An inline banner that communicates a status message with an [AppIntent].
///
/// Supply [onDismiss] to show a close button (the parent decides whether to
/// remove the alert), and [actionLabel] + [onAction] for an inline action.
///
/// ```dart
/// AppAlert(
///   intent: AppIntent.warning,
///   title: 'Low storage',
///   message: 'Free up space to keep syncing.',
///   actionLabel: 'Manage',
///   onAction: () => openStorage(),
///   onDismiss: () => setState(() => _visible = false),
/// )
/// ```
class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.message,
    this.intent = AppIntent.info,
    this.title,
    this.icon,
    this.showIcon = true,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip = 'Dismiss',
    this.backgroundColor,
    this.foregroundColor,
    this.accentColor,
    this.borderRadius,
    this.padding,
  });

  /// Main text of the alert.
  final String message;

  /// Semantic intent; drives default colors and icon.
  final AppIntent intent;

  /// Optional bold heading above [message].
  final String? title;

  /// Overrides the intent icon.
  final IconData? icon;

  /// Whether to show the leading icon.
  final bool showIcon;

  /// Label of the optional inline action button.
  final String? actionLabel;

  /// Called when the action button is pressed.
  final VoidCallback? onAction;

  /// When non-null, a close button is shown that calls this callback.
  final VoidCallback? onDismiss;

  /// Tooltip / semantics label for the close button.
  final String dismissTooltip;

  /// Background override (defaults to the intent container color).
  final Color? backgroundColor;

  /// Text/icon color override (defaults to the intent on-container color).
  final Color? foregroundColor;

  /// Border / icon accent override (defaults to the intent main color).
  final Color? accentColor;

  /// Corner radius override (defaults to [AppRadius.lg]).
  final BorderRadius? borderRadius;

  /// Padding override.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.semantic.forIntent(intent);
    final bg = backgroundColor ?? colors.container;
    final fg = foregroundColor ?? colors.onContainer;
    final accent = accentColor ?? colors.main;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    final hasAction = actionLabel != null && onAction != null;

    return Semantics(
      container: true,
      liveRegion: true,
      label: '${intent.name} alert',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: radius,
          border: Border.all(color: accent.withValues(alpha: 0.5)),
        ),
        child: Padding(
          padding:
              padding ??
              EdgeInsetsDirectional.only(
                start: AppSpacing.lg,
                top: AppSpacing.md,
                bottom: AppSpacing.md,
                end: onDismiss != null ? AppSpacing.xs : AppSpacing.lg,
              ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showIcon) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Icon(icon ?? intent.icon, color: accent),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Text(
                            title!,
                            style: context.textStyles.titleSmall?.copyWith(
                              color: fg,
                            ),
                          ),
                        ),
                      Text(
                        message,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: fg,
                        ),
                      ),
                      if (hasAction)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: TextButton(
                            onPressed: onAction,
                            style: TextButton.styleFrom(
                              foregroundColor: fg,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                              ),
                              textStyle: context.textStyles.labelLarge,
                            ),
                            child: Text(actionLabel!),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (onDismiss != null)
                IconButton(
                  onPressed: onDismiss,
                  tooltip: dismissTooltip,
                  color: fg,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
