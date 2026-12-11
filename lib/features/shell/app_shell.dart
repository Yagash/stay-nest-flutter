import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared_widgets.dart';
import '../cart/state/cart_scope.dart';

/// Wraps the 4 main tabs. AppAdaptiveScaffold picks the layout by width:
/// bottom bar on phones, rail on tablets, extended rail on desktop.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final cartCount = CartScope.watch(context).itemCount;

    return AppAdaptiveScaffold(
      items: [
        const AppNavItem(
          id: 'dashboard',
          label: 'Home',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
        ),
        AppNavItem(
          id: 'shop',
          label: 'Shop',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront,
          badgeCount: cartCount,
        ),
        const AppNavItem(
          id: 'chat',
          label: 'Chat',
          icon: Icons.chat_bubble_outline,
          selectedIcon: Icons.chat_bubble,
          badgeCount: 3,
        ),
        const AppNavItem(
          id: 'profile',
          label: 'Profile',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      selectedIndex: navigationShell.currentIndex,
      // Tapping the current tab again returns to that tab's first page.
      onSelected: (index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      ),
      body: navigationShell,
    );
  }
}
