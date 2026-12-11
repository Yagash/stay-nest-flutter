import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/basic_section.dart';
import 'package:state/shared/widgets/basic/app_image_viewer.dart';
import 'package:state/shared/widgets/buttons/app_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  void bigView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final brightness in Brightness.values) {
    testWidgets('BasicGallerySection renders in ${brightness.name}', (
      tester,
    ) async {
      bigView(tester);
      await tester.pumpApp(
        const SingleChildScrollView(child: BasicGallerySection()),
        brightness: brightness,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(find.text('Buttons'), findsOneWidget);
      expect(find.byType(AppButton), findsWidgets);
    });
  }

  testWidgets('no overflow on phone width at text scale 1.5', (tester) async {
    tester.view.physicalSize = const Size(400, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(400, 6000),
          textScaler: TextScaler.linear(1.5),
        ),
        child: SingleChildScrollView(child: BasicGallerySection()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('gallery interactions work', (tester) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: BasicGallerySection()),
    );
    await tester.pump();

    // Clickable card counter.
    await tester.tap(find.text('Open details'));
    await tester.pump();
    expect(find.text('Clicked 1 times'), findsOneWidget);

    // Loading toggle.
    await tester.tap(find.text('Show loading state'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    // Image viewer opens on thumbnail tap.
    await tester.ensureVisible(find.bySemanticsLabel('Open image 1'));
    await tester.tap(find.bySemanticsLabel('Open image 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppImageViewer), findsOneWidget);
    expect(find.text('1 / 4'), findsOneWidget);
  });
}
