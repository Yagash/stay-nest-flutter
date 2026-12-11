import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/utils/responsive.dart';
import 'package:state/shared/widgets/data/app_data_table.dart';
import 'package:state/shared/widgets/data/app_refresh_wrapper.dart';
import 'package:state/shared/widgets/layout/app_responsive_builder.dart';
import 'package:state/shared/widgets/layout/app_responsive_grid.dart';
import 'package:state/shared/widgets/layout/app_responsive_layout.dart';

import '../../../helpers/pump_app.dart';

class Person {
  const Person(this.name, this.age);
  final String name;
  final int age;
}

const people = [Person('Carol', 40), Person('Alice', 30), Person('Bob', 30)];

final columns = [
  AppDataColumn<Person>(
    label: 'Name',
    valueGetter: (p) => p.name,
    sortValue: (p) => p.name,
  ),
  AppDataColumn<Person>(
    label: 'Age',
    numeric: true,
    valueGetter: (p) => p.age,
    sortValue: (p) => p.age,
  ),
  AppDataColumn<Person>(label: 'Static', valueGetter: (_) => '-'),
];

List<String> namesInOrder(WidgetTester tester) {
  final table = tester.widget<DataTable>(find.byType(DataTable));
  return [
    for (final row in table.rows) ((row.cells.first.child as Text).data!),
  ];
}

