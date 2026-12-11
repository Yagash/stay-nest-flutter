import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed box with an icon (and optional [label]) used while an image is
/// loading, when it fails, or wherever there is no image yet.
///
/// Without [width]/[height] it fills the incoming constraints (falling back
/// to a square of [AppSpacing.xxxl] * 2 when unbounded).
///
/// ```dart
/// const AppImagePlaceholder(
///   icon: Icons.image_outlined,
///   label: 'No image',
///   width: 160,
///   height: 120,
/// )
/// ```
class AppImagePlaceholder extends StatelessWidget {
  const AppImagePlaceholder({
    super.key,
    this.icon = Icons.image_outlined,
    this.size,
    this.label,
    this.width,
    this.height,
    this.radius,
    this.color,
    this.foregroundColor,
    this.isLoading = false,
    this.semanticLabel,
  });

  final IconData icon;

  /// Icon size. Defaults to [AppSpacing.xxl].
  final double? size;
  final String? label;
  final double? width;
  final double? height;
  final double? radius;
  final Color? color;
  final Color? foregroundColor;

  /// Shows a small progress indicator under the icon.
  final bool isLoading;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final bg = color ?? context.colors.surfaceContainerHighest;
    final fg = foregroundColor ?? context.colors.onSurfaceVariant;
    const fallback = AppSpacing.xxxl * 2;

    return Semantics(
      image: true,
      label: semanticLabel ?? label ?? (isLoading ? 'Loading image' : 'Image'),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w =
                width ??
                (constraints.hasBoundedWidth ? constraints.maxWidth : fallback);
            final h =
                height ??
                (constraints.hasBoundedHeight
                    ? constraints.maxHeight
                    : fallback);
            return ClipRRect(
              borderRadius: BorderRadius.circular(radius ?? AppRadius.none),
              child: Container(
                width: w,
                height: h,
                color: bg,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: size ?? AppSpacing.xxl, color: fg),
                      if (label != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          label!,
                          style: context.textStyles.labelMedium?.copyWith(
                            color: fg,
                          ),
                        ),
                      ],
                      if (isLoading) ...[
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: AppSpacing.xxxl,
                          child: LinearProgressIndicator(
                            color: fg,
                            backgroundColor: fg.withValues(alpha: 0.2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
