import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/router/app_routes.dart';
import 'package:state/shared_widgets.dart';

import 'test_app.dart';

void main() {
  testWidgets('bottom navigation switches tabs', (tester) async {
    await pumpAppAt(tester, DemoRoutes.dashboard);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    await tester.tap(find.text('Chat').last);
    await settle(tester);
    expect(find.text('Chats'), findsOneWidget);

    await tester.tap(find.text('Profile').last);
    await settle(tester);
    expect(find.text('Alex Morgan'), findsWidgets);
  });

  testWidgets('drawer navigates to Orders', (tester) async {
    await pumpAppAt(tester, DemoRoutes.dashboard);

    await tester.tap(find.byTooltip('Open navigation menu').first);
    await settle(tester);
    // "Orders" is also a dashboard card title, so tap the one in the drawer.
    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Orders')),
    );
    await settle(tester);

    expect(find.text('#1001'), findsOneWidget);
  });

  testWidgets('dashboard shows error state and recovers on retry', (
    tester,
  ) async {
    await pumpAppAt(tester, DemoRoutes.dashboard);
    expect(find.text('Revenue'), findsWidgets);

    await tester.tap(find.byTooltip('More'));
    await settle(tester, const Duration(milliseconds: 400));
    await tester.tap(find.text('Simulate error'));
    await settle(tester);
    expect(find.text('Could not load dashboard'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Could not load dashboard'), findsNothing);
    expect(find.text('Revenue'), findsWidgets);
  });

  testWidgets('login validates and shows a server error', (tester) async {
    await pumpAppAt(tester, DemoRoutes.login);

    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await settle(tester, const Duration(milliseconds: 300));
    expect(find.textContaining('required'), findsWidgets);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'wrong@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await settle(tester);

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('successful login goes to the dashboard', (tester) async {
    await pumpAppAt(tester, DemoRoutes.login);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await settle(tester, const Duration(milliseconds: 2000));

    expect(find.text('Welcome back, Alex'), findsOneWidget);
    AppToast.dismiss();
    await settle(tester, const Duration(milliseconds: 500));
  });

  testWidgets('register blocks Next until step 1 is valid', (tester) async {
    await pumpAppAt(tester, DemoRoutes.register);

    await tester.tap(find.text('Next'));
    await settle(tester, const Duration(milliseconds: 300));
    expect(find.textContaining('required'), findsWidgets);
    expect(find.text('Full name *'), findsOneWidget, reason: 'still on step 1');

    await tester.enterText(find.byType(TextFormField).at(0), 'Alex Morgan');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'alex@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Sup3rSecret!');
    await tester.enterText(find.byType(TextFormField).at(3), 'Sup3rSecret!');
    await tester.tap(find.text('Next'));
    await settle(tester, const Duration(milliseconds: 300));

    expect(find.text('Country *'), findsOneWidget);
  });

  testWidgets('orders paginate and filter', (tester) async {
    await pumpAppAt(tester, DemoRoutes.orders, size: const Size(1280, 1400));
    expect(find.text('#1001'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Page 2')));
    await settle(tester);
    expect(find.text('#1011'), findsOneWidget);
    expect(find.text('#1001'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Cancelled'));
    await settle(tester);
    // Every visible status badge is now "Cancelled".
    expect(find.widgetWithText(AppBadge, 'Pending'), findsNothing);
    expect(find.widgetWithText(AppBadge, 'Cancelled'), findsWidgets);
  });

  testWidgets('chat sends a message', (tester) async {
    await pumpAppAt(tester, DemoRoutes.chatConversation('1'));

    await tester.enterText(find.byType(TextFormField), 'Hello from the test');
    await tester.tap(find.byTooltip('Send'));
    await settle(tester);

    expect(find.text('Hello from the test'), findsOneWidget);
  });

  testWidgets('settings switches the whole app to dark mode', (tester) async {
    final theme = await pumpAppAt(tester, AppRoutes.settings);

    await tester.tap(find.text('Dark'));
    await settle(tester, const Duration(milliseconds: 500));

    expect(theme.mode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Settings').first)).brightness,
      Brightness.dark,
    );
  });
}
