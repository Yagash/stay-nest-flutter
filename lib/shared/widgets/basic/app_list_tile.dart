import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed list row built on Material [ListTile].
///
/// ```dart
/// AppListTile(
///   leading: const Icon(Icons.person_outline),
///   title: 'Profile',
///   subtitle: 'Name, email, avatar',
///   trailing: const Icon(Icons.chevron_right),
///   onTap: openProfile,
/// )
/// ```
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.enabled = true,
    this.dense = false,
    this.tileColor,
    this.selectedColor,
    this.selectedTileColor,
    this.radius,
    this.contentPadding,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool enabled;
  final bool dense;
  final Color? tileColor;

  /// Foreground (icon/text) color when [selected].
  final Color? selectedColor;
  final Color? selectedTileColor;
  final double? radius;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      leading: leading,
      trailing: trailing,
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      enabled: enabled,
      dense: dense,
      tileColor: tileColor,
      selectedColor: selectedColor ?? c.onSecondaryContainer,
      selectedTileColor: selectedTileColor ?? c.secondaryContainer,
      iconColor: c.onSurfaceVariant,
      titleTextStyle: (dense
          ? context.textStyles.bodyMedium
          : context.textStyles.bodyLarge),
      subtitleTextStyle: context.textStyles.bodySmall?.copyWith(
        color: c.onSurfaceVariant,
      ),
      contentPadding:
          contentPadding ??
          const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minTileHeight: AppSpacing.minTouchTarget,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? AppRadius.md),
      ),
    );
  }
}
