import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/app.dart';
import 'package:state/core/router/app_routes.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/features/session/state/session_controller.dart';

import 'test_app.dart';

/// Every StayNest screen renders without overflow on a small phone with
/// large text, in light and dark mode.
void main() {
  const routes = [
    AppRoutes.home,
    AppRoutes.search,
    '/pg/pg_1001',
    '/pg/pg_1003',
    AppRoutes.saved,
    AppRoutes.account,
    AppRoutes.notifications,
    AppRoutes.notificationPreferences,
  ];

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final route in routes) {
      testWidgets('$route at 1.5x text, ${mode.name}', (tester) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final theme = ThemeController(storage: InMemoryThemeStorage())
          ..setMode(mode);
        await tester.pumpWidget(
          App(
            themeController: theme,
            session: SessionController.signedIn(),
            initialLocation: route,
          ),
        );
        await settle(tester);

        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('welcome at 1.5x text', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(App(initialLocation: AppRoutes.welcome));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
