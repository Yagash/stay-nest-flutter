import 'package:flutter/material.dart';

/// One navigation destination, shared by every navigation component
/// ([AppBottomNavBar], [AppNavigationRail], [AppDrawer],
/// [AppAdaptiveScaffold]).
///
/// Define the list once and hand the same list (and the same selected index)
/// to whichever component fits the current layout:
///
/// ```dart
/// const items = [
///   AppNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined,
///       selectedIcon: Icons.home),
///   AppNavItem(id: 'inbox', label: 'Inbox', icon: Icons.inbox_outlined,
///       badgeCount: 3),
/// ];
/// AppBottomNavBar(items: items, selectedIndex: 0, onSelected: (i) {});
/// ```
@immutable
class AppNavItem {
  const AppNavItem({
    required this.id,
    required this.label,
    required this.icon,
    this.route,
    this.selectedIcon,
    this.badgeCount,
    this.tooltip,
  });

  /// Stable identifier (useful for analytics / restoring selection).
  final String id;

  /// Optional route path (e.g. for go_router). Navigation itself is left to
  /// the `onSelected` callback.
  final String? route;

  final String label;
  final IconData icon;

  /// Icon shown when this destination is active. Falls back to [icon].
  final IconData? selectedIcon;

  /// Shows a numeric badge when > 0.
  final int? badgeCount;

  /// Tooltip text. Falls back to [label] where a tooltip is shown.
  final String? tooltip;

  /// Builds the (optionally badged) icon for this item.
  Widget buildIcon({bool selected = false, Color? color}) => AppNavIcon(
    icon: selected ? (selectedIcon ?? icon) : icon,
    badgeCount: badgeCount,
    color: color,
  );
}

/// A titled group of [AppNavItem]s, used by [AppDrawer] to render sections
/// separated by dividers.
///
/// ```dart
/// AppNavSection(title: 'Library', items: [...])
/// ```
@immutable
class AppNavSection {
  const AppNavSection({this.title, required this.items});

  final String? title;
  final List<AppNavItem> items;
}

/// Icon with an optional count badge — the single place where navigation
/// badges are built (used by nav bar, rail, drawer and tabs).
///
/// ```dart
/// AppNavIcon(icon: Icons.inbox, badgeCount: 4)
/// ```
class AppNavIcon extends StatelessWidget {
  const AppNavIcon({
    super.key,
    required this.icon,
    this.badgeCount,
    this.color,
    this.size,
    this.badgeColor,
    this.badgeTextColor,
  });

  final IconData icon;
  final int? badgeCount;
  final Color? color;
  final double? size;

  /// Badge background override (defaults to the theme's badge / error color).
  final Color? badgeColor;

  /// Badge label color override.
  final Color? badgeTextColor;

  /// Whether [count] should render a badge.
  static bool hasBadge(int? count) => count != null && count > 0;

  /// Semantic label for a badge count, e.g. "3 new".
  static String badgeSemantics(int count) => '$count new';

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color, size: size);
    final count = badgeCount;
    if (!hasBadge(count)) return iconWidget;
    return Semantics(
      label: badgeSemantics(count!),
      child: Badge.count(
        count: count,
        maxCount: 99,
        backgroundColor: badgeColor,
        textColor: badgeTextColor,
        child: iconWidget,
      ),
    );
  }
}
