import 'package:flutter/material.dart';

import '../../../../shared_widgets.dart';
import '../../data/pg_models.dart';

/// Shows a listing photo. Real photos come from the media service as URLs;
/// sample data has none, so a themed tile with the photo kind is drawn.
class PgPhotoView extends StatelessWidget {
  const PgPhotoView({
    super.key,
    required this.photo,
    this.height,
    this.radius,
    this.showCaption = true,
  });

  final PgPhoto photo;
  final double? height;
  final double? radius;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    final url = photo.url;
    if (url != null) {
      return AppNetworkImage(
        url: url,
        height: height,
        width: double.infinity,
        radius: radius,
        semanticLabel: photo.caption,
      );
    }

    final colors = context.colors;
    // Alternate brand navy / orange tints so a gallery doesn't look flat.
    final warm = photo.kind.index.isOdd;
    final top = warm ? colors.secondaryContainer : colors.primaryContainer;
    final bottom = warm
        ? colors.secondary.withValues(alpha: 0.55)
        : colors.primary.withValues(alpha: 0.55);
    final fg = warm ? colors.onSecondaryContainer : colors.onPrimaryContainer;

    return Semantics(
      label: photo.caption,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? 0),
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [top, bottom],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -12,
                bottom: -18,
                child: Icon(
                  photo.kind.icon,
                  size: 120,
                  color: fg.withValues(alpha: 0.12),
                ),
              ),
              Center(
                child: Icon(
                  photo.kind.icon,
                  size: 40,
                  color: fg.withValues(alpha: 0.7),
                ),
              ),
              if (showCaption)
                Positioned(
                  left: AppSpacing.md,
                  bottom: AppSpacing.md,
                  right: AppSpacing.md,
                  child: Text(
                    photo.kind.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelMedium?.copyWith(color: fg),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
