import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/bubbles/app_bubble_images.dart';
import 'package:state/shared/widgets/bubbles/app_bubble_status_icon.dart';
import 'package:state/shared/widgets/bubbles/app_chat_avatar.dart';
import 'package:state/shared/widgets/bubbles/app_chat_bubble.dart';
import 'package:state/shared/widgets/bubbles/app_chat_message_list.dart';
import 'package:state/shared/widgets/bubbles/app_expandable_text.dart';
import 'package:state/shared/widgets/bubbles/app_reaction_picker.dart';
import 'package:state/shared/widgets/bubbles/chat_message.dart';

import '../../../helpers/pump_app.dart';

ChatMessage _msg({
  String text = 'Hello',
  String sender = 'u1',
  String? name = 'Ada Lovelace',
  MessageStatus status = MessageStatus.sent,
  List<Object> images = const [],
  List<ChatReaction> reactions = const [],
  DateTime? at,
}) => ChatMessage(
  id: text,
  senderId: sender,
  senderName: name,
  text: text,
  images: images,
  status: status,
  reactions: reactions,
  timestamp: at ?? DateTime(2026, 1, 1, 9, 41),
);

const _long =
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod '
    'tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim '
    'veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea '
    'commodo consequat. Duis aute irure dolor in reprehenderit in voluptate '
    'velit esse cillum dolore eu fugiat nulla pariatur.';

