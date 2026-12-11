import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/feedback/app_snack_bar.dart';
import 'package:state/shared/widgets/feedback/app_toast.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget trigger(void Function(BuildContext) onPressed, {String label = 'go'}) {
    return Builder(
      builder: (context) =>
          TextButton(onPressed: () => onPressed(context), child: Text(label)),
    );
  }

  group('AppToast', () {
    tearDown(AppToast.dismiss);

    testWidgets('shows and auto-dismisses after duration', (tester) async {
      await tester.pumpApp(
        trigger(
          (c) => AppToast.show(
            c,
            'Hello',
            intent: AppIntent.success,
            duration: const Duration(seconds: 1),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      expect(find.byIcon(AppIntent.success.icon), findsOneWidget);
      expect(AppToast.isShowing, isTrue);

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsNothing);
      expect(AppToast.isShowing, isFalse);
    });

    testWidgets('tap dismisses', (tester) async {
      await tester.pumpApp(trigger((c) => AppToast.show(c, 'Tap me')));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tap me'));
      await tester.pumpAndSettle();
      expect(find.text('Tap me'), findsNothing);
    });

    testWidgets('new toast replaces the old one', (tester) async {
      var n = 0;
      await tester.pumpApp(
        trigger(
          (c) => AppToast.show(
            c,
            'Toast ${++n}',
            position: n.isEven ? AppToastPosition.top : AppToastPosition.bottom,
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Toast 1'), findsNothing);
      expect(find.text('Toast 2'), findsOneWidget);
    });

    testWidgets('leaves no pending timers when test ends while visible', (
      tester,
    ) async {
      await tester.pumpApp(trigger((c) => AppToast.show(c, 'Lingering')));
      await tester.tap(find.text('go'));
      await tester.pump();
      expect(find.text('Lingering'), findsOneWidget);
    });
  });

  group('showAppSnackBar', () {
    testWidgets('shows message with intent icon and action', (tester) async {
      var undone = false;
      await tester.pumpApp(
        trigger(
          (c) => showAppSnackBar(
            c,
            'Removed',
            intent: AppIntent.warning,
            actionLabel: 'Undo',
            onAction: () => undone = true,
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Removed'), findsOneWidget);
      expect(find.byIcon(AppIntent.warning.icon), findsOneWidget);
      final context = tester.element(find.text('Removed'));
      final snack = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snack.backgroundColor, context.semantic.warning);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, isTrue);
    });

    testWidgets('default snackbar has no icon', (tester) async {
      await tester.pumpApp(trigger((c) => showAppSnackBar(c, 'Plain')));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Plain'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(SnackBar), matching: find.byType(Icon)),
        findsNothing,
      );
    });
  });
}
