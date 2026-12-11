import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_image_placeholder.dart';

/// A network image that shows an [AppImagePlaceholder] while loading and
/// when the request fails (e.g. offline).
///
/// ```dart
/// AppNetworkImage(
///   url: product.imageUrl,
///   width: 160,
///   height: 120,
///   radius: AppRadius.md,
///   semanticLabel: product.name,
/// )
/// ```
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.semanticLabel,
    this.placeholderIcon = Icons.image_outlined,
    this.errorIcon = Icons.broken_image_outlined,
    this.errorLabel,
    this.placeholderColor,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? radius;
  final String? semanticLabel;
  final IconData placeholderIcon;
  final IconData errorIcon;

  /// Optional text shown under the error icon.
  final String? errorLabel;
  final Color? placeholderColor;

  @override
  Widget build(BuildContext context) {
    final image = Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return AppImagePlaceholder(
          icon: placeholderIcon,
          width: width,
          height: height,
          color: placeholderColor,
          isLoading: true,
          semanticLabel: semanticLabel,
        );
      },
      errorBuilder: (context, error, stackTrace) => AppImagePlaceholder(
        icon: errorIcon,
        label: errorLabel,
        width: width,
        height: height,
        color: placeholderColor,
        semanticLabel: semanticLabel ?? 'Image unavailable',
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? AppRadius.none),
      child: image,
    );
  }
}
