import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/bubbles/chat_message.dart';
import 'package:state/shared/widgets/bubbles/message_grouping.dart';

ChatMessage _m(String id, String sender, DateTime t) =>
    ChatMessage(id: id, senderId: sender, text: id, timestamp: t);

List<BubblePosition> _positions(List<ChatListEntry> e) => [
  for (final x in e)
    if (x is ChatMessageEntry) x.position,
];

void main() {
  final base = DateTime(2026, 3, 10, 12);

  test('empty input gives empty output', () {
    expect(groupMessages(const [], currentUserId: 'me'), isEmpty);
  });

  test('groups same sender within window into first/middle/last', () {
    final entries = groupMessages([
      _m('a', 'u1', base),
      _m('b', 'u1', base.add(const Duration(minutes: 1))),
      _m('c', 'u1', base.add(const Duration(minutes: 4))),
      _m('d', 'me', base.add(const Duration(minutes: 5))),
    ], currentUserId: 'me');
    expect(entries.first, isA<ChatDateSeparatorEntry>());
    expect(_positions(entries), [
      BubblePosition.first,
      BubblePosition.middle,
      BubblePosition.last,
      BubblePosition.single,
    ]);
    final last = entries.last as ChatMessageEntry;
    expect(last.direction, BubbleDirection.sent);
    expect(
      (entries[1] as ChatMessageEntry).direction,
      BubbleDirection.received,
    );
  });

  test('gap larger than window breaks the group', () {
    final entries = groupMessages([
      _m('a', 'u1', base),
      _m('b', 'u1', base.add(const Duration(minutes: 6))),
    ], currentUserId: 'me');
    expect(_positions(entries), [BubblePosition.single, BubblePosition.single]);
  });

  test('custom window is respected', () {
    final entries = groupMessages(
      [
        _m('a', 'u1', base),
        _m('b', 'u1', base.add(const Duration(minutes: 6))),
      ],
      currentUserId: 'me',
      window: const Duration(minutes: 10),
    );
    expect(_positions(entries), [BubblePosition.first, BubblePosition.last]);
  });

  test('inserts date separators per day and breaks groups across days', () {
    final late = DateTime(2026, 3, 10, 23, 58);
    final entries = groupMessages([
      _m('b', 'u1', DateTime(2026, 3, 11, 0, 1)),
      _m('a', 'u1', late),
    ], currentUserId: 'me');
    expect(entries.length, 4);
    expect((entries[0] as ChatDateSeparatorEntry).date, DateTime(2026, 3, 10));
    expect((entries[1] as ChatMessageEntry).message.id, 'a');
    expect((entries[2] as ChatDateSeparatorEntry).date, DateTime(2026, 3, 11));
    expect(_positions(entries), [BubblePosition.single, BubblePosition.single]);
  });

  test('can disable date separators', () {
    final entries = groupMessages(
      [_m('a', 'u1', base)],
      currentUserId: 'me',
      dateSeparators: false,
    );
    expect(entries.single, isA<ChatMessageEntry>());
  });

  test('chatDateLabel returns Today / Yesterday / formatted', () {
    final now = DateTime(2026, 3, 10, 8);
    String fmt(DateTime d) => '${d.year}-${d.month}-${d.day}';
    expect(chatDateLabel(now, now: now, formatDate: fmt), 'Today');
    expect(
      chatDateLabel(DateTime(2026, 3, 9, 23), now: now, formatDate: fmt),
      'Yesterday',
    );
    expect(
      chatDateLabel(DateTime(2026, 3, 1), now: now, formatDate: fmt),
      '2026-3-1',
    );
    // Month boundary.
    expect(
      chatDateLabel(
        DateTime(2026, 2, 28),
        now: DateTime(2026, 3, 1),
        formatDate: fmt,
      ),
      'Yesterday',
    );
  });

  test('ChatMessage.toggleReaction adds, increments and removes', () {
    var m = _m('a', 'u1', base);
    m = m.toggleReaction('👍');
    expect(
      m.reactions.single,
      const ChatReaction(emoji: '👍', reactedByMe: true),
    );
    m = m.toggleReaction('👍');
    expect(m.reactions, isEmpty);
    m = m.copyWith(reactions: const [ChatReaction(emoji: '❤️', count: 2)]);
    m = m.toggleReaction('❤️');
    expect(m.reactions.single.count, 3);
    expect(m.reactions.single.reactedByMe, isTrue);
    m = m.toggleReaction('❤️');
    expect(m.reactions.single.count, 2);
  });
}
