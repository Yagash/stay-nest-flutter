import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed divider, horizontal or vertical, optionally with a centered
/// [label] (renders as "—— OR ——").
///
/// A vertical divider needs a bounded height from its parent (e.g. inside an
/// `IntrinsicHeight` row or a `SizedBox`).
///
/// ```dart
/// const AppDivider(label: 'OR')
/// const AppDivider(axis: Axis.vertical, indent: 8)
/// ```
class AppDivider extends StatelessWidget {
  const AppDivider({
    super.key,
    this.label,
    this.axis = Axis.horizontal,
    this.thickness,
    this.indent,
    this.endIndent,
    this.spacing,
    this.color,
    this.labelStyle,
  });

  final String? label;
  final Axis axis;

  /// Line thickness. Defaults to the theme divider thickness (1).
  final double? thickness;
  final double? indent;
  final double? endIndent;

  /// Total extent along the cross axis. Defaults to [AppSpacing.lg].
  final double? spacing;
  final Color? color;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final lineColor = color ?? context.colors.outlineVariant;
    final space = spacing ?? AppSpacing.lg;
    final horizontal = axis == Axis.horizontal;

    Widget line({double? start, double? end}) => horizontal
        ? Divider(
            height: space,
            thickness: thickness,
            indent: start,
            endIndent: end,
            color: lineColor,
          )
        : VerticalDivider(
            width: space,
            thickness: thickness,
            indent: start,
            endIndent: end,
            color: lineColor,
          );

    if (label == null) return line(start: indent, end: endIndent);

    final text = Padding(
      padding: horizontal
          ? const EdgeInsets.symmetric(horizontal: AppSpacing.md)
          : const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(
        label!,
        style:
            labelStyle ??
            context.textStyles.labelMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
      ),
    );
    final children = [
      Expanded(child: line(start: indent)),
      text,
      Expanded(child: line(end: endIndent)),
    ];
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: horizontal
            ? Row(children: children)
            : Column(children: children),
      ),
    );
  }
}
