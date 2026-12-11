import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// The default categorical chart palette, derived from the current theme so
/// charts recolor automatically when light / dark mode changes.
///
/// ```dart
/// final colors = chartPalette(context);
/// ```
List<Color> chartPalette(BuildContext context) {
  final c = context.colors;
  final s = context.semantic;
  return [
    c.primary, // logo navy
    c.secondary, // logo orange
    c.tertiary, // logo leaf
    s.info,
    s.warning,
    s.success,
    c.error,
    c.inversePrimary,
  ];
}

/// Resolves the color for item [index]: explicit [itemColor] wins, then the
/// per-chart [overrides] list, then the theme [chartPalette].
Color resolveChartColor(
  BuildContext context,
  int index, {
  Color? itemColor,
  List<Color>? overrides,
}) {
  if (itemColor != null) return itemColor;
  final list = (overrides != null && overrides.isNotEmpty)
      ? overrides
      : chartPalette(context);
  return list[index % list.length];
}

/// Shared theme-derived styles for chart axes, grid and tooltips.
class AppChartStyle {
  const AppChartStyle._({
    required this.axisLabel,
    required this.axisTitle,
    required this.tooltipText,
    required this.tooltipBackground,
    required this.gridColor,
  });

  factory AppChartStyle.of(BuildContext context) {
    final c = context.colors;
    final t = context.textStyles;
    return AppChartStyle._(
      axisLabel: (t.labelSmall ?? const TextStyle()).copyWith(
        color: c.onSurfaceVariant,
      ),
      axisTitle: (t.labelMedium ?? const TextStyle()).copyWith(
        color: c.onSurfaceVariant,
      ),
      tooltipText: (t.labelMedium ?? const TextStyle()).copyWith(
        color: c.onInverseSurface,
      ),
      tooltipBackground: c.inverseSurface,
      gridColor: c.outlineVariant,
    );
  }

  final TextStyle axisLabel;
  final TextStyle axisTitle;
  final TextStyle tooltipText;
  final Color tooltipBackground;
  final Color gridColor;

  /// Grid line stroke width (hairline).
  static const double gridStroke = 1;
}

/// Picks whichever of surface / onSurface contrasts best with [background].
Color chartContrastText(BuildContext context, Color background) {
  final c = context.colors;
  final bgLum = background.computeLuminance();
  final a = c.surface, b = c.onSurface;
  double contrast(Color fg) {
    final l1 = fg.computeLuminance(), l2 = bgLum;
    final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
    return (hi + 0.05) / (lo + 0.05);
  }

  return contrast(a) >= contrast(b) ? a : b;
}
