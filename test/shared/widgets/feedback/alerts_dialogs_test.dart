import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/alerts/app_alert.dart';
import 'package:state/shared/widgets/dialogs/app_alert_dialog.dart';
import 'package:state/shared/widgets/dialogs/app_confirm_dialog.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppAlert', () {
    testWidgets('renders title, message and intent icon', (tester) async {
      await tester.pumpApp(
        const AppAlert(
          intent: AppIntent.success,
          title: 'Done',
          message: 'All good',
        ),
      );
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('All good'), findsOneWidget);
      expect(find.byIcon(AppIntent.success.icon), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('dismiss and action callbacks fire', (tester) async {
      var dismissed = false;
      var acted = false;
      await tester.pumpApp(
        AppAlert(
          message: 'Msg',
          actionLabel: 'Retry',
          onAction: () => acted = true,
          onDismiss: () => dismissed = true,
        ),
      );
      await tester.tap(find.text('Retry'));
      await tester.tap(find.byTooltip('Dismiss'));
      expect(acted, isTrue);
      expect(dismissed, isTrue);
    });

    testWidgets('icon override and color override apply', (tester) async {
      await tester.pumpApp(
        const AppAlert(
          message: 'Msg',
          icon: Icons.star,
          accentColor: Colors.transparent,
        ),
      );
      final icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.color, Colors.transparent);
    });

    testWidgets('does not overflow at textScaler 1.5', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.5),
            ),
            child: Scaffold(
              body: AppAlert(
                title: 'A fairly long title for the alert',
                message: 'A long message ' * 6,
                actionLabel: 'Action',
                onAction: () {},
                onDismiss: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('AppAlertDialog', () {
    testWidgets('showAppAlertDialog shows intent icon and closes', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppAlertDialog(
              context,
              title: 'Saved',
              message: 'Changes saved',
              intent: AppIntent.success,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      expect(find.byIcon(AppIntent.success.icon), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('no icon without intent', (tester) async {
      await tester.pumpApp(const AppAlertDialog(title: 'T', message: 'M'));
      expect(find.byType(Icon), findsNothing);
    });
  });

  group('showAppConfirmDialog', () {
    Future<bool? Function()> setup(
      WidgetTester tester, {
      bool destructive = false,
    }) async {
      bool? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showAppConfirmDialog(
                context,
                title: 'Delete?',
                message: 'Sure?',
                confirmLabel: 'Yes',
                cancelLabel: 'No',
                isDestructive: destructive,
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      return () => result;
    }

    testWidgets('returns true on confirm', (tester) async {
      final read = await setup(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      expect(read(), isTrue);
    });

    testWidgets('returns false on cancel', (tester) async {
      final read = await setup(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(read(), isFalse);
    });

    testWidgets('returns false when barrier dismissed', (tester) async {
      final read = await setup(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Delete?'), findsNothing);
      expect(read(), isFalse);
    });

    testWidgets('destructive uses colorScheme.error', (tester) async {
      await tester.pumpApp(
        const AppConfirmDialog(title: 'T', message: 'M', isDestructive: true),
      );
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      final context = tester.element(find.byType(FilledButton));
      expect(
        button.style?.backgroundColor?.resolve({}),
        Theme.of(context).colorScheme.error,
      );
    });
  });
}
