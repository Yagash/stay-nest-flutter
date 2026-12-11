import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed selectable filter chip.
///
/// ```dart
/// AppFilterChip(
///   label: 'In stock',
///   selected: inStock,
///   onSelected: (v) => setState(() => inStock = v),
/// )
/// ```
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.showCheckmark = true,
    this.selectedColor,
    this.backgroundColor,
    this.radius,
  });

  final String label;
  final bool selected;

  /// Called with the new selected state. `null` disables the chip.
  final ValueChanged<bool>? onSelected;
  final IconData? icon;
  final bool showCheckmark;
  final Color? selectedColor;
  final Color? backgroundColor;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      avatar: icon == null ? null : Icon(icon),
      showCheckmark: showCheckmark,
      selectedColor: selectedColor ?? c.secondaryContainer,
      backgroundColor: backgroundColor,
      checkmarkColor: c.onSecondaryContainer,
      labelStyle: context.textStyles.labelLarge?.copyWith(
        color: selected ? c.onSecondaryContainer : c.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? AppRadius.md),
        side: selected ? BorderSide.none : BorderSide(color: c.outline),
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
