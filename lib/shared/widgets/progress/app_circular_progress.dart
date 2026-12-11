import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'progress_utils.dart';

/// Preset sizes for [AppCircularProgress].
enum AppProgressSize {
  small(AppSpacing.xl, AppSpacing.xs - 1),
  medium(AppSpacing.xxxl, AppSpacing.xs),
  large(AppSpacing.xxxl * 2, AppSpacing.sm);

  const AppProgressSize(this.dimension, this.strokeWidth);

  final double dimension;
  final double strokeWidth;
}

/// Themed circular progress indicator.
///
/// `value` between 0 and 1 = determinate, `null` = indeterminate spinner.
/// With [showPercentage] the percentage is drawn in the center.
///
/// ```dart
/// AppCircularProgress(value: 0.7, size: AppProgressSize.large,
///     showPercentage: true, label: 'Storage')
/// const AppCircularProgress() // spinner
/// ```
class AppCircularProgress extends StatelessWidget {
  const AppCircularProgress({
    super.key,
    this.value,
    this.size = AppProgressSize.medium,
    this.dimension,
    this.strokeWidth,
    this.showPercentage = false,
    this.label,
    this.color,
    this.trackColor,
    this.intent,
    this.semanticLabel,
  });

  /// 0..1, or null for indeterminate.
  final double? value;
  final AppProgressSize size;

  /// Exact diameter, overrides [size].
  final double? dimension;

  /// Overrides the size's default stroke width.
  final double? strokeWidth;
  final bool showPercentage;

  /// Text shown below the indicator.
  final String? label;
  final Color? color;
  final Color? trackColor;
  final AppIntent? intent;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v = value?.clamp(0.0, 1.0);
    final d = dimension ?? size.dimension;
    final stroke = strokeWidth ?? size.strokeWidth;
    final fg = resolveProgressColor(context, color: color, intent: intent);
    final track = resolveProgressTrackColor(
      context,
      trackColor: trackColor,
      intent: intent,
    );

    final indicator = SizedBox.square(
      dimension: d,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: v ?? 0),
            duration: AppDurations.medium,
            curve: Curves.easeOut,
            builder: (context, animated, _) => CircularProgressIndicator(
              value: v == null ? null : animated,
              strokeWidth: stroke,
              color: fg,
              backgroundColor: track,
              strokeCap: StrokeCap.round,
            ),
          ),
          if (showPercentage && v != null)
            Padding(
              padding: EdgeInsets.all(stroke + AppSpacing.xxs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatProgressPercent(v),
                  style:
                      (d >= AppProgressSize.large.dimension
                              ? context.textStyles.titleMedium
                              : context.textStyles.labelSmall)
                          ?.copyWith(color: context.colors.onSurface),
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      label: semanticLabel ?? label ?? 'Progress',
      value: v == null ? 'In progress' : formatProgressPercent(v),
      excludeSemantics: true,
      child: label == null
          ? indicator
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                indicator,
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}
