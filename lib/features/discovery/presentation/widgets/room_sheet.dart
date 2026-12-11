import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared_widgets.dart';
import '../../data/pg_models.dart';
import 'availability_widgets.dart';

/// Bottom sheet with one room's beds, statuses and pricing.
Future<void> showRoomSheet(
  BuildContext context, {
  required Room room,
  required String pgName,
}) {
  return showAppBottomSheet<void>(
    context,
    title: 'Room ${room.number}',
    isScrollControlled: true,
    child: _RoomSheetBody(room: room),
  );
}

class _RoomSheetBody extends StatelessWidget {
  const _RoomSheetBody({required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) {
    final perRoom = room.pricingMode == PricingMode.perRoom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppChip(label: room.sharingLabel, icon: Icons.bed_outlined),
            if (room.hasAc) const AppChip(label: 'AC', icon: Icons.ac_unit),
            if (room.hasAttachedBath)
              const AppChip(
                label: 'Attached bath',
                icon: Icons.bathtub_outlined,
              ),
            AppChip(
              label: perRoom ? 'Priced per room' : 'Priced per bed',
              icon: Icons.sell_outlined,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (perRoom) ...[
          _PriceRow(label: 'Monthly rent (whole room)', amount: room.roomRent!),
          if (room.roomDeposit != null)
            _PriceRow(label: 'Security deposit', amount: room.roomDeposit!),
          const SizedBox(height: AppSpacing.sm),
          AppAlert(
            intent: room.isAvailable ? AppIntent.info : AppIntent.warning,
            message: room.isAvailable
                ? 'This room is let as a whole — individual beds are not '
                      'offered separately.'
                : 'This room is let as a whole and isn\'t fully free right now.',
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text('Beds', style: context.textStyles.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        for (final bed in room.beds) _BedRow(bed: bed, showPrice: !perRoom),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Bed status is updated by the PG owner. Booking will be available '
          'in a future update.',
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.amount});
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            formatInr(amount),
            style: context.textStyles.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BedRow extends StatelessWidget {
  const _BedRow({required this.bed, required this.showPrice});
  final Bed bed;
  final bool showPrice;

  @override
  Widget build(BuildContext context) {
    final style = bedStatusStyle(context, bed.status);
    final price = showPrice && bed.rent != null
        ? '${formatInr(bed.rent!)}/month'
              '${bed.deposit != null ? ' · deposit ${formatInr(bed.deposit!)}' : ''}'
        : null;
    return AppListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: style.background,
        foregroundColor: style.foreground,
        child: Icon(style.icon, size: 20),
      ),
      title: bed.label,
      subtitle: price == null
          ? bed.status.label
          : '${bed.status.label} · $price',
    );
  }
}
