import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_chart_card.dart';
import 'app_chart_legend.dart';
import 'chart_models.dart';
import 'chart_palette.dart';

/// Themed vertical bar chart. One series = simple bars; several series =
/// grouped bars side by side, or one stacked bar per x when [stacked].
///
/// Bars are grouped by distinct x value (sorted). [xLabels] label each group
/// by position. Stacked mode assumes non-negative values.
///
/// ```dart
/// AppBarChart(
///   title: 'Orders',
///   series: [
///     AppChartSeries.fromValues('Online', [5, 7, 3]),
///     AppChartSeries.fromValues('Store', [2, 4, 6]),
///   ],
///   xLabels: ['Mon', 'Tue', 'Wed'],
///   stacked: true,
/// )
/// ```
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    super.key,
    required this.series,
    this.xLabels,
    this.xAxisLabel,
    this.yAxisLabel,
    this.title,
    this.subtitle,
    this.stacked = false,
    this.showGrid = true,
    this.showTooltip = true,
    this.showLegend = true,
    this.toggleableLegend = true,
    this.barWidth,
    this.radius,
    this.minY,
    this.maxY,
    this.yLabelFormatter,
    this.colors,
    this.height = 240,
    this.aspectRatio,
    this.emptyMessage = 'No data to display',
    this.padding,
    this.backgroundColor,
    this.decorated = true,
    this.semanticLabel,
  });

  final List<AppChartSeries> series;
  final List<String>? xLabels;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final String? title;
  final String? subtitle;
  final bool stacked;

  /// Horizontal grid lines only.
  final bool showGrid;
  final bool showTooltip;
  final bool showLegend;
  final bool toggleableLegend;

  /// Bar thickness. Defaults to [AppSpacing.lg] (stacked / single) or
  /// [AppSpacing.md] (grouped).
  final double? barWidth;

  /// Top corner radius. Defaults to [AppRadius.sm].
  final double? radius;
  final double? minY;
  final double? maxY;
  final String Function(double value)? yLabelFormatter;
  final List<Color>? colors;
  final double height;
  final double? aspectRatio;
  final String emptyMessage;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final bool decorated;
  final String? semanticLabel;

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> {
  final Set<int> _hidden = {};

  void _toggle(int i) => setState(() {
    if (!_hidden.remove(i)) _hidden.add(i);
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      for (var i = 0; i < widget.series.length; i++)
        resolveChartColor(
          context,
          i,
          itemColor: widget.series[i].color,
          overrides: widget.colors,
        ),
    ];
    final visible = [
      for (var i = 0; i < widget.series.length; i++)
        if (!_hidden.contains(i) && !widget.series[i].isEmpty) i,
    ];
    final noData = widget.series.every((s) => s.isEmpty);
    final yFmt = widget.yLabelFormatter ?? defaultChartNumberFormatter;

    return AppChartCard(
      title: widget.title,
      subtitle: widget.subtitle,
      height: widget.height,
      aspectRatio: widget.aspectRatio,
      padding: widget.padding,
      backgroundColor: widget.backgroundColor,
      decorated: widget.decorated,
      isEmpty: noData || visible.isEmpty,
      emptyMessage: noData ? widget.emptyMessage : 'All series are hidden',
      legend: widget.showLegend && !noData
          ? [
              for (var i = 0; i < widget.series.length; i++)
                AppChartLegendEntry(
                  label: widget.series[i].name,
                  color: colors[i],
                  visible: !_hidden.contains(i),
                ),
            ]
          : null,
      onLegendTap: widget.toggleableLegend ? _toggle : null,
      child: Semantics(
        container: true,
        image: true,
        label:
            widget.semanticLabel ??
            describeChartSeries(
              widget.stacked ? 'Stacked bar chart' : 'Bar chart',
              widget.series,
              formatter: yFmt,
            ),
        child: ExcludeSemantics(
          child: BarChart(_data(context, visible, colors, yFmt)),
        ),
      ),
    );
  }

  BarChartData _data(
    BuildContext context,
    List<int> visible,
    List<Color> colors,
    String Function(double) yFmt,
  ) {
    final style = AppChartStyle.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final xs = <double>{
      for (final i in visible)
        for (final p in widget.series[i].points) p.x,
    }.toList()..sort();
    double valueAt(int s, double x) {
      for (final p in widget.series[s].points) {
        if (p.x == x) return p.y;
      }
      return 0;
    }

    final grouped = !widget.stacked && visible.length > 1;
    final width = widget.barWidth ?? (grouped ? AppSpacing.md : AppSpacing.lg);
    final r = Radius.circular(widget.radius ?? AppRadius.sm);
    final topRadius = BorderRadius.only(topLeft: r, topRight: r);

    final groups = <BarChartGroupData>[];
    for (var g = 0; g < xs.length; g++) {
      final x = xs[g];
      if (widget.stacked) {
        var from = 0.0;
        final items = <BarChartRodStackItem>[];
        for (final s in visible) {
          final v = valueAt(s, x);
          items.add(BarChartRodStackItem(from, from + v, colors[s]));
          from += v;
        }
        groups.add(
          BarChartGroupData(
            x: g,
            barRods: [
              BarChartRodData(
                toY: from,
                width: width,
                color: Colors.transparent,
                borderRadius: topRadius,
                rodStackItems: items,
              ),
            ],
          ),
        );
      } else {
        groups.add(
          BarChartGroupData(
            x: g,
            barsSpace: AppSpacing.xs,
            barRods: [
              for (final s in visible)
                BarChartRodData(
                  toY: valueAt(s, x),
                  width: width,
                  color: colors[s],
                  borderRadius: topRadius,
                ),
            ],
          ),
        );
      }
    }

    String groupLabel(int g) {
      final labels = widget.xLabels;
      if (labels != null && g < labels.length) return labels[g];
      return defaultChartNumberFormatter(xs[g]);
    }

    return BarChartData(
      barGroups: groups,
      minY: widget.minY,
      maxY: widget.maxY,
      alignment: BarChartAlignment.spaceAround,
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: widget.showGrid,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(
          color: style.gridColor,
          strokeWidth: AppChartStyle.gridStroke,
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        bottomTitles: AxisTitles(
          axisNameWidget: widget.xAxisLabel == null
              ? null
              : Text(widget.xAxisLabel!, style: style.axisTitle),
          axisNameSize: widget.xAxisLabel == null
              ? 0
              : scaler.scale(AppSpacing.xl),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: scaler.scale(AppSpacing.xl + AppSpacing.xs),
            getTitlesWidget: (value, meta) {
              final g = value.toInt();
              if (g < 0 || g >= xs.length) return const SizedBox.shrink();
              return SideTitleWidget(
                meta: meta,
                child: Text(
                  groupLabel(g),
                  style: style.axisLabel,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: widget.yAxisLabel == null
              ? null
              : Text(widget.yAxisLabel!, style: style.axisTitle),
          axisNameSize: widget.yAxisLabel == null
              ? 0
              : scaler.scale(AppSpacing.xl),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: scaler.scale(AppSpacing.xxxl - AppSpacing.xs),
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(yFmt(value), style: style.axisLabel),
            ),
          ),
        ),
      ),
      barTouchData: BarTouchData(
        enabled: widget.showTooltip,
        handleBuiltInTouches: widget.showTooltip,
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => style.tooltipBackground,
          tooltipBorderRadius: BorderRadius.circular(AppRadius.md),
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          maxContentWidth: AppSpacing.xxxl * 4,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final x = xs[groupIndex];
            final lines = widget.stacked
                ? [
                    for (final s in visible.reversed)
                      '${widget.series[s].name}: ${yFmt(valueAt(s, x))}',
                  ]
                : [
                    '${widget.series[visible[rodIndex]].name}: '
                        '${yFmt(rod.toY)}',
                  ];
            return BarTooltipItem(
              '${groupLabel(groupIndex)}\n',
              style.tooltipText.copyWith(fontWeight: FontWeight.w600),
              children: [
                TextSpan(text: lines.join('\n'), style: style.tooltipText),
              ],
            );
          },
        ),
      ),
    );
  }
}
