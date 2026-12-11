import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A compact chip for tags, entities or actions.
///
/// Optionally deletable ([onDeleted]), tappable ([onTap]) and tinted with a
/// semantic [intent].
///
/// ```dart
/// AppChip(
///   label: 'Shipped',
///   icon: Icons.local_shipping_outlined,
///   intent: AppIntent.success,
///   onDeleted: () => removeTag('Shipped'),
/// )
/// ```
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.avatar,
    this.icon,
    this.onDeleted,
    this.onTap,
    this.intent,
    this.enabled = true,
    this.backgroundColor,
    this.foregroundColor,
    this.radius,
    this.deleteTooltip,
  });

  final String label;

  /// Leading widget (e.g. an `AppAvatar`); wins over [icon].
  final Widget? avatar;
  final IconData? icon;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;
  final AppIntent? intent;
  final bool enabled;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? radius;

  /// Tooltip / semantic label of the delete icon. Defaults to "Remove <label>".
  final String? deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final ic = intent == null ? null : context.semantic.forIntent(intent!);
    final bg = backgroundColor ?? ic?.container;
    final fg = foregroundColor ?? ic?.onContainer;
    final style = context.textStyles.labelLarge?.copyWith(color: fg);
    final leading = avatar ?? (icon == null ? null : Icon(icon, color: fg));
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? AppRadius.md),
      side: ic != null || backgroundColor != null
          ? BorderSide.none
          : BorderSide(color: context.colors.outlineVariant),
    );

    return InputChip(
      label: Text(label),
      labelStyle: style,
      avatar: leading,
      onPressed: onTap,
      onDeleted: onDeleted,
      deleteIconColor: fg,
      deleteButtonTooltipMessage: deleteTooltip ?? 'Remove $label',
      isEnabled: enabled,
      backgroundColor: bg,
      iconTheme: fg == null ? null : IconThemeData(color: fg),
      shape: shape,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