void main() {
  group('sortAppDataRows', () {
    test('sorts ascending and descending, stable for ties', () {
      int byAge(Person a, Person b) => a.age.compareTo(b.age);
      expect(sortAppDataRows(people, byAge).map((p) => p.name), [
        'Alice',
        'Bob',
        'Carol',
      ]);
      expect(
        sortAppDataRows(people, byAge, ascending: false).map((p) => p.name),
        ['Carol', 'Alice', 'Bob'],
      );
      expect(people.first.name, 'Carol', reason: 'input not mutated');
    });

    test('column comparator derives from sortValue', () {
      expect(columns[0].sortable, isTrue);
      expect(columns[2].sortable, isFalse);
      expect(columns[1].comparator!(people[0], people[1]), greaterThan(0));
    });
  });

  group('AppDataTable', () {
    testWidgets('local sorting via header taps', (tester) async {
      await tester.pumpApp(
        AppDataTable<Person>(
          columns: columns,
          rows: people,
          initialSortColumn: 0,
        ),
      );
      expect(namesInOrder(tester), ['Alice', 'Bob', 'Carol']);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(namesInOrder(tester), ['Carol', 'Bob', 'Alice']);
      await tester.tap(find.text('Age'));
      await tester.pumpAndSettle();
      expect(namesInOrder(tester), ['Alice', 'Bob', 'Carol']);
      final table = tester.widget<DataTable>(find.byType(DataTable));
      expect(table.columns[2].onSort, isNull);
    });

    testWidgets('controlled sorting does not reorder locally', (tester) async {
      final calls = <(int, bool)>[];
      await tester.pumpApp(
        AppDataTable<Person>(
          columns: columns,
          rows: people,
          onSort: (i, asc) => calls.add((i, asc)),
        ),
      );
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(calls, [(0, true)]);
      expect(namesInOrder(tester), ['Carol', 'Alice', 'Bob']);
      final table = tester.widget<DataTable>(find.byType(DataTable));
      expect(table.sortColumnIndex, 0);
    });

    testWidgets('selection and row taps', (tester) async {
      Set<Person>? selection;
      Person? tapped;
      await tester.pumpApp(
        AppDataTable<Person>(
          columns: columns,
          rows: people,
          selectable: true,
          onSelectionChanged: (s) => selection = s,
          onRowTap: (p) => tapped = p,
        ),
      );
      await tester.tap(find.text('Bob'));
      expect(tapped, people[2]);

      // checkboxes: header (select all) + 3 rows.
      expect(find.byType(Checkbox), findsNWidgets(4));
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pump();
      expect(selection, {people[0]});
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(selection, people.toSet());
    });

    testWidgets('empty and loading states', (tester) async {
      await tester.pumpApp(
        AppDataTable<Person>(
          columns: columns,
          rows: const [],
          emptyMessage: 'Nothing here',
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);

      await tester.pumpApp(
        AppDataTable<Person>(columns: columns, rows: people, isLoading: true),
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Nothing here'), findsNothing);
    });

    testWidgets('scrolls horizontally on narrow widths', (tester) async {
      await tester.pumpApp(
        SizedBox(
          width: 200,
          child: AppDataTable<Person>(columns: columns, rows: people),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byType(AppDataTable<Person>),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
    });
  });

  group('AppRefreshWrapper', () {
    testWidgets('refreshes a non-scrollable child', (tester) async {
      var count = 0;
      await tester.pumpApp(
        AppRefreshWrapper(
          scrollable: false,
          onRefresh: () async => count++,
          child: const Center(child: Text('content')),
        ),
      );
      await tester.fling(find.text('content'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(count, 1);
      final indicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      expect(indicator.color, isNotNull);
    });

    testWidgets('reports errors without crashing', (tester) async {
      Object? error;
      await tester.pumpApp(
        AppRefreshWrapper(
          onRefresh: () async => throw StateError('boom'),
          onError: (e, _) => error = e,
          child: ListView(children: const [Text('row')]),
        ),
      );
      await tester.fling(find.text('row'), const Offset(0, 400), 1000);
      await tester.pumpAndSettle();
      expect(error, isA<StateError>());
      expect(tester.takeException(), isNull);
    });
  });

  group('Responsive helpers', () {
    test('screenSizeForWidth and resolveForScreenSize fall back', () {
      expect(screenSizeForWidth(599), ScreenSize.mobile);
      expect(screenSizeForWidth(600), ScreenSize.tablet);
      expect(screenSizeForWidth(1024), ScreenSize.desktop);
      expect(resolveForScreenSize(ScreenSize.desktop, mobile: 1), 1);
      expect(resolveForScreenSize(ScreenSize.desktop, mobile: 1, tablet: 2), 2);
    });

    testWidgets('layout uses parent constraints, not window', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget layout() => AppResponsiveLayout(
        mobile: (_) => const Text('m'),
        tablet: (_) => const Text('t'),
      );
      await tester.pumpApp(
        Column(
          children: [
            SizedBox(width: 300, child: layout()),
            SizedBox(width: 700, child: layout()),
            SizedBox(width: 1200, child: layout()),
          ],
        ),
      );
      expect(find.text('m'), findsOneWidget);
      expect(find.text('t'), findsNWidgets(2), reason: 'desktop -> tablet');
    });

    testWidgets('responsiveValue reads window size', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late String value;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            value = responsiveValue(context, mobile: 'm', desktop: 'd');
            return const SizedBox();
          },
        ),
      );
      expect(value, 'd');
    });

    testWidgets('grid computes columns', (tester) async {
      const grid = AppResponsiveGrid(
        minItemWidth: 100,
        spacing: 10,
        children: [],
      );
      expect(grid.columnsFor(309), 2);
      expect(grid.columnsFor(320), 3);
      const perSize = AppResponsiveGrid(
        tabletColumns: 3,
        desktopColumns: 4,
        children: [],
      );
      expect(perSize.columnsFor(400), 1);
      expect(perSize.columnsFor(800), 3);
      expect(perSize.columnsFor(1100), 4);

      await tester.pumpApp(
        SizedBox(
          width: 330,
          child: AppResponsiveGrid(
            minItemWidth: 100,
            spacing: 10,
            children: [for (var i = 0; i < 4; i++) Text('c$i')],
          ),
        ),
      );
      expect(find.byType(Row), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('c3')).dy,
        greaterThan(tester.getTopLeft(find.text('c0')).dy),
      );
    });

    testWidgets('builder passes size and constraints', (tester) async {
      ScreenSize? size;
      await tester.pumpApp(
        SizedBox(
          width: 650,
          child: AppResponsiveBuilder(
            builder: (_, s, c) {
              size = s;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(size, ScreenSize.tablet);
    });
  });
}
