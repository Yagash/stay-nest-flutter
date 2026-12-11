import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:state/core/router/app_routes.dart';
import 'package:state/features/discovery/presentation/widgets/pg_card.dart';
import 'package:state/shared_widgets.dart';

import 'test_app.dart';

void main() {
  testWidgets('signed-out user is sent to Welcome and signs in with Google', (
    tester,
  ) async {
    await pumpAppAt(tester, AppRoutes.saved, signedIn: false);
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.tap(find.text('Continue with Google'));
    await settle(tester, const Duration(milliseconds: 1800));

    expect(find.text('Hi Aarav 👋'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets('login shows phone / WhatsApp OTP as coming soon', (
    tester,
  ) async {
    await pumpAppAt(tester, AppRoutes.welcome, signedIn: false);
    expect(find.text('Find Your Perfect PG, Seamlessly'), findsWidgets);
    expect(find.text('or continue with'), findsOneWidget);

    await tester.tap(find.text('Continue with Phone / WhatsApp OTP'));
    await settle(tester, const Duration(milliseconds: 400));
    expect(
      find.text('Phone / WhatsApp OTP sign-in is coming soon.'),
      findsOneWidget,
    );

    // Still on the login screen.
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('home category shortcut opens Search pre-filtered', (
    tester,
  ) async {
    await pumpAppAt(tester, AppRoutes.home);

    // The category tile comes before any PG card's 'Women' badge.
    await tester.tap(find.text('Women').first);
    await settle(tester);

    expect(find.text('Find a PG'), findsOneWidget);
    expect(find.text('Lotus Ladies Hostel'), findsWidgets);
    expect(find.text('Nest Residency Koramangala'), findsNothing);
  });

  testWidgets('search narrows results by text', (tester) async {
    await pumpAppAt(tester, AppRoutes.search);
    expect(find.byType(PgCard), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'Gachibowli');
    await settle(tester);

    expect(find.text('1 PG found'), findsOneWidget);
    expect(find.text('Cyber Nest Gachibowli'), findsOneWidget);
  });

  testWidgets('search shows an empty state with no matches', (tester) async {
    await pumpAppAt(tester, AppRoutes.searchWith(text: 'Atlantis'));
    expect(find.text('No PGs match'), findsOneWidget);
  });

  testWidgets('PG detail shows rooms and beds; saving adds it to Saved', (
    tester,
  ) async {
    await pumpAppAt(tester, AppRoutes.pgDetail('pg_1003'));
    expect(find.text('Habitat Co-living Whitefield'), findsWidgets);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('About this PG'),
      200,
      scrollable: scrollable,
    );

    await tester.tap(find.text('Rooms'));
    await settle(tester, const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(
      find.text('Room 301'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Rented as a whole room'), findsWidgets);

    // Room sheet with per-room pricing.
    await tester.tap(find.text('Room 301'));
    await settle(tester, const Duration(milliseconds: 600));
    expect(find.text('Monthly rent (whole room)'), findsOneWidget);
    expect(find.text('₹26,000'), findsOneWidget);
    Navigator.of(tester.element(find.text('Monthly rent (whole room)'))).pop();
    await settle(tester, const Duration(milliseconds: 600));

    await tester.tap(find.text('Get updates'));
    await settle(tester, const Duration(milliseconds: 400));
    expect(find.text('Getting updates'), findsOneWidget);
    AppToast.dismiss();
    await settle(tester, const Duration(milliseconds: 400));

    // Opened directly (no back stack), so navigate to the Saved tab.
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go(AppRoutes.saved);
    await settle(tester);
    expect(find.text('Habitat Co-living Whitefield'), findsOneWidget);
  });

  testWidgets('unknown PG id shows "not available"', (tester) async {
    await pumpAppAt(tester, AppRoutes.pgDetail('pg_9001')); // pending PG
    expect(find.text('This PG is not available'), findsOneWidget);
  });

  testWidgets('notifications: open marks read, mark all read', (tester) async {
    await pumpAppAt(tester, AppRoutes.notifications);
    expect(find.text('Beds opened up at Lotus Ladies Hostel'), findsOneWidget);

    await tester.tap(find.text('Unread'));
    await settle(tester, const Duration(milliseconds: 300));
    expect(find.text('New sign-in to your account'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark all as read'));
    await settle(tester);
    expect(find.text('You\'re all caught up'), findsOneWidget);
  });

  testWidgets('security notifications cannot be turned off', (tester) async {
    await pumpAppAt(tester, AppRoutes.notificationPreferences);

    // Shown as a locked "Always on" row, not a switch.
    expect(find.widgetWithText(AppSwitch, 'Account & security'), findsNothing);
    expect(find.text('Always on'), findsOneWidget);

    final reminders = find.widgetWithText(AppSwitch, 'Reminders');
    expect(tester.widget<AppSwitch>(reminders).value, isFalse);
    await tester.tap(reminders);
    await settle(tester, const Duration(milliseconds: 600));
    expect(tester.widget<AppSwitch>(reminders).value, isTrue);
  });

  testWidgets('sign out returns to Welcome', (tester) async {
    await pumpAppAt(tester, AppRoutes.account);

    final signOut = find.widgetWithText(AppButton, 'Sign out');
    await tester.scrollUntilVisible(
      signOut,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Content scrolls behind the floating nav bar: bring it fully clear.
    await tester.ensureVisible(signOut);
    await settle(tester, const Duration(milliseconds: 300));
    await tester.tap(signOut);
    await settle(tester, const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await settle(tester);

    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
