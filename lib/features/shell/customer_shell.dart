import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared_widgets.dart';
import '../alerts/state/notifications_controller.dart';
import '../discovery/state/saved_pgs_controller.dart';

/// StayNest's 4 main tabs. Bottom bar on phones, rail on wider screens.
class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final saved = SavedPgsScope.watch(context).count;
    final unread = NotificationsScope.watch(context).unreadCount;

    return AppAdaptiveScaffold(
      items: [
        const AppNavItem(
          id: 'home',
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
        ),
        const AppNavItem(
          id: 'search',
          label: 'Search',
          icon: Icons.search_outlined,
          selectedIcon: Icons.search,
        ),
        AppNavItem(
          id: 'saved',
          label: 'Saved',
          icon: Icons.favorite_border,
          selectedIcon: Icons.favorite,
          badgeCount: saved,
        ),
        AppNavItem(
          id: 'account',
          label: 'Account',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          badgeCount: unread,
        ),
      ],
      railLeading: const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: AppLogo(variant: AppLogoVariant.mark, height: 40),
      ),
      floatingBottomNav: true,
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
