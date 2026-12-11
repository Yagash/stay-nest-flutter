import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/badges/app_badge.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('status badge uses intent container colors', (tester) async {
    await tester.pumpApp(
      const AppBadge(label: 'Active', intent: AppIntent.success),
    );
    expect(find.text('Active'), findsOneWidget);
    final ctx = tester.element(find.text('Active'));
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('Active'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(
      (box.decoration as BoxDecoration).color,
      ctx.semantic.successContainer,
    );
  });

  testWidgets('count badge caps at max and hides at zero', (tester) async {
    await tester.pumpApp(
      const Column(
        children: [
          AppBadge.count(count: 150, child: Icon(Icons.mail)),
          AppBadge.count(count: 0, child: Icon(Icons.chat)),
          AppBadge.count(count: 0, showZero: true, child: Icon(Icons.inbox)),
          AppBadge.count(count: 5),
        ],
      ),
    );
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    final badges = tester.widgetList<Badge>(find.byType(Badge)).toList();
    expect(badges[1].isLabelVisible, isFalse);
    expect(find.byIcon(Icons.chat), findsOneWidget);
  });

  testWidgets('dot badge wraps a child', (tester) async {
    await tester.pumpApp(const AppBadge.dot(child: Icon(Icons.shopping_bag)));
    expect(find.byIcon(Icons.shopping_bag), findsOneWidget);
    expect(find.byType(Badge), findsOneWidget);
  });
}
