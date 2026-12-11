import 'package:flutter/material.dart';

import '../../../core/utils/responsive.dart';
import '../layout/app_responsive_builder.dart';
import 'app_bottom_nav_bar.dart';
import 'app_nav_item.dart';
import 'app_navigation_rail.dart';

/// Scaffold that picks the navigation pattern for the available width while
/// reusing the same [items] / [selectedIndex] / [onSelected]:
///
/// * mobile  -> [AppBottomNavBar]
/// * tablet  -> collapsed [AppNavigationRail]
/// * desktop -> extended [AppNavigationRail]
///
/// Uses LayoutBuilder constraints, so it adapts inside panes / previews too.
///
/// ```dart
/// AppAdaptiveScaffold(
///   items: items,
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
///   appBar: const AppHeader(title: 'Home'),
///   body: pages[index],
/// )
/// ```
class AppAdaptiveScaffold extends StatelessWidget {
  const AppAdaptiveScaffold({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.railLeading,
    this.railTrailing,
    this.showRailExtendToggle = false,
    this.backgroundColor,
    this.floatingBottomNav = false,
  });

  /// On mobile, shows the bottom bar as a rounded floating pill that content
  /// scrolls behind. The body's `MediaQuery.padding.bottom` then includes the
  /// bar's height: scroll views with their own padding should add it (see
  /// `AppNavInset`).
  final bool floatingBottomNav;

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? railLeading;
  final Widget? railTrailing;

  /// Lets users collapse/expand the rail on tablet/desktop.
  final bool showRailExtendToggle;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return AppResponsiveBuilder(
      builder: (context, size, _) {
        if (size == ScreenSize.mobile) {
          return Scaffold(
            appBar: appBar,
            backgroundColor: backgroundColor,
            floatingActionButton: floatingActionButton,
            extendBody: floatingBottomNav,
            body: body,
            bottomNavigationBar: AppBottomNavBar(
              items: items,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              floating: floatingBottomNav,
            ),
          );
        }
        return Scaffold(
          appBar: appBar,
          backgroundColor: backgroundColor,
          floatingActionButton: floatingActionButton,
          body: Row(
            children: [
              AppNavigationRail(
                items: items,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
                extended: size == ScreenSize.desktop,
                showExtendToggle: showRailExtendToggle,
                leading: railLeading,
                trailing: railTrailing,
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
