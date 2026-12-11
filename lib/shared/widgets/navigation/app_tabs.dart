import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_nav_item.dart';

/// Visual style of [AppTabs] (maps to M3 primary / secondary tabs).
enum AppTabsVariant { primary, secondary }

/// One tab in [AppTabs] / [AppTabBar].
@immutable
class AppTabItem {
  const AppTabItem({required this.label, this.icon, this.badgeCount});

  final String label;
  final IconData? icon;

  /// Shows a numeric badge when > 0.
  final int? badgeCount;
}

/// Tabs component with two modes:
///
/// * **View mode** — pass [children] (one per tab) and the component renders
///   the tab bar plus a swipeable `TabBarView`.
/// * **Controlled mode** — omit [children], pass [selectedIndex] +
///   [onChanged] and render the content yourself.
///
/// The [TabController] is owned internally and recreated when the number of
/// tabs changes.
///
/// ```dart
/// AppTabs(
///   tabs: const [AppTabItem(label: 'Overview'), AppTabItem(label: 'Specs')],
///   children: const [OverviewView(), SpecsView()],
/// )
///
/// AppTabs(
///   tabs: tabs,
///   selectedIndex: index,
///   onChanged: (i) => setState(() => index = i),
///   variant: AppTabsVariant.secondary,
/// )
/// ```
class AppTabs extends StatefulWidget {
  const AppTabs({
    super.key,
    required this.tabs,
    this.children,
    this.selectedIndex,
    this.onChanged,
    this.variant = AppTabsVariant.primary,
    this.isScrollable = false,
    this.viewHeight,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
    this.backgroundColor,
  });

  final List<AppTabItem> tabs;

  /// Tab views. When null the component is in controlled mode.
  final List<Widget>? children;

  /// Selected tab (controlled mode) or initial tab (view mode).
  final int? selectedIndex;
  final ValueChanged<int>? onChanged;
  final AppTabsVariant variant;
  final bool isScrollable;

  /// Height of the view area when the parent gives unbounded height (e.g.
  /// inside a ListView). Defaults to 240 logical pixels.
  final double? viewHeight;
  final Color? indicatorColor;
  final Color? labelColor;
  final Color? unselectedLabelColor;

  /// Background behind the tab bar. Defaults to transparent.
  final Color? backgroundColor;

  /// Default height of the tab bar, used by [AppTabBar.preferredSize].
  static double barHeight(List<AppTabItem> tabs) =>
      tabs.any((t) => t.icon != null)
      ? kToolbarHeight + AppSpacing.lg
      : kTextTabBarHeight;

  @override
  State<AppTabs> createState() => _AppTabsState();
}

class _AppTabsState extends State<AppTabs> with TickerProviderStateMixin {
  late TabController _controller;
  late int _lastReported;

  int _clamp(int? i) => (i ?? 0).clamp(0, widget.tabs.length - 1);

  @override
  void initState() {
    super.initState();
    assert(widget.tabs.isNotEmpty, 'AppTabs needs at least one tab');
    assert(
      widget.children == null || widget.children!.length == widget.tabs.length,
      'children must match tabs length',
    );
    _createController(_clamp(widget.selectedIndex));
  }

  void _createController(int initialIndex) {
    _lastReported = initialIndex;
    _controller = TabController(
      length: widget.tabs.length,
      initialIndex: initialIndex,
      vsync: this,
    )..addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (_controller.indexIsChanging) return;
    _report(_controller.index);
  }

  void _report(int index) {
    if (index == _lastReported) return;
    _lastReported = index;
    widget.onChanged?.call(index);
  }

  @override
  void didUpdateWidget(covariant AppTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      final index = _clamp(widget.selectedIndex ?? _controller.index);
      _controller
        ..removeListener(_onControllerChanged)
        ..dispose();
      _createController(index);
    } else if (widget.selectedIndex != null &&
        widget.selectedIndex != _controller.index) {
      final index = _clamp(widget.selectedIndex);
      _lastReported = index;
      _controller.animateTo(index);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    super.dispose();
  }

  Widget _buildTab(AppTabItem tab) {
    if (tab.icon != null) {
      return Tab(
        icon: AppNavIcon(icon: tab.icon!, badgeCount: tab.badgeCount),
        text: tab.label,
      );
    }
    if (!AppNavIcon.hasBadge(tab.badgeCount)) return Tab(text: tab.label);
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(tab.label, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: AppSpacing.xs),
          Semantics(
            label: AppNavIcon.badgeSemantics(tab.badgeCount!),
            child: Badge.count(count: tab.badgeCount!, maxCount: 99),
          ),
        ],
      ),
    );
  }

  Widget _buildBar() {
    final tabs = [for (final t in widget.tabs) _buildTab(t)];
    final align = widget.isScrollable ? TabAlignment.start : null;
    final bar = switch (widget.variant) {
      AppTabsVariant.primary => TabBar(
        controller: _controller,
        tabs: tabs,
        isScrollable: widget.isScrollable,
        tabAlignment: align,
        onTap: _report,
        indicatorColor: widget.indicatorColor,
        labelColor: widget.labelColor,
        unselectedLabelColor: widget.unselectedLabelColor,
      ),
      AppTabsVariant.secondary => TabBar.secondary(
        controller: _controller,
        tabs: tabs,
        isScrollable: widget.isScrollable,
        tabAlignment: align,
        onTap: _report,
        indicatorColor: widget.indicatorColor,
        labelColor: widget.labelColor,
        unselectedLabelColor: widget.unselectedLabelColor,
      ),
    };
    return Material(
      color: widget.backgroundColor ?? Colors.transparent,
      child: bar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final views = widget.children;
    if (views == null) return _buildBar();
    return LayoutBuilder(
      builder: (context, constraints) {
        final view = TabBarView(controller: _controller, children: views);
        final bounded = constraints.hasBoundedHeight;
        return Column(
          mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildBar(),
            if (bounded)
              Expanded(child: view)
            else
              SizedBox(height: widget.viewHeight ?? 240, child: view),
          ],
        );
      },
    );
  }
}

/// [AppTabs] in controlled mode as a [PreferredSizeWidget], for use as
/// `AppHeader.bottom` / `AppBar.bottom`.
///
/// ```dart
/// AppHeader(
///   title: 'Orders',
///   bottom: AppTabBar(
///     tabs: const [AppTabItem(label: 'Open'), AppTabItem(label: 'Closed')],
///     selectedIndex: tab,
///     onChanged: (i) => setState(() => tab = i),
///   ),
/// )
/// ```
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.variant = AppTabsVariant.primary,
    this.isScrollable = false,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
  });

  final List<AppTabItem> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final AppTabsVariant variant;
  final bool isScrollable;
  final Color? indicatorColor;
  final Color? labelColor;
  final Color? unselectedLabelColor;

  @override
  Size get preferredSize => Size.fromHeight(AppTabs.barHeight(tabs));

  @override
  Widget build(BuildContext context) => AppTabs(
    tabs: tabs,
    selectedIndex: selectedIndex,
    onChanged: onChanged,
    variant: variant,
    isScrollable: isScrollable,
    indicatorColor: indicatorColor,
    labelColor: labelColor,
    unselectedLabelColor: unselectedLabelColor,
  );
}
