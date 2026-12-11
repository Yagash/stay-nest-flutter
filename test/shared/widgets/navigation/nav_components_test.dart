import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/drawers/app_drawer.dart';
import 'package:state/shared/widgets/drawers/app_drawer_header.dart';
import 'package:state/shared/widgets/navigation/app_adaptive_scaffold.dart';
import 'package:state/shared/widgets/navigation/app_bottom_nav_bar.dart';
import 'package:state/shared/widgets/navigation/app_nav_item.dart';
import 'package:state/shared/widgets/navigation/app_navigation_rail.dart';

import '../../../helpers/pump_app.dart';

const items = [
  AppNavItem(id: 'home', label: 'Home', icon: Icons.home_outlined),
  AppNavItem(id: 'inbox', label: 'Inbox', icon: Icons.inbox, badgeCount: 4),
  AppNavItem(id: 'settings', label: 'Settings', icon: Icons.settings),
];

void main() {
  group('AppNavIcon', () {
    testWidgets('shows badge only for positive counts', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            AppNavIcon(icon: Icons.inbox, badgeCount: 7),
            AppNavIcon(icon: Icons.home, badgeCount: 0),
          ],
        ),
      );
      expect(find.byType(Badge), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
    });
  });

  group('AppBottomNavBar', () {
    testWidgets('renders items, badge and reports selection', (tester) async {
      int? selected;
      await tester.pumpApp(
        AppBottomNavBar(
          items: items,
          selectedIndex: 0,
          onSelected: (i) => selected = i,
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      await tester.tap(find.text('Settings'));
      expect(selected, 2);
    });

    testWidgets('floating renders a rounded inset pill', (tester) async {
      int? selected;
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            items: items,
            selectedIndex: 0,
            onSelected: (i) => selected = i,
            floating: true,
          ),
        ),
      );
      final clip = find.descendant(
        of: find.byType(AppBottomNavBar),
        matching: find.byType(ClipRRect),
      );
      expect(clip, findsOneWidget);
      expect(
        tester.widget<ClipRRect>(clip).borderRadius,
        const BorderRadius.all(Radius.circular(28)),
      );
      // Inset from the screen edges.
      final screenWidth =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(tester.getSize(clip).width, lessThan(screenWidth));
      expect(tester.getTopLeft(clip).dx, 16);

      await tester.tap(find.text('Inbox'));
      expect(selected, 1);
    });
  });

  group('AppNavigationRail', () {
    testWidgets('selects and toggles extended mode', (tester) async {
      int? selected;
      bool? extended;
      await tester.pumpApp(
        AppNavigationRail(
          items: items,
          selectedIndex: 0,
          onSelected: (i) => selected = i,
          showExtendToggle: true,
          onExtendedChanged: (v) => extended = v,
          trailing: const Text('trail'),
        ),
      );
      expect(find.text('trail'), findsOneWidget);
      await tester.tap(find.text('Inbox'));
      expect(selected, 1);

      await tester.tap(find.byTooltip('Expand navigation'));
      await tester.pumpAndSettle();
      expect(extended, isTrue);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
      expect(find.byTooltip('Collapse navigation'), findsOneWidget);
    });
  });

  group('AppDrawer', () {
    testWidgets('renders header, sections, footer and active item', (
      tester,
    ) async {
      int? selected;
      await tester.pumpApp(
        SizedBox(
          width: 304,
          height: 500,
          child: AppDrawer(
            header: const AppDrawerHeader(title: 'Jane', subtitle: 'j@x.io'),
            sections: [
              AppNavSection(items: items.sublist(0, 2)),
              AppNavSection(title: 'More', items: items.sublist(2)),
            ],
            selectedIndex: 1,
            onSelected: (i) => selected = i,
            footer: const Text('footer'),
          ),
        ),
      );
      expect(find.text('Jane'), findsOneWidget);
      expect(find.text('j@x.io'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);
      expect(find.text('footer'), findsOneWidget);

      final inboxTile = tester.widget<ListTile>(
        find.ancestor(of: find.text('Inbox'), matching: find.byType(ListTile)),
      );
      expect(inboxTile.selected, isTrue);
      final label = tester.widget<Text>(find.text('Inbox'));
      expect(label.style?.fontWeight, FontWeight.w700);
      expect(
        tester.getSemantics(find.text('Inbox')),
        isSemantics(isSelected: true),
      );

      await tester.tap(find.text('Settings'));
      expect(selected, 2, reason: 'flat index across sections');
    });

    testWidgets('closes the Scaffold drawer after selecting', (tester) async {
      final key = GlobalKey<ScaffoldState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            key: key,
            drawer: AppDrawer(
              items: items,
              selectedIndex: 0,
              onSelected: (_) {},
            ),
            body: const SizedBox(),
          ),
        ),
      );
      key.currentState!.openDrawer();
      await tester.pumpAndSettle();
      expect(key.currentState!.isDrawerOpen, isTrue);
      await tester.tap(find.text('Inbox'));
      await tester.pumpAndSettle();
      expect(key.currentState!.isDrawerOpen, isFalse);
    });
  });

  group('AppAdaptiveScaffold', () {
    Future<void> pumpAt(WidgetTester tester, double width) => tester.pumpApp(
      Center(
        child: SizedBox(
          width: width,
          height: 500,
          child: AppAdaptiveScaffold(
            items: items,
            selectedIndex: 0,
            onSelected: (_) {},
            body: const Text('body'),
          ),
        ),
      ),
    );

    testWidgets('bottom nav on mobile width', (tester) async {
      await pumpAt(tester, 400);
      expect(find.byType(AppBottomNavBar), findsOneWidget);
      expect(find.byType(AppNavigationRail), findsNothing);
    });

    testWidgets('collapsed rail on tablet width', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpAt(tester, 700);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(find.byType(AppBottomNavBar), findsNothing);
    });

    testWidgets('extended rail on desktop width', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpAt(tester, 1200);
      await tester.pumpAndSettle();
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
    });
  });
}
