import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// One entry in an [AppChartLegend].
@immutable
class AppChartLegendEntry {
  const AppChartLegendEntry({
    required this.label,
    required this.color,
    this.visible = true,
  });

  final String label;
  final Color color;

  /// When false the entry is drawn dimmed / struck through.
  final bool visible;
}

/// A wrapping chart legend. When [onEntryTap] is set, each entry becomes a
/// toggle button (>= 48dp touch target) — used by the charts to show/hide
/// series.
///
/// ```dart
/// AppChartLegend(
///   entries: [AppChartLegendEntry(label: 'Revenue', color: c.primary)],
///   onEntryTap: (i) => toggle(i),
/// )
/// ```
class AppChartLegend extends StatelessWidget {
  const AppChartLegend({
    super.key,
    required this.entries,
    this.onEntryTap,
    this.textStyle,
    this.swatchSize,
  });

  final List<AppChartLegendEntry> entries;
  final ValueChanged<int>? onEntryTap;
  final TextStyle? textStyle;

  /// Size of the color swatch. Defaults to [AppSpacing.md].
  final double? swatchSize;

  @override
  Widget build(BuildContext context) {
    final style =
        textStyle ??
        context.textStyles.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        );
    final swatch = swatchSize ?? AppSpacing.md;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < entries.length; i++)
          _LegendChip(
            entry: entries[i],
            style: style,
            swatch: swatch,
            onTap: onEntryTap == null ? null : () => onEntryTap!(i),
          ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.entry,
    required this.style,
    required this.swatch,
    required this.onTap,
  });

  final AppChartLegendEntry entry;
  final TextStyle? style;
  final double swatch;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final interactive = onTap != null;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: swatch,
            height: swatch,
            decoration: BoxDecoration(
              color: entry.visible ? entry.color : Colors.transparent,
              border: Border.all(color: entry.color, width: AppSpacing.xxs),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              entry.label,
              style: style?.copyWith(
                decoration: entry.visible ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ),
    );
    if (!interactive) {
      return Semantics(
        label: entry.label,
        excludeSemantics: true,
        child: content,
      );
    }
    return Semantics(
      button: true,
      toggled: entry.visible,
      label: '${entry.label}, ${entry.visible ? 'shown' : 'hidden'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
            minWidth: AppSpacing.minTouchTarget,
          ),
          child: Align(widthFactor: 1, heightFactor: 1, child: content),
        ),
      ),
    );
  }
}
