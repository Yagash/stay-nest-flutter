import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared_widgets.dart';
import '../../data/pg_models.dart';

/// `₹9,500 /bed · month` with optional "From" prefix.
class PriceLabel extends StatelessWidget {
  const PriceLabel({
    super.key,
    required this.amount,
    required this.mode,
    this.prefix,
    this.large = false,
  });

  final int amount;
  final PricingMode mode;
  final String? prefix;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    final unit = mode == PricingMode.perBed ? '/bed' : '/room';
    final muted = styles.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Text.rich(
      TextSpan(
        children: [
          if (prefix != null) TextSpan(text: '$prefix ', style: muted),
          TextSpan(
            text: formatInr(amount),
            style: (large ? styles.titleLarge : styles.titleMedium)?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colors.primary,
            ),
          ),
          TextSpan(text: ' $unit · month', style: muted),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// "4 beds open" (success) or "Full" badge for a listing.
class OpenBedsBadge extends StatelessWidget {
  const OpenBedsBadge({super.key, required this.openBeds});

  final int openBeds;

  @override
  Widget build(BuildContext context) {
    if (openBeds == 0) {
      return AppBadge(
        label: 'Full',
        icon: Icons.block,
        backgroundColor: context.colors.surfaceContainerHighest,
        foregroundColor: context.colors.onSurfaceVariant,
      );
    }
    return AppBadge(
      label: openBeds == 1 ? '1 bed open' : '$openBeds beds open',
      icon: Icons.bed_outlined,
      backgroundColor: context.semantic.successContainer,
      foregroundColor: context.semantic.onSuccessContainer,
    );
  }
}

/// Colours for a bed status, from the theme.
({Color background, Color foreground, IconData icon}) bedStatusStyle(
  BuildContext context,
  BedStatus status,
) {
  final semantic = context.semantic;
  final colors = context.colors;
  return switch (status) {
    BedStatus.available => (
      background: semantic.successContainer,
      foreground: semantic.onSuccessContainer,
      icon: Icons.check_circle_outline,
    ),
    BedStatus.occupied => (
      background: colors.surfaceContainerHighest,
      foreground: colors.onSurfaceVariant,
      icon: Icons.person_outline,
    ),
    BedStatus.maintenance => (
      background: semantic.warningContainer,
      foreground: semantic.onWarningContainer,
      icon: Icons.build_outlined,
    ),
  };
}

/// Small pill showing one bed and its status.
class BedPill extends StatelessWidget {
  const BedPill({super.key, required this.bed});

  final Bed bed;

  @override
  Widget build(BuildContext context) {
    final style = bedStatusStyle(context, bed.status);
    return Semantics(
      label: '${bed.label}: ${bed.status.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: 14, color: style.foreground),
            const SizedBox(width: AppSpacing.xs),
            Text(
              bed.label,
              style: context.textStyles.labelSmall?.copyWith(
                color: style.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stacked bar + legend: available / occupied / maintenance beds.
class AvailabilityBar extends StatelessWidget {
  const AvailabilityBar({super.key, required this.availability});

  final Availability availability;

  @override
  Widget build(BuildContext context) {
    final a = availability;
    final parts = [
      (BedStatus.available, a.available),
      (BedStatus.occupied, a.occupied),
      (BedStatus.maintenance, a.maintenance),
    ];
    final solid = {
      BedStatus.available: context.semantic.success,
      BedStatus.occupied: context.colors.outline,
      BedStatus.maintenance: context.semantic.warning,
    };

    return Semantics(
      label:
          '${a.available} available, ${a.occupied} occupied, '
          '${a.maintenance} under maintenance, of ${a.total} beds',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (final (status, count) in parts)
                    if (count > 0)
                      Expanded(
                        flex: count,
                        child: ColoredBox(color: solid[status]!),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (status, count) in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: solid[status],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '$count ${status.label.toLowerCase()}',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
