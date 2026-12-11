import 'package:flutter/material.dart';

/// A single (x, y) data point used by [AppChartSeries].
///
/// ```dart
/// const AppChartPoint(0, 12.5)
/// ```
@immutable
class AppChartPoint {
  const AppChartPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is AppChartPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

/// A named series of points for line, area and bar charts.
///
/// [color] overrides the palette color for this series only.
///
/// ```dart
/// AppChartSeries(
///   name: 'Revenue',
///   points: [AppChartPoint(0, 4), AppChartPoint(1, 7)],
/// )
/// ```
@immutable
class AppChartSeries {
  const AppChartSeries({required this.name, required this.points, this.color});

  final String name;
  final List<AppChartPoint> points;
  final Color? color;

  /// Convenience constructor from plain y values; x = index.
  factory AppChartSeries.fromValues(
    String name,
    List<num> values, {
    Color? color,
  }) {
    return AppChartSeries(
      name: name,
      color: color,
      points: [
        for (var i = 0; i < values.length; i++)
          AppChartPoint(i.toDouble(), values[i].toDouble()),
      ],
    );
  }

  bool get isEmpty => points.isEmpty;
}

/// One slice of an [AppPieChart].
///
/// ```dart
/// const AppChartSlice(label: 'Direct', value: 42)
/// ```
@immutable
class AppChartSlice {
  const AppChartSlice({required this.label, required this.value, this.color});

  final String label;
  final double value;
  final Color? color;
}

/// Formats a number for axis labels / tooltips: `1200 -> 1.2k`, `3.0 -> 3`.
String defaultChartNumberFormatter(double value) {
  final abs = value.abs();
  if (abs >= 1000000) return '${_trim(value / 1000000)}M';
  if (abs >= 1000) return '${_trim(value / 1000)}k';
  return _trim(value);
}

String _trim(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  final s = v.toStringAsFixed(v.abs() < 10 ? 2 : 1);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

/// Builds the screen-reader summary for an axis chart, e.g.
/// "Line chart: Revenue, 6 points, min 10, max 50."
String describeChartSeries(
  String kind,
  List<AppChartSeries> series, {
  String Function(double)? formatter,
}) {
  final fmt = formatter ?? defaultChartNumberFormatter;
  if (series.every((s) => s.isEmpty)) return '$kind: no data';
  final parts = <String>[];
  for (final s in series) {
    if (s.isEmpty) {
      parts.add('${s.name}, no data');
      continue;
    }
    final ys = s.points.map((p) => p.y);
    final min = ys.reduce((a, b) => a < b ? a : b);
    final max = ys.reduce((a, b) => a > b ? a : b);
    parts.add(
      '${s.name}, ${s.points.length} points, min ${fmt(min)}, max ${fmt(max)}',
    );
  }
  return '$kind: ${parts.join('; ')}';
}
