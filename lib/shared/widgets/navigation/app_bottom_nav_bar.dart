import 'package:flutter/material.dart';

import 'app_nav_item.dart';

/// Material 3 bottom navigation bar driven by the shared [AppNavItem] model.
///
/// ```dart
/// AppBottomNavBar(
///   items: items,
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
/// )
/// ```
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.labelBehavior,
    this.backgroundColor,
    this.indicatorColor,
    this.elevation,
    this.height,
    this.floating = false,
  }) : assert(items.length >= 2, 'NavigationBar needs at least 2 items');

  /// Renders the bar as a rounded, elevated pill inset from the screen edges
  /// instead of a full-width bar. Floating bars are icon-only unless
  /// [labelBehavior] says otherwise (labels stay as tooltips/semantics).
  final bool floating;

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Defaults to the theme's [NavigationBarThemeData.labelBehavior]
  /// (or `alwaysHide` when [floating]).
  final NavigationDestinationLabelBehavior? labelBehavior;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final double? elevation;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (!floating) return _bar(context);

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(28));

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: isDark ? 0.45 : 0.10),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color:
                  backgroundColor ??
                  (isDark
                      ? scheme.surfaceContainerHigh
                      : scheme.surfaceContainerLowest),
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              // The outer SafeArea already handles the system inset.
              child: MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: NavigationBarTheme(
                  data: NavigationBarTheme.of(context).copyWith(
                    iconTheme: WidgetStateProperty.resolveWith(
                      (states) => IconThemeData(
                        color: states.contains(WidgetState.selected)
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final style = Theme.of(context).textTheme.labelMedium;
                      return states.contains(WidgetState.selected)
                          ? style?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            )
                          : style?.copyWith(color: scheme.onSurfaceVariant);
                    }),
                  ),
                  child: _bar(
                    context,
                    background: Colors.transparent,
                    indicator: indicatorColor ?? scheme.primaryContainer,
                    barHeight: height ?? 64,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(
    BuildContext context, {
    Color? background,
    Color? indicator,
    double? barHeight,
  }) {
    return NavigationBar(
      selectedIndex: selectedIndex.clamp(0, items.length - 1),
      onDestinationSelected: onSelected,
      labelBehavior:
          labelBehavior ??
          (floating ? NavigationDestinationLabelBehavior.alwaysHide : null),
      backgroundColor: background ?? backgroundColor,
      indicatorColor: indicator ?? indicatorColor,
      elevation: floating ? 0 : elevation,
      height: barHeight ?? height,
      surfaceTintColor: floating ? Colors.transparent : null,
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: item.buildIcon(),
            selectedIcon: item.buildIcon(selected: true),
            label: item.label,
            tooltip: item.tooltip ?? item.label,
          ),
      ],
    );
  }
}
