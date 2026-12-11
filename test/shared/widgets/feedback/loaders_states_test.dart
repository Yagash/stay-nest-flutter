import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/feedback/app_empty_state.dart';
import 'package:state/shared/widgets/feedback/app_error_state.dart';
import 'package:state/shared/widgets/loaders/app_loader.dart';
import 'package:state/shared/widgets/loaders/app_skeleton.dart';
import 'package:state/shared/widgets/overlays/app_tooltip.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppLoader', () {
    testWidgets('sizes map to diameters', (tester) async {
      for (final size in AppLoaderSize.values) {
        await tester.pumpApp(Center(child: AppLoader(size: size)));
        expect(
          tester.getSize(find.byType(CircularProgressIndicator)),
          Size.square(size.diameter),
        );
      }
    });

    testWidgets('message and color override', (tester) async {
      await tester.pumpApp(
        const AppLoader(message: 'Loading data', color: Colors.transparent),
      );
      expect(find.text('Loading data'), findsOneWidget);
      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.color, Colors.transparent);
      expect(indicator.semanticsLabel, 'Loading data');
    });
  });

  group('AppSkeleton', () {
    testWidgets('renders shapes and composites', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            AppSkeleton.line(),
            AppSkeleton.rect(height: 40),
            AppSkeleton.circle(size: 40),
            AppSkeleton.listTile(),
            AppSkeleton.paragraph(),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(AppSkeleton), findsNWidgets(5));
      expect(find.byType(ShaderMask), findsNWidgets(5));
      expect(
        tester.getSize(find.byType(AppSkeleton).at(2)),
        const Size(40, 40),
      );
    });

    testWidgets('isLoading switches between skeleton and child', (
      tester,
    ) async {
      Widget build(bool loading) => AppSkeleton.listTile(
        isLoading: loading,
        child: const Text('Real content'),
      );
      await tester.pumpApp(build(true));
      expect(find.text('Real content'), findsNothing);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);

      await tester.pumpApp(build(false));
      await tester.pumpAndSettle();
      expect(find.text('Real content'), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('no shimmer when animations are disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: AppSkeleton.paragraph()),
          ),
        ),
      );
      expect(find.byType(ShaderMask), findsNothing);
      // Settles because nothing is animating.
      await tester.pumpAndSettle();
    });
  });

  group('AppEmptyState / AppErrorState', () {
    testWidgets('empty state action fires', (tester) async {
      var tapped = false;
      await tester.pumpApp(
        AppEmptyState(
          title: 'Nothing',
          message: 'Empty list',
          actionLabel: 'Add',
          onAction: () => tapped = true,
        ),
      );
      expect(find.text('Nothing'), findsOneWidget);
      expect(find.text('Empty list'), findsOneWidget);
      await tester.tap(find.text('Add'));
      expect(tapped, isTrue);
    });

    testWidgets('error state retry and hidden button without callback', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpApp(
        AppErrorState(
          message: 'Failed',
          retryLabel: 'Retry now',
          onRetry: () => retries++,
        ),
      );
      expect(find.text('Something went wrong'), findsOneWidget);
      await tester.tap(find.text('Retry now'));
      expect(retries, 1);

      await tester.pumpApp(const AppErrorState(message: 'Failed'));
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  group('AppTooltip', () {
    testWidgets('shows message on long press', (tester) async {
      await tester.pumpApp(
        const Center(
          child: AppTooltip(message: 'Helpful tip', child: Icon(Icons.info)),
        ),
      );
      await tester.longPress(find.byIcon(Icons.info));
      await tester.pumpAndSettle();
      expect(find.text('Helpful tip'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    });

    testWidgets('supports rich message and preferBelow', (tester) async {
      await tester.pumpApp(
        const Center(
          child: AppTooltip(
            message: 'fallback',
            richMessage: TextSpan(text: 'Rich tip'),
            preferBelow: false,
            child: Icon(Icons.info),
          ),
        ),
      );
      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, isNull);
      expect(tooltip.preferBelow, isFalse);
      expect(tooltip.richMessage?.toPlainText(), 'Rich tip');
    });
  });
}
