import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Image attachments inside a chat bubble.
///
/// One image is shown full width (4:3); two or more are laid out in a
/// two-column grid of square tiles. At most [maxVisible] tiles are shown and
/// the last one gets a "+N" overlay. Broken / offline images render a themed
/// placeholder instead of throwing.
///
/// [images] entries may be `String` (http(s) URL or asset path) or
/// [ImageProvider].
///
/// ```dart
/// AppBubbleImages(
///   images: ['https://example.com/a.jpg', 'https://example.com/b.jpg'],
///   onImageTap: (index) => openViewer(index),
/// )
/// ```
class AppBubbleImages extends StatelessWidget {
  const AppBubbleImages({
    super.key,
    required this.images,
    this.onImageTap,
    this.maxVisible = 4,
    this.borderRadius,
    this.spacing,
    this.placeholderColor,
  });

  final List<Object> images;
  final ValueChanged<int>? onImageTap;
  final int maxVisible;

  /// Corner radius of each tile. Defaults to [AppRadius.md].
  final BorderRadius? borderRadius;

  /// Gap between tiles. Defaults to [AppSpacing.xs].
  final double? spacing;

  /// Background for loading / broken images. Defaults to
  /// surfaceContainerHighest.
  final Color? placeholderColor;

  /// Converts a `String` or [ImageProvider] to an [ImageProvider].
  static ImageProvider resolve(Object image) {
    if (image is ImageProvider) return image;
    final s = image.toString();
    if (s.startsWith('http://') || s.startsWith('https://')) {
      return NetworkImage(s);
    }
    return AssetImage(s);
  }

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    final gap = spacing ?? AppSpacing.xs;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width * 0.6;
        if (images.length == 1) {
          return SizedBox(
            width: width,
            child: AspectRatio(aspectRatio: 4 / 3, child: _tile(context, 0)),
          );
        }
        final visible = images.length.clamp(0, maxVisible);
        final tileSize = (width - gap) / 2;
        return SizedBox(
          width: width,
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < visible; i++)
                SizedBox.square(
                  dimension: tileSize,
                  child: _tile(
                    context,
                    i,
                    extra: i == visible - 1 ? images.length - visible : 0,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, int index, {int extra = 0}) {
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.md);
    final bg = placeholderColor ?? context.colors.surfaceContainerHighest;
    final placeholder = ColoredBox(
      color: bg,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
    return Semantics(
      image: true,
      button: onImageTap != null,
      label:
          'Image ${index + 1} of ${images.length}'
          '${extra > 0 ? ', $extra more' : ''}',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: bg),
            Image(
              image: resolve(images[index]),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
            if (extra > 0)
              ColoredBox(
                color: context.colors.scrim.withValues(alpha: 0.5),
                child: Center(
                  child: Text(
                    '+$extra',
                    style: context.textStyles.titleLarge?.copyWith(
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
            if (onImageTap != null)
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: () => onImageTap!(index)),
              ),
          ],
        ),
      ),
    );
  }
}
