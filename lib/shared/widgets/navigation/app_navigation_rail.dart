import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_nav_item.dart';

/// Material 3 navigation rail driven by the shared [AppNavItem] model.
///
/// Supports an extended (labels beside icons) mode, an optional built-in
/// toggle button for it, and `leading` / `trailing` slots.
///
/// ```dart
/// AppNavigationRail(
///   items: items,
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
///   showExtendToggle: true,
///   leading: FloatingActionButton.small(onPressed: () {}, child: Icon(Icons.add)),
/// )
/// ```
class AppNavigationRail extends StatefulWidget {
  const AppNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.extended = false,
    this.showExtendToggle = false,
    this.onExtendedChanged,
    this.leading,
    this.trailing,
    this.labelType,
    this.backgroundColor,
    this.indicatorColor,
    this.elevation,
    this.minExtendedWidth,
    this.groupAlignment,
  }) : assert(items.length >= 2, 'NavigationRail needs at least 2 items');

  final List<AppNavItem> items;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  /// Initial / externally driven extended state.
  final bool extended;

  /// Adds a menu button above [leading] that toggles extended mode.
  final bool showExtendToggle;

  /// Called when the built-in toggle changes the extended state.
  final ValueChanged<bool>? onExtendedChanged;

  final Widget? leading;
  final Widget? trailing;

  /// Label behavior when collapsed. Defaults to [NavigationRailLabelType.all].
  /// Ignored (forced to none) while extended.
  final NavigationRailLabelType? labelType;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final double? elevation;
  final double? minExtendedWidth;

  /// -1 (top) .. 1 (bottom). Defaults to top.
  final double? groupAlignment;

  @override
  State<AppNavigationRail> createState() => _AppNavigationRailState();
}

class _AppNavigationRailState extends State<AppNavigationRail> {
  late bool _extended = widget.extended;

  @override
  void didUpdateWidget(covariant AppNavigationRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.extended != widget.extended) _extended = widget.extended;
  }

  void _toggle() {
    setState(() => _extended = !_extended);
    widget.onExtendedChanged?.call(_extended);
  }

  @override
  Widget build(BuildContext context) {
    final labelType = _extended
        ? NavigationRailLabelType.none
        : (widget.labelType ?? NavigationRailLabelType.all);
    final labelsHidden =
        labelType == NavigationRailLabelType.none && !_extended;

    Widget? leading = widget.leading;
    if (widget.showExtendToggle) {
      leading = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: _extended ? 'Collapse navigation' : 'Expand navigation',
            icon: Icon(_extended ? Icons.menu_open : Icons.menu),
            onPressed: _toggle,
          ),
          if (widget.leading != null) ...[
            const SizedBox(height: AppSpacing.sm),
            widget.leading!,
          ],
        ],
      );
    }

    Widget wrapTooltip(AppNavItem item, Widget icon) => labelsHidden
        ? Tooltip(message: item.tooltip ?? item.label, child: icon)
        : icon;

    final rail = NavigationRail(
      selectedIndex: widget.selectedIndex?.clamp(0, widget.items.length - 1),
      onDestinationSelected: widget.onSelected,
      extended: _extended,
      labelType: labelType,
      leading: leading,
      trailing: widget.trailing,
      backgroundColor: widget.backgroundColor,
      indicatorColor: widget.indicatorColor,
      elevation: widget.elevation,
      minExtendedWidth: widget.minExtendedWidth,
      groupAlignment: widget.groupAlignment ?? -1,
      destinations: [
        for (final item in widget.items)
          NavigationRailDestination(
            icon: wrapTooltip(item, item.buildIcon()),
            selectedIcon: wrapTooltip(item, item.buildIcon(selected: true)),
            label: Text(item.label),
          ),
      ],
    );

    // Scroll instead of overflowing on short heights / large text scales.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) return rail;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(child: rail),
          ),
        );
      },
    );
  }
}
