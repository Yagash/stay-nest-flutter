import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/navigation/app_breadcrumbs.dart';
import 'package:state/shared/widgets/navigation/app_header.dart';
import 'package:state/shared/widgets/navigation/app_tabs.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppHeader', () {
    testWidgets('renders title, subtitle, search and actions', (tester) async {
      var searched = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppHeader(
              title: 'Inbox',
              subtitle: '3 unread',
              onSearch: () => searched = true,
              actions: const [Icon(Icons.more_vert)],
            ),
          ),
        ),
      );
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('3 unread'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
      await tester.tap(find.byTooltip('Search'));
      expect(searched, isTrue);
    });

    test('preferredSize grows for large variant and bottom', () {
      const standard = AppHeader(title: 'a');
      const large = AppHeader(title: 'a', variant: AppHeaderVariant.large);
      final withTabs = AppHeader(
        title: 'a',
        bottom: AppTabBar(
          tabs: const [
            AppTabItem(label: 'x'),
            AppTabItem(label: 'y'),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
      );
      expect(standard.preferredSize.height, kToolbarHeight);
      expect(large.preferredSize.height, greaterThan(kToolbarHeight));
      expect(withTabs.preferredSize.height, kToolbarHeight + kTextTabBarHeight);
    });

    testWidgets('automatic back button on pushed route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const Scaffold(appBar: AppHeader(title: 'Detail')),
                ),
              ),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget);
    });

    testWidgets('transparent variant has transparent background', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: AppHeader(
              title: 'T',
              variant: AppHeaderVariant.transparent,
            ),
          ),
        ),
      );
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, Colors.transparent);
    });
  });

  group('AppTabs', () {
    testWidgets('view mode switches views on tap', (tester) async {
      await tester.pumpApp(
        const AppTabs(
          tabs: [
            AppTabItem(label: 'One'),
            AppTabItem(label: 'Two', badgeCount: 2),
          ],
          children: [Text('view 1'), Text('view 2')],
        ),
      );
      expect(find.text('view 1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('view 2'), findsOneWidget);
    });

    testWidgets('controlled mode reports and follows selectedIndex', (
      tester,
    ) async {
      final changes = <int>[];
      Widget build(int index, int count) => AppTabs(
        tabs: [for (var i = 0; i < count; i++) AppTabItem(label: 'T$i')],
        selectedIndex: index,
        onChanged: changes.add,
        variant: AppTabsVariant.secondary,
        isScrollable: true,
      );
      await tester.pumpApp(build(0, 3));
      expect(find.byType(TabBarView), findsNothing);
      await tester.tap(find.text('T2'));
      await tester.pumpAndSettle();
      expect(changes, [2]);

      // Parent changes selection.
      await tester.pumpApp(build(1, 3));
      await tester.pumpAndSettle();
      var bar = tester.widget<TabBar>(find.byType(TabBar));
      expect(bar.controller!.index, 1);

      // Tab count shrinks: controller recreated, index clamped.
      await tester.pumpApp(build(5, 2));
      await tester.pumpAndSettle();
      bar = tester.widget<TabBar>(find.byType(TabBar));
      expect(bar.controller!.length, 2);
      expect(bar.controller!.index, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('AppBreadcrumbs', () {
    List<AppBreadcrumb> crumbs(List<String> tapped, int n) => [
      for (var i = 0; i < n - 1; i++)
        AppBreadcrumb(label: 'P$i', onTap: () => tapped.add('P$i')),
      AppBreadcrumb(label: 'Current', onTap: () => tapped.add('Current')),
    ];

    testWidgets('taps links; current page is not tappable', (tester) async {
      final semantics = tester.ensureSemantics();
      final tapped = <String>[];
      await tester.pumpApp(AppBreadcrumbs(items: crumbs(tapped, 3)));
      await tester.tap(find.text('P1'));
      await tester.tap(find.text('Current'));
      expect(tapped, ['P1']);
      expect(find.bySemanticsLabel('Current, current page'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('collapses middle items into a menu', (tester) async {
      final tapped = <String>[];
      await tester.pumpApp(
        AppBreadcrumbs(items: crumbs(tapped, 6), maxItems: 3),
      );
      expect(find.text('P0'), findsOneWidget);
      expect(find.text('P1'), findsNothing);
      expect(find.text('P4'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      await tester.tap(find.byTooltip('Show hidden pages'));
      await tester.pumpAndSettle();
      expect(find.text('P2'), findsOneWidget);
      await tester.tap(find.text('P2'));
      await tester.pumpAndSettle();
      expect(tapped, ['P2']);
    });

    test('collapse splits items', () {
      final items = [for (var i = 0; i < 6; i++) AppBreadcrumb(label: '$i')];
      final parts = AppBreadcrumbs.collapse(items, 3);
      expect(parts.head.map((e) => e.label), ['0']);
      expect(parts.hidden.map((e) => e.label), ['1', '2', '3']);
      expect(parts.tail.map((e) => e.label), ['4', '5']);
      expect(AppBreadcrumbs.collapse(items, null).head, items);
    });

    testWidgets('scroll overflow does not overflow at narrow width', (
      tester,
    ) async {
      await tester.pumpApp(
        SizedBox(
          width: 200,
          child: AppBreadcrumbs(
            items: crumbs([], 6),
            overflow: AppBreadcrumbsOverflow.scroll,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
