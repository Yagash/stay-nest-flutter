import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Size presets for [AppLoader].
enum AppLoaderSize {
  small(AppSpacing.lg, 2),
  medium(AppSpacing.xxl, 3),
  large(AppSpacing.xxxl, 4);

  const AppLoaderSize(this.diameter, this.strokeWidth);

  /// Spinner diameter in logical pixels.
  final double diameter;

  /// Spinner stroke width.
  final double strokeWidth;
}

/// An indeterminate circular loader with an optional message below it.
///
/// ```dart
/// const AppLoader(size: AppLoaderSize.large, message: 'Loading products…')
/// ```
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.size = AppLoaderSize.medium,
    this.message,
    this.color,
    this.trackColor,
    this.messageStyle,
    this.semanticLabel,
    this.value,
  });

  /// Size preset.
  final AppLoaderSize size;

  /// Optional text shown under the spinner.
  final String? message;

  /// Spinner color override (defaults to `colorScheme.primary`).
  final Color? color;

  /// Track color override.
  final Color? trackColor;

  /// Message text style override.
  final TextStyle? messageStyle;

  /// Screen-reader label (defaults to [message] or "Loading").
  final String? semanticLabel;

  /// Determinate progress 0..1; null for indeterminate.
  final double? value;

  @override
  Widget build(BuildContext context) {
    final spinner = SizedBox.square(
      dimension: size.diameter,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: size.strokeWidth,
        color: color ?? context.colors.primary,
        backgroundColor: trackColor,
        semanticsLabel: semanticLabel ?? message ?? 'Loading',
      ),
    );
    if (message == null) return spinner;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        spinner,
        const SizedBox(height: AppSpacing.md),
        ExcludeSemantics(
          child: Text(
            message!,
            textAlign: TextAlign.center,
            style:
                messageStyle ??
                (size == AppLoaderSize.small
                        ? context.textStyles.bodySmall
                        : context.textStyles.bodyMedium)
                    ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
