import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/navigation_section.dart';
import 'package:state/shared/widgets/drawers/app_drawer.dart';
import 'package:state/shared/widgets/navigation/app_adaptive_scaffold.dart';
import 'package:state/shared/widgets/navigation/app_bottom_nav_bar.dart';

import '../../../helpers/pump_app.dart';

void main() {
  void setView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final brightness in Brightness.values) {
    testWidgets('gallery section renders in ${brightness.name} theme', (
      tester,
    ) async {
      setView(tester, const Size(1200, 4000));
      await tester.pumpApp(
        const SingleChildScrollView(child: NavigationGallerySection()),
        brightness: brightness,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Header (AppHeader)'), findsOneWidget);
    });
  }

  testWidgets('gallery renders at phone width with large text', (tester) async {
    setView(tester, const Size(400, 4000));
    await tester.pumpApp(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: const SingleChildScrollView(child: NavigationGallerySection()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('selection is shared between bottom bar and drawer', (
    tester,
  ) async {
    setView(tester, const Size(1200, 4000));
    await tester.pumpApp(
      const SingleChildScrollView(child: NavigationGallerySection()),
    );
    expect(find.text('Selected: Home (/home)'), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(AppBottomNavBar).first,
            matching: find.text('Stats'),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Selected: Stats (/stats)'), findsOneWidget);
    final drawer = tester.widget<AppDrawer>(find.byType(AppDrawer).first);
    expect(drawer.selectedIndex, 2);
    final adaptive = tester.widget<AppAdaptiveScaffold>(
      find.byType(AppAdaptiveScaffold),
    );
    expect(adaptive.selectedIndex, 2);
  });
}
