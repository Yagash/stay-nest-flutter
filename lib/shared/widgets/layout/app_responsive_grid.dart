import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/theme/theme.dart';
import 'app_responsive_builder.dart';

/// A shrink-wrapping grid whose column count adapts to the available width.
///
/// Either give [minItemWidth] (as many columns as fit) or per-size column
/// counts ([mobileColumns] / [tabletColumns] / [desktopColumns]). Safe inside
/// scrolling parents (no unbounded Expanded / GridView needed).
///
/// ```dart
/// AppResponsiveGrid(
///   minItemWidth: 200,
///   children: [for (final p in products) ProductCard(product: p)],
/// )
/// ```
class AppResponsiveGrid extends StatelessWidget {
  const AppResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth,
    this.mobileColumns = 1,
    this.tabletColumns,
    this.desktopColumns,
    this.spacing = AppSpacing.md,
    this.runSpacing,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  final List<Widget> children;

  /// When set, overrides the per-size column counts.
  final double? minItemWidth;
  final int mobileColumns;
  final int? tabletColumns;
  final int? desktopColumns;
  final double spacing;

  /// Vertical gap between rows. Defaults to [spacing].
  final double? runSpacing;
  final CrossAxisAlignment crossAxisAlignment;

  /// Number of columns for [width]. Exposed for testing.
  int columnsFor(double width) {
    if (minItemWidth != null) {
      return math.max(
        1,
        ((width + spacing) / (minItemWidth! + spacing)).floor(),
      );
    }
    return math.max(
      1,
      resolveForScreenSize(
        screenSizeForWidth(width),
        mobile: mobileColumns,
        tablet: tabletColumns,
        desktop: desktopColumns,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = columnsFor(width);
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          if (rows.isNotEmpty) {
            rows.add(SizedBox(height: runSpacing ?? spacing));
          }
          final cells = <Widget>[];
          for (var c = 0; c < columns; c++) {
            if (c > 0) cells.add(SizedBox(width: spacing));
            final i = start + c;
            cells.add(
              Expanded(
                child: i < children.length ? children[i] : const SizedBox(),
              ),
            );
          }
          rows.add(
            Row(crossAxisAlignment: crossAxisAlignment, children: cells),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
