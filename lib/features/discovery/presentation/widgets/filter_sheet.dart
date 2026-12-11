import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared_widgets.dart';
import '../../data/discovery_repository.dart';
import '../../data/pg_models.dart';

/// Opens the filters sheet. Returns the new query, or null if dismissed.
Future<PgQuery?> showPgFilterSheet(BuildContext context, PgQuery query) {
  return showModalBottomSheet<PgQuery>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _FilterSheet(initial: query),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final PgQuery initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late PgQuery _draft = widget.initial;

  static const _sharingOptions = [1, 2, 3, 4];

  String _sharingLabel(int n) => switch (n) {
    1 => 'Single',
    4 => '4+ sharing',
    _ => '$n sharing',
  };

  @override
  Widget build(BuildContext context) {
    final rent = RangeValues(
      (_draft.minRent ?? PgQuery.rentFloor).toDouble(),
      (_draft.maxRent ?? PgQuery.rentCeiling).toDouble(),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: Text('Filters', style: context.textStyles.titleLarge),
                ),
                AppButton(
                  label: 'Reset',
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: _draft.activeFilterCount == 0
                      ? null
                      : () => setState(() => _draft = _draft.clearedFilters()),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                _Heading('PG type'),
                AppFilterChipGroup<PgCategory>(
                  options: PgCategory.values,
                  selected: _draft.categories,
                  labelBuilder: (c) => c.label,
                  onChanged: (s) =>
                      setState(() => _draft = _draft.copyWith(categories: s)),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppRangeSlider(
                  label: 'Monthly budget',
                  values: rent,
                  min: PgQuery.rentFloor.toDouble(),
                  max: PgQuery.rentCeiling.toDouble(),
                  divisions: (PgQuery.rentCeiling - PgQuery.rentFloor) ~/ 500,
                  valueFormatter: (v) => formatInr(v.round()),
                  onChanged: (v) => setState(() {
                    final lo = v.start.round();
                    final hi = v.end.round();
                    _draft = _draft.copyWith(
                      minRent: () => lo <= PgQuery.rentFloor ? null : lo,
                      maxRent: () => hi >= PgQuery.rentCeiling ? null : hi,
                    );
                  }),
                ),
                const SizedBox(height: AppSpacing.xl),
                _Heading('Room type'),
                AppFilterChipGroup<int>(
                  options: _sharingOptions,
                  selected: _draft.sharing,
                  labelBuilder: _sharingLabel,
                  onChanged: (s) =>
                      setState(() => _draft = _draft.copyWith(sharing: s)),
                ),
                const SizedBox(height: AppSpacing.xl),
                _Heading('Amenities'),
                AppFilterChipGroup<Amenity>(
                  options: Amenity.values,
                  selected: _draft.amenities,
                  labelBuilder: (a) => a.label,
                  onChanged: (s) =>
                      setState(() => _draft = _draft.copyWith(amenities: s)),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSwitch(
                  label: 'Only PGs with beds open now',
                  subtitle: 'Based on availability set by the PG owner',
                  value: _draft.availableOnly,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(availableOnly: v),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppButton(
                label: 'Show results',
                expand: true,
                size: AppButtonSize.large,
                onPressed: () => Navigator.of(context).pop(_draft),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: context.textStyles.titleSmall),
  );
}
