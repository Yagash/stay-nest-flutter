import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/data_viz_section.dart';
import 'package:state/shared/widgets/pagination/app_pagination.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('DataVizGallerySection renders in ${brightness.name} theme', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        const SingleChildScrollView(child: DataVizGallerySection()),
        brightness: brightness,
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      expect(find.byType(AppPagination), findsWidgets);
      expect(find.text('User #1'), findsOneWidget);
    });
  }

  testWidgets('API-driven pagination loads the next page', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const SingleChildScrollView(child: DataVizGallerySection()),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Showing 1–5 of 137'), findsOneWidget);

    final apiPager = find.byType(AppPagination).at(1);
    final next = find.descendant(
      of: apiPager,
      matching: find.byTooltip('Next page'),
    );
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pump();
    expect(find.bySemanticsLabel('Loading users'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('User #6'), findsOneWidget);
    expect(find.text('Showing 6–10 of 137'), findsOneWidget);
  });

  testWidgets('local pagination and step demo interactions', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      const SingleChildScrollView(child: DataVizGallerySection()),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Showing 1–10 of 95'), findsOneWidget);

    final localPager = find.byType(AppPagination).first;
    final last = find.descendant(
      of: localPager,
      matching: find.byTooltip('Last page'),
    );
    await tester.ensureVisible(last);
    await tester.tap(last);
    await tester.pump();
    expect(find.text('Item 95'), findsOneWidget);
    expect(find.text('Showing 91–95 of 95'), findsOneWidget);

    final nextStep = find.widgetWithText(FilledButton, 'Next');
    await tester.ensureVisible(nextStep);
    await tester.tap(nextStep);
    await tester.pump();
    expect(
      find.bySemanticsLabel(RegExp(r'Step 3 of 4: Payment, current step')),
      findsWidgets,
    );
    await tester.pump(const Duration(milliseconds: 700));
  });

  testWidgets('no overflow on a phone width at text scale 1.5', (tester) async {
    tester.view.physicalSize = const Size(390, 12000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpApp(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: const SingleChildScrollView(child: DataVizGallerySection()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  });
}
