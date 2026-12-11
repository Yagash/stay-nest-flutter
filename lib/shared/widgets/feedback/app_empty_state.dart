import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A centered placeholder for screens/lists with nothing to show.
///
/// Also used as the layout for [AppErrorState]-style messages via
/// [iconColor] / [iconBackgroundColor] overrides.
///
/// ```dart
/// AppEmptyState(
///   title: 'No orders yet',
///   message: 'When you place an order it will show up here.',
///   icon: Icons.receipt_long_outlined,
///   actionLabel: 'Start shopping',
///   onAction: () => context.go('/products'),
/// )
/// ```
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.iconColor,
    this.iconBackgroundColor,
    this.padding,
    this.compact = false,
  });

  /// Heading text.
  final String title;

  /// Supporting text.
  final String? message;

  /// Illustration icon.
  final IconData? icon;

  /// Label of the optional call-to-action button.
  final String? actionLabel;

  /// Called when the action is pressed.
  final VoidCallback? onAction;

  /// Optional icon for the action button.
  final IconData? actionIcon;

  /// Icon color override (defaults to `colorScheme.primary`).
  final Color? iconColor;

  /// Icon circle background override.
  final Color? iconBackgroundColor;

  /// Outer padding override.
  final EdgeInsetsGeometry? padding;

  /// Smaller icon and spacing, for use inside cards.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fgIcon = iconColor ?? colors.primary;
    final bgIcon = iconBackgroundColor ?? fgIcon.withValues(alpha: 0.12);
    final iconSize = compact ? AppSpacing.xl : AppSpacing.xxxl;
    final gap = compact ? AppSpacing.md : AppSpacing.lg;
    final hasAction = actionLabel != null && onAction != null;

    return Padding(
      padding:
          padding ?? EdgeInsets.all(compact ? AppSpacing.lg : AppSpacing.xxl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: bgIcon,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(gap),
                  child: ExcludeSemantics(
                    child: Icon(icon, size: iconSize, color: fgIcon),
                  ),
                ),
              ),
              SizedBox(height: gap),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: compact
                    ? context.textStyles.titleMedium
                    : context.textStyles.titleLarge,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (hasAction) ...[
              SizedBox(height: gap + AppSpacing.xs),
              actionIcon == null
                  ? FilledButton(onPressed: onAction, child: Text(actionLabel!))
                  : FilledButton.icon(
                      onPressed: onAction,
                      icon: Icon(actionIcon),
                      label: Text(actionLabel!),
                    ),
            ],
          ],
        ),
      ),
    );
  }
}
