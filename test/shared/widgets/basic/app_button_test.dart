import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/buttons/app_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('renders every variant and fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      Wrap(
        children: [
          for (final v in AppButtonVariant.values)
            AppButton(label: v.name, variant: v, onPressed: () => taps++),
        ],
      ),
    );
    expect(find.byType(FilledButton), findsNWidgets(3));
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(TextButton), findsOneWidget);
    for (final v in AppButtonVariant.values) {
      await tester.tap(find.text(v.name));
    }
    expect(taps, AppButtonVariant.values.length);
  });

  testWidgets('null onPressed disables the button', (tester) async {
    await tester.pumpApp(const AppButton(label: 'Off', onPressed: null));
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.enabled, isFalse);
  });

  testWidgets('loading shows spinner, keeps width, blocks taps', (
    tester,
  ) async {
    var taps = 0;
    Widget build(bool loading) => Center(
      child: AppButton(
        label: 'Submit order',
        isLoading: loading,
        onPressed: () => taps++,
      ),
    );
    await tester.pumpApp(build(false));
    final idleSize = tester.getSize(find.byType(FilledButton));

    await tester.pumpApp(build(true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getSize(find.byType(FilledButton)), idleSize);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(taps, 0);
    expect(find.bySemanticsLabel('Submit order, loading'), findsOneWidget);
  });

  testWidgets('sizes are >= 40 tall with 48 tap target', (tester) async {
    await tester.pumpApp(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in AppButtonSize.values)
            AppButton(label: s.name, size: s, onPressed: () {}),
        ],
      ),
    );
    for (final s in AppButtonSize.values) {
      final size = tester.getSize(
        find.ancestor(
          of: find.text(s.name),
          matching: find.byType(FilledButton),
        ),
      );
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('icon-only has tooltip and reacts to taps', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      AppButton.icon(
        icon: Icons.favorite,
        tooltip: 'Like',
        onPressed: () => taps++,
      ),
    );
    expect(find.byTooltip('Like'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite));
    expect(taps, 1);
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('expand stretches and overrides apply', (tester) async {
    await tester.pumpApp(
      AppButton(
        label: 'Wide',
        expand: true,
        backgroundColor: const Color(0xFF123456),
        onPressed: () {},
      ),
    );
    final width = tester.getSize(find.byType(FilledButton)).width;
    expect(
      width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio,
    );
    final style = tester.widget<FilledButton>(find.byType(FilledButton)).style!;
    expect(style.backgroundColor!.resolve({}), const Color(0xFF123456));
  });

  testWidgets('does not overflow at text scale 1.5', (tester) async {
    await tester.pumpApp(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
        child: Wrap(
          children: [
            AppButton(
              label: 'Add to cart',
              leadingIcon: Icons.add,
              trailingIcon: Icons.arrow_forward,
              size: AppButtonSize.large,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
