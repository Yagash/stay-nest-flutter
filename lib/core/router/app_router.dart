import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/alerts/presentation/inbox_screen.dart';
import '../../features/alerts/presentation/notification_preferences_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/chat/presentation/chat_conversation_screen.dart';
import '../../features/chat/presentation/chat_inbox_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/discovery/data/pg_models.dart';
import '../../features/discovery/presentation/home_screen.dart';
import '../../features/discovery/presentation/pg_detail_screen.dart';
import '../../features/discovery/presentation/saved_screen.dart';
import '../../features/discovery/presentation/search_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/product_list_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/screens_index/screens_index_screen.dart';
import '../../features/session/presentation/welcome_screen.dart';
import '../../features/session/state/session_controller.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/shell/customer_shell.dart';
import '../../screens/component_gallery_screen.dart';
import '../../shared_widgets.dart';
import 'app_routes.dart';

/// Paths that need a signed-in customer. Developer tools, settings and the
/// template demo stay open so they can be reached from anywhere.
bool _requiresSignIn(String path) =>
    path == AppRoutes.home ||
    path.startsWith(AppRoutes.search) ||
    path.startsWith(AppRoutes.saved) ||
    path.startsWith(AppRoutes.account) ||
    path.startsWith('/pg/') ||
    path.startsWith(AppRoutes.notifications);

/// Route table for the whole app.
///
/// * StayNest's 4 main tabs live in a [StatefulShellRoute] ([CustomerShell]).
///   Each tab keeps its own history.
/// * PG details, notifications and settings open full screen.
/// * Signed-out users are sent to [AppRoutes.welcome]; after signing in they
///   continue to Home.
/// * The original template demo lives under `/demo` with its own shell.
GoRouter createRouter({
  required SessionController session,
  String initialLocation = AppRoutes.home,
}) {
  // Created per router so every test gets a fresh key.
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      if (!session.isSignedIn && _requiresSignIn(path)) {
        return AppRoutes.welcome;
      }
      if (session.isSignedIn && path == AppRoutes.welcome) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            CustomerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) {
                  final params = state.uri.queryParameters;
                  return SearchScreen(
                    // New URL params → fresh search state.
                    key: ValueKey(state.uri.toString()),
                    initialText: params['q'],
                    initialCategory: PgCategory.fromName(params['category']),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.saved,
                builder: (context, state) => const SavedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.pgDetailPattern,
        builder: (context, state) =>
            PgDetailScreen(pgId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const InboxScreen(),
        routes: [
          GoRoute(
            path: 'preferences',
            builder: (context, state) => const NotificationPreferencesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.gallery,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
      GoRoute(
        path: AppRoutes.screens,
        builder: (context, state) => const ScreensIndexScreen(),
      ),
      ..._demoRoutes(rootNavigatorKey),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: const AppHeader(title: 'Page not found'),
      body: AppErrorState(
        title: 'Page not found',
        message: 'There is no page at ${state.uri}',
        icon: Icons.explore_off_outlined,
        retryLabel: 'Go to home',
        onRetry: () => context.go(AppRoutes.home),
      ),
    ),
  );
}

/// The original starter-template demo, kept for reference under `/demo`.
List<RouteBase> _demoRoutes(GlobalKey<NavigatorState> rootNavigatorKey) => [
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        AppShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: DemoRoutes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: DemoRoutes.shop,
            builder: (context, state) => const ProductListScreen(),
            routes: [
              GoRoute(
                // Relative to /demo/shop -> /demo/shop/products/:id
                path: 'products/:id',
                builder: (context, state) =>
                    ProductDetailScreen(productId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: DemoRoutes.chat,
            builder: (context, state) => const ChatInboxScreen(),
            routes: [
              GoRoute(
                path: ':id',
                // Opens above the bottom bar, like most chat apps.
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => ChatConversationScreen(
                  conversationId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: DemoRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: DemoRoutes.cart,
    builder: (context, state) => const CartScreen(),
  ),
  GoRoute(
    path: DemoRoutes.orders,
    builder: (context, state) => const OrdersScreen(),
  ),
  GoRoute(
    path: DemoRoutes.notifications,
    builder: (context, state) => const NotificationsScreen(),
  ),
  GoRoute(
    path: DemoRoutes.login,
    builder: (context, state) => const LoginScreen(),
  ),
  GoRoute(
    path: DemoRoutes.register,
    builder: (context, state) => const RegisterScreen(),
  ),
];
