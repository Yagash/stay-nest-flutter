import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/pagination/app_pagination.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders page buttons with ellipsis and highlights current', (
    tester,
  ) async {
    await tester.pumpApp(
      AppPagination(currentPage: 5, totalPages: 20, onPageChanged: (_) {}),
    );
    for (final p in ['1', '4', '5', '6', '20']) {
      expect(find.text(p), findsOneWidget);
    }
    expect(find.text('…'), findsNWidgets(2));
    expect(find.text('2'), findsNothing);
    expect(find.bySemanticsLabel('Page 5, current page'), findsOneWidget);
  });

  testWidgets('tapping page / next / previous calls onPageChanged', (
    tester,
  ) async {
    final calls = <int>[];
    await tester.pumpApp(
      AppPagination(currentPage: 5, totalPages: 20, onPageChanged: calls.add),
    );
    await tester.tap(find.text('6'));
    await tester.tap(find.byTooltip('Next page'));
    await tester.tap(find.byTooltip('Previous page'));
    await tester.tap(find.text('20'));
    expect(calls, [6, 6, 4, 20]);
  });

  testWidgets('previous is disabled on page 1, next on last page', (
    tester,
  ) async {
    final calls = <int>[];
    await tester.pumpApp(
      AppPagination(
        currentPage: 1,
        totalPages: 3,
        showFirstLast: true,
        onPageChanged: calls.add,
      ),
    );
    IconButton button(String tip) => tester.widget<IconButton>(
      find.ancestor(of: find.byTooltip(tip), matching: find.byType(IconButton)),
    );
    expect(button('Previous page').onPressed, isNull);
    expect(button('First page').onPressed, isNull);
    expect(button('Next page').onPressed, isNotNull);

    await tester.pumpApp(
      AppPagination(currentPage: 3, totalPages: 3, onPageChanged: calls.add),
    );
    expect(button('Next page').onPressed, isNull);
    expect(button('Previous page').onPressed, isNotNull);
  });

  testWidgets('summary text and page size dropdown', (tester) async {
    int? newSize;
    await tester.pumpApp(
      AppPagination(
        currentPage: 2,
        totalItems: 95,
        pageSize: 10,
        pageSizeOptions: const [10, 20, 50],
        onPageChanged: (_) {},
        onPageSizeChanged: (s) => newSize = s,
      ),
    );
    expect(find.text('Showing 11–20 of 95'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').last);
    await tester.pumpAndSettle();
    expect(newSize, 20);
  });

  testWidgets('last page summary is clamped to total', (tester) async {
    await tester.pumpApp(
      AppPagination(
        currentPage: 10,
        totalItems: 95,
        pageSize: 10,
        onPageChanged: (_) {},
      ),
    );
    expect(find.text('Showing 91–95 of 95'), findsOneWidget);
  });

  testWidgets('compact mode on narrow width', (tester) async {
    final calls = <int>[];
    await tester.pumpApp(
      Center(
        child: SizedBox(
          width: 280,
          child: AppPagination(
            currentPage: 3,
            totalPages: 10,
            onPageChanged: calls.add,
          ),
        ),
      ),
    );
    expect(find.text('Page 3 of 10'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    await tester.tap(find.byTooltip('Next page'));
    expect(calls, [4]);
  });

  testWidgets('disabled when onPageChanged is null', (tester) async {
    await tester.pumpApp(
      const AppPagination(currentPage: 2, totalPages: 5, onPageChanged: null),
    );
    final next = tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Next page'),
        matching: find.byType(IconButton),
      ),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('no overflow at text scale 1.5 on a phone width', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: AppPagination(
            currentPage: 5,
            totalItems: 200,
            pageSize: 10,
            showFirstLast: true,
            pageSizeOptions: const [10, 20],
            onPageChanged: (_) {},
            onPageSizeChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Page 5 of 20'), findsOneWidget);
  });
}
