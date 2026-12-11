import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/core/theme/theme.dart';
import 'package:state/shared/widgets/basic/app_avatar.dart';
import 'package:state/shared/widgets/basic/app_chip.dart';
import 'package:state/shared/widgets/basic/app_divider.dart';
import 'package:state/shared/widgets/basic/app_filter_chip.dart';
import 'package:state/shared/widgets/basic/app_filter_chip_group.dart';
import 'package:state/shared/widgets/basic/app_image_placeholder.dart';
import 'package:state/shared/widgets/basic/app_list_tile.dart';
import 'package:state/shared/widgets/basic/app_network_image.dart';
import 'package:state/shared/widgets/basic/app_switch.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('AppSwitch', () {
    testWidgets('tapping the label toggles', (tester) async {
      var value = false;
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppSwitch(
            value: value,
            label: 'Wi-Fi',
            subtitle: 'Off',
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );
      await tester.tap(find.text('Wi-Fi'));
      await tester.pump();
      expect(value, isTrue);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(value, isFalse);
    });

    testWidgets('disabled ignores taps', (tester) async {
      var changed = false;
      await tester.pumpApp(
        AppSwitch(
          value: false,
          label: 'Off',
          enabled: false,
          onChanged: (_) => changed = true,
        ),
      );
      await tester.tap(find.text('Off'));
      expect(changed, isFalse);
      expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
    });
  });

  group('Chips', () {
    testWidgets('AppChip tap and delete callbacks', (tester) async {
      var tapped = 0;
      var deleted = 0;
      await tester.pumpApp(
        AppChip(
          label: 'Tag',
          intent: AppIntent.success,
          onTap: () => tapped++,
          onDeleted: () => deleted++,
        ),
      );
      await tester.tap(find.text('Tag'));
      expect(tapped, 1);
      await tester.tap(find.byTooltip('Remove Tag'));
      expect(deleted, 1);
    });

    testWidgets('AppFilterChip reports selection', (tester) async {
      bool? got;
      await tester.pumpApp(
        AppFilterChip(
          label: 'Stock',
          selected: false,
          onSelected: (v) => got = v,
        ),
      );
      await tester.tap(find.text('Stock'));
      expect(got, isTrue);
    });

    testWidgets('group multi select adds and removes', (tester) async {
      var selected = <String>{'A'};
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppFilterChipGroup<String>(
            options: const ['A', 'B', 'C'],
            selected: selected,
            onChanged: (s) => setState(() => selected = s),
          ),
        ),
      );
      await tester.tap(find.widgetWithText(FilterChip, 'B'));
      await tester.pump();
      expect(selected, {'A', 'B'});
      await tester.tap(find.widgetWithText(FilterChip, 'A'));
      await tester.pump();
      expect(selected, {'B'});
    });

    testWidgets('group single select replaces; allowEmpty=false keeps one', (
      tester,
    ) async {
      var selected = <String>{'A'};
      await tester.pumpApp(
        StatefulBuilder(
          builder: (context, setState) => AppFilterChipGroup<String>(
            options: const ['A', 'B'],
            selected: selected,
            multiSelect: false,
            allowEmpty: false,
            onChanged: (s) => setState(() => selected = s),
          ),
        ),
      );
      await tester.tap(find.widgetWithText(FilterChip, 'B'));
      await tester.pump();
      expect(selected, {'B'});
      await tester.tap(find.widgetWithText(FilterChip, 'B'));
      await tester.pump();
      expect(selected, {'B'});
    });
  });

  testWidgets('AppDivider plain, labeled and vertical', (tester) async {
    await tester.pumpApp(
      const Column(
        children: [
          AppDivider(),
          AppDivider(label: 'OR'),
          SizedBox(
            height: 100,
            child: Row(
              children: [
                AppDivider(axis: Axis.vertical),
                AppDivider(axis: Axis.vertical, label: 'OR'),
              ],
            ),
          ),
        ],
      ),
    );
    expect(find.text('OR'), findsNWidgets(2));
    expect(find.byType(Divider), findsNWidgets(3));
    expect(find.byType(VerticalDivider), findsNWidgets(3));
  });

  testWidgets('AppListTile tap, selected and disabled', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      Column(
        children: [
          AppListTile(title: 'One', selected: true, onTap: () => taps++),
          AppListTile(title: 'Two', enabled: false, onTap: () => taps++),
        ],
      ),
    );
    await tester.tap(find.text('One'));
    await tester.tap(find.text('Two'));
    expect(taps, 1);
    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles.first.selected, isTrue);
    expect(tiles.last.enabled, isFalse);
  });

  group('AppAvatar', () {
    test('initials', () {
      expect(AppAvatar.initialsOf('Ada Lovelace'), 'AL');
      expect(AppAvatar.initialsOf('  grace  '), 'G');
      expect(AppAvatar.initialsOf('Mary Ann Smith'), 'MS');
      expect(AppAvatar.initialsOf(null), '');
    });

    testWidgets('shows initials, semantics and deterministic color', (
      tester,
    ) async {
      await tester.pumpApp(
        const Column(
          children: [
            AppAvatar(name: 'Ada Lovelace', status: AppAvatarStatus.online),
            AppAvatar(name: 'Ada Lovelace'),
          ],
        ),
      );
      expect(find.text('AL'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Ada Lovelace, online'), findsOneWidget);
      final avatars = tester
          .widgetList<CircleAvatar>(find.byType(CircleAvatar))
          .toList();
      expect(avatars[0].backgroundColor, avatars[1].backgroundColor);
    });

    testWidgets('falls back to initials when image fails', (tester) async {
      await tester.pumpApp(
        const AppAvatar(
          name: 'Broken Image',
          imageUrl: 'https://invalid.example/x.png',
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('BI'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('onTap works and target is >= 48', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: AppAvatar(
            name: 'Tap',
            size: AppAvatarSize.sm,
            onTap: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byType(AppAvatar));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(InkWell)).width,
        greaterThanOrEqualTo(48),
      );
    });
  });

  group('Images', () {
    testWidgets('AppImagePlaceholder standalone', (tester) async {
      await tester.pumpApp(
        const AppImagePlaceholder(
          icon: Icons.photo,
          label: 'No photo',
          width: 120,
          height: 90,
        ),
      );
      expect(find.byIcon(Icons.photo), findsOneWidget);
      expect(find.bySemanticsLabel('No photo'), findsOneWidget);
      expect(tester.getSize(find.byType(Container)), const Size(120, 90));
    });

    testWidgets('AppNetworkImage shows placeholder on error', (tester) async {
      await tester.pumpApp(
        const AppNetworkImage(
          url: 'https://invalid.example/missing.jpg',
          width: 100,
          height: 80,
          errorLabel: 'Unavailable',
        ),
      );
      expect(find.byType(AppImagePlaceholder), findsOneWidget);
      // Let the (mocked, 400) network request fail.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
    });
  });
}
