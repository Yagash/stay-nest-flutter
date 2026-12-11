import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_chart_card.dart';
import 'app_chart_legend.dart';
import 'chart_models.dart';
import 'chart_palette.dart';

/// Themed line chart (and area chart via [filled]) built on fl_chart.
///
/// Colors come from [chartPalette] unless a series sets its own color or
/// [colors] is passed. Tapping a legend entry toggles that series.
///
/// ```dart
/// AppLineChart(
///   title: 'Revenue',
///   series: [AppChartSeries.fromValues('2025', [3, 5, 4, 8])],
///   xLabels: ['Q1', 'Q2', 'Q3', 'Q4'],
///   curved: true,
/// )
/// ```
class AppLineChart extends StatefulWidget {
  const AppLineChart({
    super.key,
    required this.series,
    this.xLabels,
    this.xAxisLabel,
    this.yAxisLabel,
    this.title,
    this.subtitle,
    this.showGrid = true,
    this.showDots = true,
    this.curved = false,
    this.filled = false,
    this.showTooltip = true,
    this.showLegend = true,
    this.toggleableLegend = true,
    this.minY,
    this.maxY,
    this.yLabelFormatter,
    this.xLabelFormatter,
    this.colors,
    this.lineWidth = 3,
    this.height = 240,
    this.aspectRatio,
    this.emptyMessage = 'No data to display',
    this.padding,
    this.backgroundColor,
    this.decorated = true,
    this.semanticLabel,
  });

  final List<AppChartSeries> series;

  /// Labels for integer x values (x = index into this list).
  final List<String>? xLabels;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final String? title;
  final String? subtitle;
  final bool showGrid;
  final bool showDots;
  final bool curved;

  /// Fills the area below each line with a gradient (area chart).
  final bool filled;
  final bool showTooltip;
  final bool showLegend;

  /// Whether tapping a legend entry hides/shows the series.
  final bool toggleableLegend;
  final double? minY;
  final double? maxY;
  final String Function(double value)? yLabelFormatter;

  /// Used for x axis labels when [xLabels] is null.
  final String Function(double value)? xLabelFormatter;

  /// Per-chart palette override.
  final List<Color>? colors;
  final double lineWidth;
  final double height;
  final double? aspectRatio;
  final String emptyMessage;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final bool decorated;

  /// Overrides the generated screen-reader summary.
  final String? semanticLabel;

  @override
  State<AppLineChart> createState() => _AppLineChartState();
}

class _AppLineChartState extends State<AppLineChart> {
  final Set<int> _hidden = {};

