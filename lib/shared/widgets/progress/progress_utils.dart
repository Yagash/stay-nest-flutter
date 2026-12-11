import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Formats a 0..1 progress value as "42%".
String formatProgressPercent(double value) =>
    '${(value.clamp(0.0, 1.0) * 100).round()}%';

/// Resolves the indicator color: explicit [color] > [intent] > primary.
Color resolveProgressColor(
  BuildContext context, {
  Color? color,
  AppIntent? intent,
}) {
  if (color != null) return color;
  if (intent != null) return context.semantic.forIntent(intent).main;
  return context.colors.primary;
}

/// Resolves the track color: explicit [trackColor] > intent container >
/// surfaceContainerHighest.
Color resolveProgressTrackColor(
  BuildContext context, {
  Color? trackColor,
  AppIntent? intent,
}) {
  if (trackColor != null) return trackColor;
  if (intent != null) return context.semantic.forIntent(intent).container;
  return context.colors.surfaceContainerHighest;
}