void main() {
  group('AppChatBubble', () {
    testWidgets('sent bubble uses primary, sits at end, shows status', (
      tester,
    ) async {
      await tester.pumpApp(
        AppChatBubble(message: _msg(status: MessageStatus.read), isMe: true),
      );
      final ctx = tester.element(find.text('Hello'));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('Hello'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, Theme.of(ctx).colorScheme.primary);
      expect(find.byIcon(Icons.done_all), findsOneWidget);
      // At end side: bubble's right edge is near the screen's right edge.
      final screenW =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getTopRight(find.byType(Material).last).dx,
        greaterThan(screenW / 2),
      );
      // Sent bubbles never show sender name / avatar.
      expect(find.text('Ada Lovelace'), findsNothing);
      expect(find.byType(AppChatAvatar), findsNothing);
    });

    testWidgets('received bubble shows name and avatar, no status', (
      tester,
    ) async {
      await tester.pumpApp(AppChatBubble(message: _msg()));
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byType(AppChatAvatar), findsOneWidget);
      expect(find.text('AL'), findsOneWidget);
      expect(find.byType(AppBubbleStatusIcon), findsNothing);
    });

    testWidgets('position controls name (first) and avatar (last)', (
      tester,
    ) async {
      await tester.pumpApp(
        Column(
          children: [
            AppChatBubble(
              message: _msg(text: 'one'),
              position: BubblePosition.first,
            ),
            AppChatBubble(
              message: _msg(text: 'two'),
              position: BubblePosition.middle,
            ),
            AppChatBubble(
              message: _msg(text: 'three'),
              position: BubblePosition.last,
            ),
          ],
        ),
      );
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byType(AppChatAvatar), findsOneWidget);
      expect(
        tester.getCenter(find.byType(AppChatAvatar)).dy,
        greaterThan(tester.getCenter(find.text('two')).dy),
      );
    });

    testWidgets('alignment override moves sent bubble to start', (
      tester,
    ) async {
      await tester.pumpApp(
        AppChatBubble(
          message: _msg(),
          direction: BubbleDirection.sent,
          alignment: BubbleAlignment.start,
        ),
      );
      expect(tester.getTopLeft(find.text('Hello')).dx, lessThan(100));
    });

    testWidgets('bubble width is capped at 75%', (tester) async {
      await tester.pumpApp(
        AppChatBubble(message: _msg(text: _long), isMe: true),
      );
      final screenW =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final w = tester.getSize(find.byType(Material).last).width;
      expect(w, lessThanOrEqualTo(screenW * 0.75));
    });

    testWidgets('color overrides apply', (tester) async {
      await tester.pumpApp(const SizedBox());
      final ctx = tester.element(find.byType(SizedBox).last);
      final custom = Theme.of(ctx).colorScheme.tertiary;
      await tester.pumpApp(
        AppChatBubble(message: _msg(), backgroundColor: custom),
      );
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('Hello'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, custom);
    });

    testWidgets('long press and reaction tap callbacks fire', (tester) async {
      var longPressed = false;
      String? tapped;
      await tester.pumpApp(
        AppChatBubble(
          message: _msg(
            reactions: const [
              ChatReaction(emoji: '👍', count: 2, reactedByMe: true),
            ],
          ),
          onLongPress: () => longPressed = true,
          onReactionTap: (e) => tapped = e,
        ),
      );
      await tester.longPress(find.text('Hello'));
      expect(longPressed, isTrue);
      await tester.tap(find.text('👍 2'));
      expect(tapped, '👍');
    });

    testWidgets('failed message shows retry button', (tester) async {
      var retried = false;
      await tester.pumpApp(
        AppChatBubble(
          message: _msg(status: MessageStatus.failed),
          isMe: true,
          onRetry: () => retried = true,
        ),
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      await tester.tap(find.byTooltip('Retry sending'));
      expect(retried, isTrue);
    });

    testWidgets('images render placeholder offline and report taps', (
      tester,
    ) async {
      int? tapped;
      await tester.pumpApp(
        SingleChildScrollView(
          child: AppChatBubble(
            message: _msg(
              images: const ['assets/missing.png', 'x.png', 'y.png'],
            ),
            onImageTap: (i) => tapped = i,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBubbleImages), findsOneWidget);
      expect(find.byIcon(Icons.broken_image_outlined), findsNWidgets(3));
      await tester.tap(find.bySemanticsLabel('Image 2 of 3'));
      expect(tapped, 1);
    });

    testWidgets('more than 4 images shows +N overlay', (tester) async {
      await tester.pumpApp(
        SingleChildScrollView(
          child: AppChatBubble(
            message: _msg(images: List.generate(6, (i) => 'img$i.png')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('+2'), findsOneWidget);
    });
  });

  group('AppBubbleStatusIcon', () {
    testWidgets('maps every status to an icon', (tester) async {
      for (final s in MessageStatus.values) {
        await tester.pumpApp(AppBubbleStatusIcon(status: s));
        expect(find.byIcon(AppBubbleStatusIcon.iconFor(s)), findsOneWidget);
      }
      expect(
        AppBubbleStatusIcon.iconFor(MessageStatus.sending),
        Icons.schedule,
      );
      expect(AppBubbleStatusIcon.iconFor(MessageStatus.sent), Icons.check);
      expect(AppBubbleStatusIcon.iconFor(MessageStatus.read), Icons.done_all);
    });

    testWidgets('read uses primary, failed uses error', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            AppBubbleStatusIcon(status: MessageStatus.read),
            AppBubbleStatusIcon(status: MessageStatus.failed),
          ],
        ),
      );
      final scheme = Theme.of(tester.element(find.byType(Column))).colorScheme;
      expect(
        tester.widget<Icon>(find.byIcon(Icons.done_all)).color,
        scheme.primary,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.error_outline)).color,
        scheme.error,
      );
    });
  });

  group('AppExpandableText', () {
    testWidgets('toggles Read more / Show less', (tester) async {
      await tester.pumpApp(
        const SizedBox(
          width: 300,
          child: AppExpandableText(_long, maxLines: 2),
        ),
      );
      expect(find.text('Read more'), findsOneWidget);
      expect(tester.widget<Text>(find.text(_long)).maxLines, 2);
      await tester.tap(find.text('Read more'));
      await tester.pumpAndSettle();
      expect(find.text('Show less'), findsOneWidget);
      expect(tester.widget<Text>(find.text(_long)).maxLines, isNull);
      await tester.tap(find.text('Show less'));
      await tester.pumpAndSettle();
      expect(find.text('Read more'), findsOneWidget);
    });

    testWidgets('short text has no toggle', (tester) async {
      await tester.pumpApp(const AppExpandableText('Short', maxLines: 2));
      expect(find.text('Read more'), findsNothing);
    });
  });

  group('AppChatAvatar', () {
    test('initials', () {
      expect(AppChatAvatar.initialsOf('Ada Lovelace'), 'AL');
      expect(AppChatAvatar.initialsOf('grace'), 'G');
      expect(AppChatAvatar.initialsOf('  '), '');
      expect(AppChatAvatar.initialsOf(null), '');
    });

    testWidgets('falls back to icon without name', (tester) async {
      await tester.pumpApp(const AppChatAvatar());
      expect(find.byIcon(Icons.person), findsOneWidget);
    });
  });

  group('AppReactionPicker', () {
    testWidgets('bottom sheet returns chosen emoji', (tester) async {
      String? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showAppReactionPicker(context),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Add reaction'), findsOneWidget);
      await tester.tap(find.byTooltip('React with 😂'));
      await tester.pumpAndSettle();
      expect(result, '😂');
      expect(find.text('Add reaction'), findsNothing);
    });
  });

  group('AppChatMessageList', () {
    testWidgets('renders separators and grouped bubbles', (tester) async {
      final now = DateTime(2026, 5, 20, 12);
      String? reacted;
      await tester.pumpApp(
        AppChatMessageList(
          now: now,
          currentUserId: 'me',
          onReactionTap: (m, e) => reacted = '${m.id}:$e',
          messages: [
            _msg(text: 'old', at: DateTime(2026, 5, 1, 10)),
            _msg(text: 'y1', at: DateTime(2026, 5, 19, 10)),
            _msg(text: 't1', at: DateTime(2026, 5, 20, 10)),
            _msg(text: 't2', at: DateTime(2026, 5, 20, 10, 2)),
            _msg(
              text: 'mine',
              sender: 'me',
              name: null,
              at: DateTime(2026, 5, 20, 10, 3),
              reactions: const [ChatReaction(emoji: '🎉')],
            ),
          ],
        ),
      );
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.textContaining('May 1'), findsOneWidget);
      final bubbles = tester
          .widgetList<AppChatBubble>(find.byType(AppChatBubble))
          .toList();
      expect(bubbles.map((b) => b.position), [
        BubblePosition.single,
        BubblePosition.single,
        BubblePosition.first,
        BubblePosition.last,
        BubblePosition.single,
      ]);
      expect(bubbles.last.resolvedDirection, BubbleDirection.sent);
      await tester.tap(find.text('🎉'));
      expect(reacted, 'mine:🎉');
    });
  });

  test('bubbleBorderRadius differs per position', () {
    final values = {
      for (final p in BubblePosition.values)
        bubbleBorderRadius(p, alignEnd: true),
    };
    expect(values.length, BubblePosition.values.length);
  });
}
