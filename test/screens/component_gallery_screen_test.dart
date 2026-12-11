import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/app.dart';
import 'package:state/core/router/app_routes.dart';
import 'package:state/shared_widgets.dart';

void main() {
  Future<ThemeController> openGallery(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final theme = ThemeController(storage: InMemoryThemeStorage());
    await tester.pumpWidget(
      App(themeController: theme, initialLocation: DemoRoutes.shop),
    );
    await tester.tap(find.byTooltip('Component gallery'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Component Gallery'), findsOneWidget);
    return theme;
  }

  testWidgets('every gallery tab renders without errors', (tester) async {
    await openGallery(tester);

    for (final tab in [
      'Feedback',
      'Basic UI',
      'Charts & data',
      'Chat',
      'Forms',
      'Navigation',
      'Theme',
    ]) {
      await tester.tap(find.widgetWithText(Tab, tab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull, reason: 'tab $tab');
    }
  });

  testWidgets('library components use the logo navy', (tester) async {
    await openGallery(tester);
    final ctx = tester.element(find.widgetWithText(AppButton, 'Primary').first);
    expect(Theme.of(ctx).colorScheme.primary, AppColors.brandNavy);
  });

  testWidgets('theme mode toggle switches to dark', (tester) async {
    final theme = await openGallery(tester);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(theme.mode, ThemeMode.dark);
    final ctx = tester.element(find.text('Component Gallery'));
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });
}
