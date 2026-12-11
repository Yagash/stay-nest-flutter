import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../shared_widgets.dart';

/// Side menu of the template demo (`/demo`), with links to every demo screen.
class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  static const _sections = [
    AppNavSection(
      title: 'Main',
      items: [
        AppNavItem(
          id: 'home',
          route: DemoRoutes.dashboard,
          label: 'Dashboard',
          icon: Icons.dashboard_outlined,
        ),
        AppNavItem(
          id: 'shop',
          route: DemoRoutes.shop,
          label: 'Shop',
          icon: Icons.storefront_outlined,
        ),
        AppNavItem(
          id: 'chat',
          route: DemoRoutes.chat,
          label: 'Chat',
          icon: Icons.chat_bubble_outline,
        ),
        AppNavItem(
          id: 'profile',
          route: DemoRoutes.profile,
          label: 'Profile',
          icon: Icons.person_outline,
        ),
      ],
    ),
    AppNavSection(
      title: 'Pages',
      items: [
        AppNavItem(
          id: 'orders',
          route: DemoRoutes.orders,
          label: 'Orders',
          icon: Icons.receipt_long_outlined,
        ),
        AppNavItem(
          id: 'notifications',
          route: DemoRoutes.notifications,
          label: 'Notifications',
          icon: Icons.notifications_outlined,
          badgeCount: 4,
        ),
        AppNavItem(
          id: 'settings',
          route: AppRoutes.settings,
          label: 'Settings',
          icon: Icons.settings_outlined,
        ),
        AppNavItem(
          id: 'login',
          route: DemoRoutes.login,
          label: 'Login',
          icon: Icons.login,
        ),
        AppNavItem(
          id: 'register',
          route: DemoRoutes.register,
          label: 'Register',
          icon: Icons.person_add_alt,
        ),
      ],
    ),
    AppNavSection(
      title: 'Developer',
      items: [
        AppNavItem(
          id: 'staynest',
          route: AppRoutes.home,
          label: 'Back to StayNest',
          icon: Icons.home_outlined,
        ),
        AppNavItem(
          id: 'gallery',
          route: AppRoutes.gallery,
          label: 'Component gallery',
          icon: Icons.palette_outlined,
        ),
        AppNavItem(
          id: 'screens',
          route: AppRoutes.screens,
          label: 'All screens',
          icon: Icons.route_outlined,
        ),
      ],
    ),
  ];

  static final _flatItems = [for (final s in _sections) ...s.items];

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    // Longest matching route wins, so /chat/1 highlights "Chat".
    var selected = 0;
    var bestLength = -1;
    for (var i = 0; i < _flatItems.length; i++) {
      final route = _flatItems[i].route!;
      final matches = route == '/' ? path == '/' : path.startsWith(route);
      if (matches && route.length > bestLength) {
        selected = i;
        bestLength = route.length;
      }
    }

    return AppDrawer(
      sections: _sections,
      selectedIndex: selected,
      header: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              0,
            ),
            child: AppLogo(height: 44),
          ),
          AppDrawerHeader(
            title: 'Alex Morgan',
            subtitle: 'alex@example.com',
            avatar: AppAvatar(
              name: 'Alex Morgan',
              status: AppAvatarStatus.online,
            ),
          ),
        ],
      ),
      onSelected: (index) => context.go(_flatItems[index].route!),
    );
  }
}
