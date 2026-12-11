import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/theme.dart';
import 'features/alerts/data/notification_repository.dart';
import 'features/alerts/state/notifications_controller.dart';
import 'features/cart/state/cart_controller.dart';
import 'features/cart/state/cart_scope.dart';
import 'features/discovery/data/discovery_repository.dart';
import 'features/discovery/state/discovery_scope.dart';
import 'features/discovery/state/saved_pgs_controller.dart';
import 'features/session/state/session_controller.dart';

/// Root widget: wires up app-wide things (theme, session, data, router).
class App extends StatefulWidget {
  const App({
    super.key,
    this.themeController,
    this.session,
    this.discoveryRepository,
    this.notificationRepository,
    this.initialLocation = AppRoutes.home,
  });

  /// Injected so tests can pass one with in-memory storage.
  final ThemeController? themeController;

  /// Injected so tests can start signed in. Defaults to signed out.
  final SessionController? session;

  /// Injected so tests can use fast or failing fakes.
  final DiscoveryRepository? discoveryRepository;
  final NotificationRepository? notificationRepository;

  /// First route to show. Signed-out users are redirected to Welcome.
  final String initialLocation;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // Created once and kept for the whole app lifetime.
  final _cart = CartController();
  final _saved = SavedPgsController();
  late final ThemeController _theme =
      widget.themeController ??
      ThemeController(storage: InMemoryThemeStorage());
  late final SessionController _session = widget.session ?? SessionController();
  late final _discovery = widget.discoveryRepository ?? DiscoveryRepository();
  late final _notifications = NotificationsController(
    repository: widget.notificationRepository,
  );
  late final _router = createRouter(
    session: _session,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _cart.dispose();
    _saved.dispose();
    _notifications.dispose();
    if (widget.themeController == null) _theme.dispose();
    if (widget.session == null) _session.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _theme,
      child: SessionScope(
        controller: _session,
        child: DiscoveryScope(
          repository: _discovery,
          child: SavedPgsScope(
            controller: _saved,
            child: NotificationsScope(
              controller: _notifications,
              child: CartScope(
                controller: _cart,
                // ListenableBuilder rebuilds MaterialApp when the theme
                // changes, which pushes the new ThemeData to every widget.
                child: ListenableBuilder(
                  listenable: _theme,
                  builder: (context, _) => MaterialApp.router(
                    title: 'StayNest',
                    debugShowCheckedModeBanner: false,
                    theme: _theme.lightTheme,
                    darkTheme: _theme.darkTheme,
                    themeMode: _theme.mode,
                    routerConfig: _router,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