  String get _kind => widget.filled ? 'Area chart' : 'Line chart';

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
      emptyIcon: Icons.show_chart,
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
            describeChartSeries(_kind, widget.series, formatter: yFmt),
        child: ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) =>
                LineChart(_data(context, constraints, visible, colors, yFmt)),
          ),
        ),
      ),
    );
  }

  LineChartData _data(
    BuildContext context,
    BoxConstraints constraints,
    List<int> visible,
    List<Color> colors,
    String Function(double) yFmt,
  ) {
    final style = AppChartStyle.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final surface = context.colors.surface;
    final labels = widget.xLabels;
    final maxLabels = math.max(
      2,
      (constraints.maxWidth / (AppSpacing.xxxl + AppSpacing.sm)).floor(),
    );
    final xInterval = labels != null && labels.isNotEmpty
        ? math.max(1, (labels.length / maxLabels).ceil()).toDouble()
        : null;

    Widget bottomTitle(double value, TitleMeta meta) {
      String text;
      if (labels != null) {
        final idx = value.round();
        if ((value - idx).abs() > 0.001 || idx < 0 || idx >= labels.length) {
          return const SizedBox.shrink();
        }
        text = labels[idx];
      } else {
        text = (widget.xLabelFormatter ?? defaultChartNumberFormatter)(value);
      }
      return SideTitleWidget(
        meta: meta,
        child: Text(text, style: style.axisLabel),
      );
    }

    Widget leftTitle(double value, TitleMeta meta) {
      if (value == meta.max || value == meta.min) {
        // Avoid clipping at the extremes when fl_chart adds bounds.
        if (value != value.roundToDouble()) return const SizedBox.shrink();
      }
      return SideTitleWidget(
        meta: meta,
        child: Text(yFmt(value), style: style.axisLabel),
      );
    }

    AxisTitles axisName(String? name, AxisTitles base) => AxisTitles(
      axisNameWidget: name == null ? null : Text(name, style: style.axisTitle),
      axisNameSize: name == null ? 0 : scaler.scale(AppSpacing.xl),
      sideTitles: base.sideTitles,
    );

    final bars = [
      for (final i in visible)
        LineChartBarData(
          spots: [for (final p in widget.series[i].points) FlSpot(p.x, p.y)],
          color: colors[i],
          barWidth: widget.lineWidth,
          isCurved: widget.curved,
          preventCurveOverShooting: true,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: widget.showDots,
            getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
              radius: AppSpacing.xs,
              color: colors[i],
              strokeColor: surface,
              strokeWidth: AppSpacing.xxs,
            ),
          ),
          belowBarData: BarAreaData(
            show: widget.filled,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors[i].withValues(alpha: 0.35),
                colors[i].withValues(alpha: 0.02),
              ],
            ),
          ),
        ),
    ];

    return LineChartData(
      lineBarsData: bars,
      minY: widget.minY,
      maxY: widget.maxY,
      clipData: const FlClipData.all(),
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: widget.showGrid,
        verticalInterval: xInterval,
        getDrawingHorizontalLine: (_) => FlLine(
          color: style.gridColor,
          strokeWidth: AppChartStyle.gridStroke,
        ),
        getDrawingVerticalLine: (_) => FlLine(
          color: style.gridColor,
          strokeWidth: AppChartStyle.gridStroke,
          dashArray: const [4, 4],
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        bottomTitles: axisName(
          widget.xAxisLabel,
          AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: xInterval,
              reservedSize: scaler.scale(AppSpacing.xl + AppSpacing.xs),
              getTitlesWidget: bottomTitle,
            ),
          ),
        ),
        leftTitles: axisName(
          widget.yAxisLabel,
          AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: scaler.scale(AppSpacing.xxxl - AppSpacing.xs),
              getTitlesWidget: leftTitle,
            ),
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        enabled: widget.showTooltip,
        handleBuiltInTouches: widget.showTooltip,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => style.tooltipBackground,
          tooltipBorderRadius: BorderRadius.circular(AppRadius.md),
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          maxContentWidth: AppSpacing.xxxl * 4,
          getTooltipItems: (spots) => [
            for (final s in spots)
              LineTooltipItem(
                '${widget.series[visible[s.barIndex]].name}: ${yFmt(s.y)}',
                style.tooltipText,
                children: [
                  if (labels != null &&
                      s == spots.last &&
                      s.x.round() >= 0 &&
                      s.x.round() < labels.length)
                    TextSpan(text: '\n${labels[s.x.round()]}'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Convenience for `AppLineChart(filled: true)` — an area chart. Shares all
/// logic with [AppLineChart].
///
/// ```dart
/// AppAreaChart(series: [AppChartSeries.fromValues('Users', [1, 4, 3])])
/// ```
class AppAreaChart extends AppLineChart {
  const AppAreaChart({
    super.key,
    required super.series,
    super.xLabels,
    super.xAxisLabel,
    super.yAxisLabel,
    super.title,
    super.subtitle,
    super.showGrid,
    super.showDots = false,
    super.curved = true,
    super.showTooltip,
    super.showLegend,
    super.toggleableLegend,
    super.minY,
    super.maxY,
    super.yLabelFormatter,
    super.xLabelFormatter,
    super.colors,
    super.lineWidth,
    super.height,
    super.aspectRatio,
    super.emptyMessage,
    super.padding,
    super.backgroundColor,
    super.decorated,
    super.semanticLabel,
  }) : super(filled: true);
}
