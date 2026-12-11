import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_filter_chip.dart';

/// A wrapping group of [AppFilterChip]s supporting single or multi select.
///
/// In single-select mode ([multiSelect] = false) selecting a chip replaces
/// the current selection; tapping the selected chip clears it unless
/// [allowEmpty] is false.
///
/// ```dart
/// AppFilterChipGroup<String>(
///   options: const ['S', 'M', 'L'],
///   selected: sizes,
///   multiSelect: true,
///   onChanged: (s) => setState(() => sizes = s),
/// )
/// ```
class AppFilterChipGroup<T> extends StatelessWidget {
  const AppFilterChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.multiSelect = true,
    this.allowEmpty = true,
    this.labelBuilder,
    this.spacing,
    this.semanticLabel,
  });

  final List<T> options;
  final Set<T> selected;

  /// Receives the new selection. `null` disables all chips.
  final ValueChanged<Set<T>>? onChanged;
  final bool multiSelect;
  final bool allowEmpty;

  /// Converts an option into its label. Defaults to `toString()`.
  final String Function(T option)? labelBuilder;
  final double? spacing;

  /// Describes the group for screen readers, e.g. "Size filter".
  final String? semanticLabel;

  void _toggle(T option, bool value) {
    final next = <T>{...selected};
    if (multiSelect) {
      value ? next.add(option) : next.remove(option);
    } else {
      if (value) {
        next
          ..clear()
          ..add(option);
      } else if (allowEmpty) {
        next.remove(option);
      } else {
        return;
      }
    }
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? AppSpacing.sm;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final option in options)
            AppFilterChip(
              label: labelBuilder?.call(option) ?? option.toString(),
              selected: selected.contains(option),
              onSelected: onChanged == null ? null : (v) => _toggle(option, v),
            ),
        ],
      ),
    );
  }
}
