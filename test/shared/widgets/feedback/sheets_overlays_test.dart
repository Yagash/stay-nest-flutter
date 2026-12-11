import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/feedback_section.dart';
import 'package:state/shared/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:state/shared/widgets/overlays/app_loading_overlay.dart';
import 'package:state/shared/widgets/overlays/app_modal_overlay.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('showAppBottomSheet', () {
    testWidgets('shows title/body/actions and returns popped value', (
      tester,
    ) async {
      String? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showAppBottomSheet<String>(
                context,
                title: 'Sheet title',
                child: const Text('Sheet body'),
                actions: [
                  Builder(
                    builder: (ctx) => FilledButton(
                      onPressed: () => Navigator.of(ctx).pop('applied'),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet title'), findsOneWidget);
      expect(find.text('Sheet body'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, 'applied');
    });

    testWidgets('action sheet returns chosen value or null on cancel', (
      tester,
    ) async {
      final results = <String?>[];
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              results.add(
                await showAppActionSheet<String>(
                  context,
                  title: 'Pick',
                  actions: const [
                    AppBottomSheetAction(label: 'Copy', value: 'copy'),
                    AppBottomSheetAction(
                      label: 'Delete',
                      value: 'delete',
                      isDestructive: true,
                    ),
                  ],
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final deleteTile = tester.widget<ListTile>(
        find.ancestor(of: find.text('Delete'), matching: find.byType(ListTile)),
      );
      expect(deleteTile.textColor, isNotNull);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(results, ['delete', null]);
    });
  });

  group('AppModalOverlay', () {
    testWidgets('shows content and returns popped value', (tester) async {
      int? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await AppModalOverlay.show<int>(
                context,
                builder: (ctx) => TextButton(
                  onPressed: () => Navigator.of(ctx).pop(42),
                  child: const Text('choose'),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AppModalOverlay), findsOneWidget);
      await tester.tap(find.text('choose'));
      await tester.pumpAndSettle();
      expect(result, 42);
      expect(find.byType(AppModalOverlay), findsNothing);
    });

    testWidgets('barrier dismiss returns null; can be disabled', (
      tester,
    ) async {
      var completed = false;
      int? result = -1;
      await tester.pumpApp(
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(
                onPressed: () async {
                  result = await AppModalOverlay.show<int>(
                    context,
                    builder: (_) => const Text('modal'),
                  );
                  completed = true;
                },
                child: const Text('open'),
              ),
              TextButton(
                onPressed: () => AppModalOverlay.show<int>(
                  context,
                  barrierDismissible: false,
                  builder: (_) => const Text('sticky'),
                ),
                child: const Text('sticky open'),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(result, isNull);

      await tester.tap(find.text('sticky open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.text('sticky'), findsOneWidget);
    });
  });

  group('AppLoadingOverlay', () {
    testWidgets('wrapper blocks input while loading', (tester) async {
      var taps = 0;
      Widget build(bool loading) => AppLoadingOverlay(
        isLoading: loading,
        message: 'Saving',
        child: Center(
          child: TextButton(onPressed: () => taps++, child: const Text('tap')),
        ),
      );
      await tester.pumpApp(build(true));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Saving'), findsOneWidget);
      await tester.tap(find.text('tap'), warnIfMissed: false);
      expect(taps, 0);

      await tester.pumpApp(build(false));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Saving'), findsNothing);
      await tester.tap(find.text('tap'));
      expect(taps, 1);
    });

    testWidgets('imperative show/hide', (tester) async {
      late BuildContext ctx;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      );
      final handle = AppLoadingOverlay.show(ctx, message: 'Working');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Working'), findsOneWidget);
      expect(handle.isVisible, isTrue);
      handle.hide();
      handle.hide();
      await tester.pump();
      expect(find.text('Working'), findsNothing);
      expect(handle.isVisible, isFalse);
    });

    testWidgets('runWithLoading hides after future completes', (tester) async {
      late BuildContext ctx;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
      );
      final future = AppLoadingOverlay.runWithLoading<int>(
        ctx,
        () => Future.delayed(const Duration(seconds: 1), () => 7),
        message: 'Running',
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Running'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(await future, 7);
      await tester.pump();
      expect(find.text('Running'), findsNothing);
    });
  });

  group('FeedbackGallerySection', () {
    for (final brightness in Brightness.values) {
      testWidgets('renders without exceptions ($brightness)', (tester) async {
        tester.view.physicalSize = const Size(1200, 4000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpApp(
          const SingleChildScrollView(child: FeedbackGallerySection()),
          brightness: brightness,
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        expect(find.text('Alerts'), findsOneWidget);
      });
    }

    testWidgets('no overflow at phone width with textScaler 1.5', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: const SingleChildScrollView(child: FeedbackGallerySection()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('alert dismiss, simulate loading and full-screen overlay', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpApp(
        const SingleChildScrollView(child: FeedbackGallerySection()),
      );
      expect(find.text('This is an info alert message.'), findsOneWidget);
      await tester.tap(find.byTooltip('Dismiss').first);
      await tester.pump();
      expect(find.text('This is an info alert message.'), findsNothing);

      await tester.ensureVisible(find.text('Simulate loading'));
      await tester.tap(find.text('Simulate loading'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Saving…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Saving…'), findsNothing);

      await tester.ensureVisible(find.text('Simulate full-screen loading'));
      await tester.tap(find.text('Simulate full-screen loading'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Please wait…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.text('Please wait…'), findsNothing);
    });
  });
}
