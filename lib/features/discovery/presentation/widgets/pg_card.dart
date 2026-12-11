import 'package:flutter/material.dart';

import '../../../../shared_widgets.dart';
import '../../data/pg_models.dart';
import 'availability_widgets.dart';
import 'pg_photo_view.dart';
import 'save_pg_button.dart';

/// Listing card used on Home, Search and Saved.
class PgCard extends StatelessWidget {
  const PgCard({
    super.key,
    required this.pg,
    required this.onTap,
    this.photoHeight = 150,
    this.width,
  });

  final PgListing pg;
  final VoidCallback onTap;
  final double photoHeight;

  /// Fixed width for horizontal lists; null fills the parent.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final price = pg.startingPrice;
    final colors = context.colors;

    return AppCard(
      width: width,
      variant: AppCardVariant.outlined,
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: '${pg.name}, ${pg.address.short}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              PgPhotoView(
                photo: pg.photos.first,
                height: photoHeight,
                showCaption: false,
              ),
              Positioned(
                left: AppSpacing.sm,
                top: AppSpacing.sm,
                child: AppBadge(
                  label: pg.category.label,
                  icon: pg.category.icon,
                  backgroundColor: colors.surface.withValues(alpha: 0.92),
                  foregroundColor: colors.onSurface,
                ),
              ),
              Positioned(
                left: AppSpacing.sm,
                bottom: AppSpacing.sm,
                child: OpenBedsBadge(openBeds: pg.openBeds),
              ),
              Positioned(
                right: AppSpacing.xs,
                top: AppSpacing.xs,
                child: SavePgButton(
                  pgId: pg.id,
                  pgName: pg.name,
                  onImage: true,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  pg.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        pg.address.short,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _AmenityStrip(amenities: pg.amenities),
                const SizedBox(height: AppSpacing.sm),
                PriceLabel(
                  amount: price.amount,
                  mode: price.mode,
                  prefix: 'From',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// First few amenity icons + "+N".
class _AmenityStrip extends StatelessWidget {
  const _AmenityStrip({required this.amenities});

  final List<Amenity> amenities;
  static const _max = 4;

  @override
  Widget build(BuildContext context) {
    final shown = amenities.take(_max).toList();
    final extra = amenities.length - shown.length;
    final color = context.colors.onSurfaceVariant;
    return Semantics(
      label: 'Amenities: ${amenities.map((a) => a.label).join(', ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final a in shown)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(a.icon, size: 16, color: color),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  a.label,
                  style: context.textStyles.labelSmall?.copyWith(color: color),
                ),
              ],
            ),
          if (extra > 0)
            Text(
              '+$extra more',
              style: context.textStyles.labelSmall?.copyWith(color: color),
            ),
        ],
      ),
    );
  }
}
