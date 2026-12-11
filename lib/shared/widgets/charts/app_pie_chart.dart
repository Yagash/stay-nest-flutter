import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_chart_card.dart';
import 'app_chart_legend.dart';
import 'chart_models.dart';
import 'chart_palette.dart';

/// Themed pie / donut chart. Tap (or hover) a slice to highlight it; tap the
/// legend to hide/show a slice. In donut mode the center shows
/// [centerLabel], or the highlighted slice's label and share.
///
/// ```dart
/// AppPieChart(
///   title: 'Traffic sources',
///   donut: true,
///   centerLabel: 'Visits',
///   slices: [
///     AppChartSlice(label: 'Direct', value: 40),
///     AppChartSlice(label: 'Search', value: 35),
///   ],
/// )
/// ```
class AppPieChart extends StatefulWidget {
  const AppPieChart({
    super.key,
    required this.slices,
    this.title,
    this.subtitle,
    this.donut = false,
    this.centerSpaceRadius,
    this.showPercentages = true,
    this.centerLabel,
    this.centerSubLabel,
    this.showLegend = true,
    this.toggleableLegend = true,
    this.onSliceTapped,
    this.valueFormatter,
    this.colors,
    this.sliceSpacing,
    this.height = 240,
    this.aspectRatio,
    this.emptyMessage = 'No data to display',
    this.padding,
    this.backgroundColor,
    this.decorated = true,
    this.semanticLabel,
  });

  final List<AppChartSlice> slices;
  final String? title;
  final String? subtitle;

  /// Draws a ring instead of a full pie.
  final bool donut;

  /// Inner radius override for the donut hole (implies a donut when > 0).
  final double? centerSpaceRadius;
  final bool showPercentages;

  /// Big text in the donut hole.
  final String? centerLabel;

  /// Small text under [centerLabel].
  final String? centerSubLabel;
  final bool showLegend;
  final bool toggleableLegend;

  /// Called with the original slice index when a slice is tapped.
  final ValueChanged<int>? onSliceTapped;
  final String Function(double value)? valueFormatter;
  final List<Color>? colors;

  /// Gap between slices. Defaults to [AppSpacing.xxs].
  final double? sliceSpacing;
  final double height;
  final double? aspectRatio;
  final String emptyMessage;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final bool decorated;
  final String? semanticLabel;

  @override
  State<AppPieChart> createState() => _AppPieChartState();
}

class _AppPieChartState extends State<AppPieChart> {
  final Set<int> _hidden = {};
  int? _selected;
  int? _hovered;

  int? get _highlighted => _hovered ?? _selected;

  void _toggle(int i) => setState(() {
    if (!_hidden.remove(i)) _hidden.add(i);
    if (_selected == i) _selected = null;
  });

