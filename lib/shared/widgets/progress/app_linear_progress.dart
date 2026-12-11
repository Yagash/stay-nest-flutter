import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'progress_utils.dart';

/// Themed linear progress bar.
///
/// `value` between 0 and 1 renders a determinate bar; `null` renders an
/// indeterminate (animated) bar. Optional [label] and percentage text sit
/// above the bar.
///
/// ```dart
/// AppLinearProgress(value: 0.4, label: 'Uploading', showPercentage: true)
/// AppLinearProgress(intent: AppIntent.success, value: 1)
/// const AppLinearProgress() // indeterminate
/// ```
class AppLinearProgress extends StatelessWidget {
  const AppLinearProgress({
    super.key,
    this.value,
    this.label,
    this.showPercentage = false,
    this.thickness,
    this.color,
    this.trackColor,
    this.radius,
    this.intent,
    this.semanticLabel,
  });

  /// 0..1, or null for indeterminate.
  final double? value;
  final String? label;

  /// Shows "42%" to the right of the label (determinate only).
  final bool showPercentage;

  /// Bar height. Defaults to [AppSpacing.sm].
  final double? thickness;
  final Color? color;
  final Color? trackColor;

  /// Corner radius. Defaults to [AppRadius.pill].
  final double? radius;

  /// Colors the bar with a semantic intent (success/warning/...).
  final AppIntent? intent;

  /// Screen-reader label; defaults to [label] or "Progress".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v = value?.clamp(0.0, 1.0);
    final showPct = showPercentage && v != null;
    final textStyle = context.textStyles.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final h = thickness ?? AppSpacing.sm;

    return Semantics(
      label: semanticLabel ?? label ?? 'Progress',
      value: v == null ? 'In progress' : formatProgressPercent(v),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || showPct) ...[
            Row(
              children: [
                Expanded(
                  child: label == null
                      ? const SizedBox.shrink()
                      : Text(label!, style: textStyle),
                ),
                if (showPct) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    formatProgressPercent(v),
                    style: textStyle?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          TweenAnimationBuilder<double>(
            tween: Tween(end: v ?? 0),
            duration: AppDurations.medium,
            curve: Curves.easeOut,
            builder: (context, animated, _) => LinearProgressIndicator(
              value: v == null ? null : animated,
              minHeight: h,
              color: resolveProgressColor(
                context,
                color: color,
                intent: intent,
              ),
              backgroundColor: resolveProgressTrackColor(
                context,
                trackColor: trackColor,
                intent: intent,
              ),
              borderRadius: BorderRadius.circular(radius ?? AppRadius.pill),
            ),
          ),
        ],
      ),
    );
  }
}
