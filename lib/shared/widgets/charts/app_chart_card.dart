import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_chart_legend.dart';

/// A card that frames a chart: title, subtitle, wrapping legend, a fixed or
/// responsive plot height and an empty-data state.
///
/// All charts in this library render inside it; it can also wrap any custom
/// chart widget.
///
/// ```dart
/// AppChartCard(
///   title: 'Revenue',
///   subtitle: 'Last 6 months',
///   legend: [AppChartLegendEntry(label: 'EU', color: c.primary)],
///   isEmpty: data.isEmpty,
///   child: MyChart(data),
/// )
/// ```
class AppChartCard extends StatelessWidget {
  const AppChartCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.legend,
    this.onLegendTap,
    this.height = 240,
    this.aspectRatio,
    this.minHeight,
    this.isEmpty = false,
    this.emptyMessage = 'No data to display',
    this.emptyIcon = Icons.bar_chart_outlined,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.radius,
    this.decorated = true,
  });

  /// The plot. Receives the full plot area (width x [height]).
  final Widget child;
  final String? title;
  final String? subtitle;

  /// Optional widget at the end of the header row (e.g. a menu).
  final Widget? trailing;
  final List<AppChartLegendEntry>? legend;
  final ValueChanged<int>? onLegendTap;

  /// Plot height. Ignored when [aspectRatio] is set.
  final double height;

  /// When set, plot height = available width / aspectRatio (responsive).
  final double? aspectRatio;

  /// Lower bound for the responsive height.
  final double? minHeight;
  final bool isEmpty;
  final String emptyMessage;
  final IconData emptyIcon;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? radius;

  /// When false, renders without border/background (plain layout).
  final bool decorated;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasHeader = title != null || subtitle != null || trailing != null;

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasHeader) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Semantics(
                        header: true,
                        child: Text(
                          title!,
                          style: context.textStyles.titleMedium,
                        ),
                      ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (legend != null && legend!.isNotEmpty) ...[
          AppChartLegend(entries: legend!, onEntryTap: onLegendTap),
          const SizedBox(height: AppSpacing.sm),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            var h = height;
            if (aspectRatio != null && constraints.maxWidth.isFinite) {
              h = constraints.maxWidth / aspectRatio!;
            }
            if (minHeight != null && h < minHeight!) h = minHeight!;
            return SizedBox(
              height: h,
              child: isEmpty ? _EmptyState(emptyMessage, emptyIcon) : child,
            );
          },
        ),
      ],
    );

    if (!decorated) {
      return Padding(padding: padding ?? EdgeInsets.zero, child: body);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceContainerLow,
        border: Border.all(color: borderColor ?? colors.outlineVariant),
        borderRadius: BorderRadius.circular(radius ?? AppRadius.lg),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
        child: body,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.message, this.icon);

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.onSurfaceVariant;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: AppSpacing.xxl),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