  String _describe(String Function(double) fmt) {
    if (widget.slices.isEmpty) return 'Pie chart: no data';
    final total = widget.slices.fold<double>(0, (a, s) => a + s.value);
    final parts = [
      for (final s in widget.slices)
        '${s.label} ${fmt(s.value)}'
            '${total > 0 ? ' (${(s.value / total * 100).round()}%)' : ''}',
    ];
    return '${widget.donut ? 'Donut' : 'Pie'} chart: ${parts.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final fmt = widget.valueFormatter ?? defaultChartNumberFormatter;
    final colors = [
      for (var i = 0; i < widget.slices.length; i++)
        resolveChartColor(
          context,
          i,
          itemColor: widget.slices[i].color,
          overrides: widget.colors,
        ),
    ];
    final visible = [
      for (var i = 0; i < widget.slices.length; i++)
        if (!_hidden.contains(i) && widget.slices[i].value > 0) i,
    ];
    final noData =
        widget.slices.isEmpty || widget.slices.every((s) => s.value <= 0);

    return AppChartCard(
      title: widget.title,
      subtitle: widget.subtitle,
      height: widget.height,
      aspectRatio: widget.aspectRatio,
      padding: widget.padding,
      backgroundColor: widget.backgroundColor,
      decorated: widget.decorated,
      emptyIcon: Icons.pie_chart_outline,
      isEmpty: noData || visible.isEmpty,
      emptyMessage: noData ? widget.emptyMessage : 'All slices are hidden',
      legend: widget.showLegend && !noData
          ? [
              for (var i = 0; i < widget.slices.length; i++)
                AppChartLegendEntry(
                  label: widget.slices[i].label,
                  color: colors[i],
                  visible: !_hidden.contains(i),
                ),
            ]
          : null,
      onLegendTap: widget.toggleableLegend ? _toggle : null,
      child: Semantics(
        container: true,
        image: true,
        label: widget.semanticLabel ?? _describe(fmt),
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _buildPie(context, constraints, visible, colors, fmt),
        ),
      ),
    );
  }

  Widget _buildPie(
    BuildContext context,
    BoxConstraints constraints,
    List<int> visible,
    List<Color> colors,
    String Function(double) fmt,
  ) {
    final highlightGrow = AppSpacing.sm;
    final outer = math.max(
      AppSpacing.xl,
      math.min(constraints.maxWidth, constraints.maxHeight) / 2 - highlightGrow,
    );
    final isDonut = widget.donut || (widget.centerSpaceRadius ?? 0) > 0;
    final hole = isDonut
        ? math.min(
            widget.centerSpaceRadius ?? outer * 0.58,
            outer - AppSpacing.sm,
          )
        : 0.0;
    final ring = outer - hole;
    final total = visible.fold<double>(0, (a, i) => a + widget.slices[i].value);
    final textStyle = context.textStyles.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );

    final sections = [
      for (final i in visible)
        () {
          final pct = total == 0 ? 0 : widget.slices[i].value / total * 100;
          final isHi = _highlighted == i;
          return PieChartSectionData(
            value: widget.slices[i].value,
            color: _highlighted == null || isHi
                ? colors[i]
                : colors[i].withValues(alpha: 0.55),
            radius: ring + (isHi ? highlightGrow : 0),
            showTitle: widget.showPercentages && pct >= 5,
            title: '${pct.round()}%',
            titleStyle: textStyle?.copyWith(
              color: chartContrastText(context, colors[i]),
            ),
            titlePositionPercentageOffset: isDonut ? 0.5 : 0.6,
          );
        }(),
    ];

    final hi = _highlighted;
    String? center = widget.centerLabel;
    String? sub = widget.centerSubLabel;
    if (hi != null && visible.contains(hi)) {
      center = widget.slices[hi].label;
      sub =
          '${fmt(widget.slices[hi].value)} · '
          '${(widget.slices[hi].value / (total == 0 ? 1 : total) * 100).round()}%';
    }

    final chart = PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: hole,
        sectionsSpace: widget.sliceSpacing ?? AppSpacing.xxs,
        borderData: FlBorderData(show: false),
        pieTouchData: PieTouchData(
          touchCallback: (event, response) {
            final idx = response?.touchedSection?.touchedSectionIndex ?? -1;
            final original = idx >= 0 && idx < visible.length
                ? visible[idx]
                : null;
            if (event is FlPointerHoverEvent) {
              if (_hovered != original) setState(() => _hovered = original);
            } else if (event is FlPointerExitEvent) {
              if (_hovered != null) setState(() => _hovered = null);
            } else if (event is FlTapUpEvent) {
              setState(() {
                _selected = original == _selected ? null : original;
              });
              if (original != null) widget.onSliceTapped?.call(original);
            }
          },
        ),
      ),
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(child: chart),
        if (isDonut && center != null)
          SizedBox(
            width: hole * 1.5,
            height: hole * 1.3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: hole * 1.5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      center,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall,
                    ),
                    if (sub != null)
                      Text(
                        sub,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
