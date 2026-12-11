import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/charts/charts.dart';

import '../../../helpers/pump_app.dart';

final _a = AppChartSeries.fromValues('Revenue', [1, 5, 3, 8]);
final _b = AppChartSeries.fromValues('Costs', [2, 2, 4, 3]);

Widget _scroll(Widget child) => SingleChildScrollView(child: child);

void main() {
  group('AppLineChart', () {
    testWidgets('renders with data, legend and semantics', (tester) async {
      await tester.pumpApp(
        _scroll(
          AppLineChart(
            title: 'Sales',
            series: [_a, _b],
            xLabels: const ['Q1', 'Q2', 'Q3', 'Q4'],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('Revenue'), findsOneWidget);
      expect(find.text('Costs'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^Line chart: Revenue, 4 points')),
        findsOneWidget,
      );
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;
      expect(data.lineBarsData, hasLength(2));
      expect(data.lineBarsData.first.belowBarData.show, isFalse);
    });

    testWidgets('legend tap toggles a series', (tester) async {
      await tester.pumpApp(_scroll(AppLineChart(series: [_a, _b])));
      await tester.tap(find.text('Costs'));
      await tester.pump();
      var data = tester.widget<LineChart>(find.byType(LineChart)).data;
      expect(data.lineBarsData, hasLength(1));

      await tester.tap(find.text('Revenue'));
      await tester.pump();
      expect(find.text('All series are hidden'), findsOneWidget);
      expect(find.byType(LineChart), findsNothing);

      await tester.tap(find.text('Revenue'));
      await tester.pump();
      data = tester.widget<LineChart>(find.byType(LineChart)).data;
      expect(data.lineBarsData, hasLength(1));
    });

    testWidgets('empty data shows the empty state', (tester) async {
      await tester.pumpApp(
        _scroll(
          const AppLineChart(
            series: [AppChartSeries(name: 'x', points: [])],
            emptyMessage: 'Nothing here',
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byType(LineChart), findsNothing);
    });

    testWidgets('AppAreaChart fills below the line', (tester) async {
      await tester.pumpApp(_scroll(AppAreaChart(series: [_a])));
      final data = tester.widget<LineChart>(find.byType(LineChart)).data;
      expect(data.lineBarsData.single.belowBarData.show, isTrue);
      expect(find.bySemanticsLabel(RegExp('^Area chart')), findsOneWidget);
    });

    testWidgets('uses theme palette, series color and colors override', (
      tester,
    ) async {
      late ColorScheme scheme;
      await tester.pumpApp(
        _scroll(
          Builder(
            builder: (context) {
              scheme = context.colors;
              return Column(
                children: [
                  AppLineChart(series: [_a]),
                  AppLineChart(series: [_a], colors: [scheme.tertiary]),
                ],
              );
            },
          ),
        ),
      );
      final charts = tester
          .widgetList<LineChart>(find.byType(LineChart))
          .toList();
      expect(charts[0].data.lineBarsData.single.color, scheme.primary);
      expect(charts[1].data.lineBarsData.single.color, scheme.tertiary);
    });
  });

  group('AppBarChart', () {
    testWidgets('grouped bars per x value', (tester) async {
      await tester.pumpApp(
        _scroll(
          AppBarChart(series: [_a, _b], xLabels: const ['A', 'B', 'C', 'D']),
        ),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      expect(data.barGroups, hasLength(4));
      expect(data.barGroups.first.barRods, hasLength(2));
      expect(data.gridData.drawVerticalLine, isFalse);
    });

    testWidgets('stacked bars sum values', (tester) async {
      await tester.pumpApp(
        _scroll(AppBarChart(series: [_a, _b], stacked: true)),
      );
      final data = tester.widget<BarChart>(find.byType(BarChart)).data;
      final rod = data.barGroups[1].barRods.single;
      expect(rod.toY, 7);
      expect(rod.rodStackItems, hasLength(2));
    });

    testWidgets('empty data', (tester) async {
      await tester.pumpApp(_scroll(const AppBarChart(series: [])));
      expect(find.text('No data to display'), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);
    });
  });

  group('AppPieChart', () {
    const slices = [
      AppChartSlice(label: 'A', value: 50),
      AppChartSlice(label: 'B', value: 30),
      AppChartSlice(label: 'C', value: 20),
    ];

    testWidgets('renders slices with percentages and center label', (
      tester,
    ) async {
      await tester.pumpApp(
        _scroll(
          const AppPieChart(slices: slices, donut: true, centerLabel: 'Total'),
        ),
      );
      final data = tester.widget<PieChart>(find.byType(PieChart)).data;
      expect(data.sections, hasLength(3));
      expect(data.sections.first.title, '50%');
      expect(data.centerSpaceRadius, greaterThan(0));
      expect(find.text('Total'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('^Donut chart: A 50')),
        findsOneWidget,
      );
    });

    testWidgets('legend toggles slices and recomputes percentages', (
      tester,
    ) async {
      await tester.pumpApp(_scroll(const AppPieChart(slices: slices)));
      await tester.tap(find.text('A'));
      await tester.pump();
      final data = tester.widget<PieChart>(find.byType(PieChart)).data;
      expect(data.sections, hasLength(2));
      expect(data.sections.first.title, '60%');
    });

    testWidgets('tap highlights a slice and reports it', (tester) async {
      int? tapped;
      await tester.pumpApp(
        _scroll(
          AppPieChart(
            slices: slices,
            donut: true,
            showLegend: false,
            onSliceTapped: (i) => tapped = i,
          ),
        ),
      );
      final before = tester.widget<PieChart>(find.byType(PieChart)).data;
      final center = tester.getCenter(find.byType(PieChart));
      final rect = tester.getRect(find.byType(PieChart));
      // Tap in the ring to the right of the center (first slice starts at 0°
      // and goes clockwise, so slightly below the x axis is slice A).
      final r = (rect.shortestSide / 2) * 0.8;
      await tester.tapAt(center + Offset(r * 0.9, r * 0.3));
      await tester.pump();
      expect(tapped, 0);
      final after = tester.widget<PieChart>(find.byType(PieChart)).data;
      expect(after.sections[0].radius, greaterThan(before.sections[0].radius));
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('empty data', (tester) async {
      await tester.pumpApp(_scroll(const AppPieChart(slices: [])));
      expect(find.text('No data to display'), findsOneWidget);
      expect(find.byType(PieChart), findsNothing);
    });
  });

  testWidgets('AppChartCard responsive height via aspectRatio', (tester) async {
    await tester.pumpApp(
      Center(
        child: SizedBox(
          width: 400,
          child: AppChartCard(
            decorated: false,
            aspectRatio: 2,
            child: Container(key: const Key('plot')),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('plot'))).height, 200);
  });

  test('defaultChartNumberFormatter', () {
    expect(defaultChartNumberFormatter(3), '3');
    expect(defaultChartNumberFormatter(2.5), '2.5');
    expect(defaultChartNumberFormatter(1200), '1.2k');
    expect(defaultChartNumberFormatter(3000000), '3M');
  });

  testWidgets('chartPalette leads with the brand colours', (tester) async {
    late List<Color> colors;
    await tester.pumpApp(
      Builder(
        builder: (c) {
          colors = chartPalette(c);
          return const SizedBox();
        },
      ),
    );
    expect(colors.take(3), [
      AppColors.brandNavy,
      AppColors.brandOrange,
      AppColors.brandLeaf,
    ]);
  });
}
