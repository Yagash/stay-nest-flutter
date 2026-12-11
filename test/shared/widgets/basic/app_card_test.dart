import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/cards/app_card.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders slots for every variant', (tester) async {
    await tester.pumpApp(
      Column(
        children: [
          for (final v in AppCardVariant.values)
            AppCard(
              variant: v,
              title: 'Title ${v.name}',
              subtitle: 'Sub',
              leading: const Icon(Icons.star),
              trailing: const Icon(Icons.more_vert),
              footer: const Text('Footer'),
              child: const Text('Body'),
            ),
        ],
      ),
    );
    for (final v in AppCardVariant.values) {
      expect(find.text('Title ${v.name}'), findsOneWidget);
    }
    expect(find.text('Footer'), findsNWidgets(3));
    final cards = tester.widgetList<Card>(find.byType(Card)).toList();
    expect(cards[0].elevation, 0);
    expect(cards[2].elevation, greaterThan(0));
    final outlined = cards[1].shape! as RoundedRectangleBorder;
    expect(outlined.side, isNot(BorderSide.none));
  });

  testWidgets('clickable card fires onTap and is a button', (tester) async {
    var taps = 0;
    await tester.pumpApp(AppCard(title: 'Tap me', onTap: () => taps++));
    expect(find.byType(InkWell), findsOneWidget);
    await tester.tap(find.text('Tap me'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(InkWell)),
      isSemantics(isButton: true, hasTapAction: true),
    );
  });

  testWidgets('color & radius overrides', (tester) async {
    await tester.pumpApp(
      const AppCard(color: Color(0xFFABCDEF), radius: 3, child: Text('x')),
    );
    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, const Color(0xFFABCDEF));
    expect(
      (card.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(3),
    );
  });
}
