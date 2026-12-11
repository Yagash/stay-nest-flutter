import 'package:flutter/material.dart';

import 'app_slider_header.dart';

String _defaultFormat(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// Labeled single-value slider with an optional formatted value readout.
///
/// ```dart
/// AppSlider(
///   label: 'Volume',
///   value: volume,
///   max: 100,
///   divisions: 10,
///   valueFormatter: (v) => '${v.round()}%',
///   onChanged: (v) => setState(() => volume = v),
/// )
/// ```
class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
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
    this.thumbColor,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final String? label;
  final double min;
  final double max;
  final int? divisions;
  final bool showValue;
  final String Function(double value)? valueFormatter;
  final bool enabled;
  final ValueChanged<double>? onChangeEnd;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? thumbColor;

  @override
  Widget build(BuildContext context) {
    final format = valueFormatter ?? _defaultFormat;
    final active = enabled && onChanged != null;
    final clamped = value.clamp(min, max).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSliderHeader(
          label: label,
          valueText: showValue ? format(clamped) : null,
          enabled: active,
        ),
        Slider(
          value: clamped,
          min: min,
          max: max,
          divisions: divisions,
          label: divisions != null ? format(clamped) : null,
          semanticFormatterCallback: format,
          onChanged: active ? onChanged : null,
          onChangeEnd: active ? onChangeEnd : null,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
          thumbColor: thumbColor,
        ),
      ],
    );
  }
}
