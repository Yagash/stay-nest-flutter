import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/app.dart';
import 'package:state/core/router/app_routes.dart';

void main() {
  testWidgets('search, open product, add to cart, see badge', (tester) async {
    await tester.pumpWidget(App(initialLocation: DemoRoutes.shop));

    // Search filters the list (setState in ProductListScreen).
    await tester.enterText(find.byType(TextField), 'hub');
    await tester.pump();
    expect(find.text('USB-C Hub'), findsOneWidget);
    expect(find.text('Wireless Mouse'), findsNothing);

    // Tap navigates to the detail route.
    await tester.tap(find.text('USB-C Hub'));
    await tester.pumpAndSettle();
    expect(find.text('Add 1 to cart'), findsOneWidget);

    // QuantitySelector uses setState.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Add 2 to cart'), findsOneWidget);

    // Shared state: both the app-bar cart icon and the Shop tab badge update.
    await tester.tap(find.text('Add 2 to cart'));
    await tester.pump();
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('2')),
      findsNWidgets(2),
    );
  });
}
