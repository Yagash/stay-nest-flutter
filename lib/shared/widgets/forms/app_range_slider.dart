import 'package:flutter/material.dart';

import 'app_slider_header.dart';

String _defaultFormat(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// Labeled two-thumb range slider with a "start – end" readout.
///
/// ```dart
/// AppRangeSlider(
///   label: 'Price',
///   values: const RangeValues(20, 80),
///   max: 100,
///   valueFormatter: (v) => '\$${v.round()}',
///   onChanged: (r) => setState(() => range = r),
/// )
/// ```
class AppRangeSlider extends StatelessWidget {
  const AppRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.label,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.showValue = true,
    this.valueFormatter,
    this.enabled = true,
    this.onChangeEnd,
    this.activeColor,
    this.inactiveColor,
  });

  final RangeValues values;
  final ValueChanged<RangeValues>? onChanged;
  final String? label;
  final double min;
  final double max;
  final int? divisions;
  final bool showValue;
  final String Function(double value)? valueFormatter;
  final bool enabled;
  final ValueChanged<RangeValues>? onChangeEnd;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final format = valueFormatter ?? _defaultFormat;
    final active = enabled && onChanged != null;
    final start = values.start.clamp(min, max).toDouble();
    final end = values.end.clamp(start, max).toDouble();
    final clamped = RangeValues(start, end);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSliderHeader(
          label: label,
          valueText: showValue ? '${format(start)} – ${format(end)}' : null,
          enabled: active,
        ),
        RangeSlider(
          values: clamped,
          min: min,
          max: max,
          divisions: divisions,
          labels: divisions != null
              ? RangeLabels(format(start), format(end))
              : null,
          semanticFormatterCallback: format,
          onChanged: active ? onChanged : null,
          onChangeEnd: active ? onChangeEnd : null,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
        ),
      ],
    );
  }
}
