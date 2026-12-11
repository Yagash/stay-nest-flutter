import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/progress/progress.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppLinearProgress', () {
    testWidgets('determinate shows label and percentage', (tester) async {
      await tester.pumpApp(
        const AppLinearProgress(
          value: 0.42,
          label: 'Uploading',
          showPercentage: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Uploading'), findsOneWidget);
      expect(find.text('42%'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.42, 0.001));
    });

    testWidgets('indeterminate has null value and no percentage', (
      tester,
    ) async {
      await tester.pumpApp(const AppLinearProgress(showPercentage: true));
      await tester.pump(const Duration(milliseconds: 100));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, isNull);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('intent and overrides set colors', (tester) async {
      late BuildContext ctx;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            ctx = context;
            return const Column(
              children: [
                AppLinearProgress(value: 0.5, intent: AppIntent.success),
                AppLinearProgress(
                  value: 0.5,
                  color: Color(0xFF00FF00),
                  thickness: 12,
                ),
              ],
            );
          },
        ),
      );
      final bars = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .toList();
      expect(bars[0].color, ctx.semantic.success);
      expect(bars[1].color, const Color(0xFF00FF00));
      expect(bars[1].minHeight, 12);
    });

    test('formatProgressPercent clamps', () {
      expect(formatProgressPercent(0.256), '26%');
      expect(formatProgressPercent(1.5), '100%');
      expect(formatProgressPercent(-1), '0%');
    });
  });

  group('AppCircularProgress', () {
    testWidgets('shows percentage in the center and label', (tester) async {
      await tester.pumpApp(
        const AppCircularProgress(
          value: 0.7,
          size: AppProgressSize.large,
          showPercentage: true,
          label: 'Storage',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('70%'), findsOneWidget);
      expect(find.text('Storage'), findsOneWidget);
      expect(
        tester.getSize(find.byType(CircularProgressIndicator)),
        const Size.square(AppSpacing.xxxl * 2),
      );
    });

    testWidgets('indeterminate spinner', (tester) async {
      await tester.pumpApp(
        const AppCircularProgress(showPercentage: true, dimension: 40),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final c = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(c.value, isNull);
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('AppStepProgress', () {
    const steps = [
      AppStep(title: 'Cart'),
      AppStep(title: 'Shipping', subtitle: 'Address'),
      AppStep(title: 'Payment'),
    ];

    testWidgets('completed steps show a check, current is announced', (
      tester,
    ) async {
      await tester.pumpApp(const AppStepProgress(steps: steps, currentStep: 1));
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Step 2 of 3: Shipping, current step'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Step 1 of 3: Cart, completed'),
        findsOneWidget,
      );
    });

    testWidgets('error steps and tap callback', (tester) async {
      final tapped = <int>[];
      await tester.pumpApp(
        AppStepProgress(
          steps: steps,
          currentStep: 2,
          errorSteps: const {1},
          onStepTapped: tapped.add,
        ),
      );
      expect(find.byIcon(Icons.priority_high), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.tap(find.text('Cart'));
      await tester.tap(find.text('Payment'));
      expect(tapped, [0, 2]);
    });

    testWidgets('vertical layout renders all steps', (tester) async {
      await tester.pumpApp(
        const AppStepProgress(
          steps: steps,
          currentStep: 0,
          axis: Axis.vertical,
        ),
      );
      expect(find.text('Address'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('horizontal does not overflow on narrow widths', (
      tester,
    ) async {
      await tester.pumpApp(
        Center(
          child: SizedBox(
            width: 240,
            child: AppStepProgress(
              currentStep: 2,
              steps: [for (var i = 0; i < 8; i++) AppStep(title: 'Step $i')],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
