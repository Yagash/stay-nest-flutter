import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/features/screens_index/screens_index_screen.dart';
import 'package:state/shared_widgets.dart';

import 'test_app.dart';

/// Text that proves the right screen opened, keyed by route.
const _expectedText = {
  // StayNest
  '/welcome': 'Hi Aarav 👋', // signed in → redirected to Home
  '/': 'Hi Aarav 👋',
  '/search': 'Find a PG',
  '/pg/pg_1001': 'Nest Residency Koramangala',
  '/saved': 'No saved PGs yet',
  '/account': 'Aarav Kumar',
  '/notifications': 'Notifications',
  '/notifications/preferences': 'Notification settings',
  // Template demo
  '/demo': 'Dashboard',
  '/demo/shop': 'Products',
  '/demo/shop/products/2': 'Mechanical Keyboard',
  '/demo/cart': 'Your cart',
  '/demo/chat': 'Chats',
  '/demo/chat/1': 'Priya Sharma',
  '/demo/profile': 'Alex Morgan',
  '/demo/orders': 'Orders',
  '/demo/notifications': 'Notifications',
  '/settings': 'Settings',
  '/demo/login': 'Welcome back',
  '/demo/register': 'Create account',
  '/gallery': 'Component Gallery',
  '/this-page-does-not-exist': 'Page not found',
};

void main() {
  test('every screen in the directory has an expectation', () {
    expect(
      screenEntries.map((e) => e.route).toSet(),
      _expectedText.keys.toSet(),
    );
  });

  for (final entry in screenEntries) {
    for (final (label, size) in [
      ('phone', phoneSize),
      ('desktop', const Size(1280, 900)),
    ]) {
      testWidgets('${entry.route} opens on $label (${entry.title})', (
        tester,
      ) async {
        await pumpAppAt(tester, entry.route, size: size);

        expect(tester.takeException(), isNull);
        expect(find.text(_expectedText[entry.route]!), findsWidgets);
      });
    }
  }

  for (final entry in screenEntries) {
    testWidgets('screen directory opens ${entry.route} when tapped', (
      tester,
    ) async {
      await pumpAppAt(tester, '/screens');

      final card = find.widgetWithText(AppCard, entry.title);
      await tester.scrollUntilVisible(
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(card);
      await tester.pump();
      await tester.tap(card);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(_expectedText[entry.route]!), findsWidgets);
    });
  }
}
