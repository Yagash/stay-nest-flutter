import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/screens/gallery/sections/chat_section.dart';
import 'package:state/shared/widgets/bubbles/app_bubble_reactions.dart';
import 'package:state/shared/widgets/bubbles/app_bubble_status_icon.dart';
import 'package:state/shared/widgets/bubbles/app_chat_message_list.dart';

import '../../../helpers/pump_app.dart';

void main() {
  void bigView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final brightness in Brightness.values) {
    testWidgets('ChatGallerySection renders in ${brightness.name} theme', (
      tester,
    ) async {
      bigView(tester);
      await tester.pumpApp(
        const SingleChildScrollView(child: ChatGallerySection()),
        brightness: brightness,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Chat bubbles'), findsOneWidget);
      expect(find.text('Conversation demo'), findsOneWidget);
    });
  }

  testWidgets('composer sends a message: sending -> delivered', (tester) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: ChatGallerySection()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('chat-composer')), 'Ping!');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    final list = find.byType(AppChatMessageList);
    final sent = find.descendant(of: list, matching: find.text('Ping!'));
    expect(sent, findsOneWidget);
    expect(
      find.descendant(of: list, matching: find.byIcon(Icons.schedule)),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final statuses = tester
        .widgetList<AppBubbleStatusIcon>(
          find.descendant(of: list, matching: find.byType(AppBubbleStatusIcon)),
        )
        .map((s) => s.status.name);
    expect(statuses.last, 'delivered');
  });

  testWidgets('long press opens reaction picker and adds reaction', (
    tester,
  ) async {
    bigView(tester);
    await tester.pumpApp(
      const SingleChildScrollView(child: ChatGallerySection()),
    );
    await tester.pumpAndSettle();
    final target = find.text(
      'Tap a reaction to toggle it, long-press to add one.',
    );
    await tester.longPress(target);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byTooltip('React with 😮'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBubbleReactions),
        matching: find.text('😮'),
      ),
      findsOneWidget,
    );
  });
}
