import 'chat_message.dart';

/// One row produced by [groupMessages]: either a date separator or a message.
sealed class ChatListEntry {
  const ChatListEntry();
}

/// A day boundary. [date] is the local calendar day (time stripped).
final class ChatDateSeparatorEntry extends ChatListEntry {
  const ChatDateSeparatorEntry(this.date);
  final DateTime date;
}

/// A message plus its computed direction and position within its group.
final class ChatMessageEntry extends ChatListEntry {
  const ChatMessageEntry({
    required this.message,
    required this.direction,
    required this.position,
  });

  final ChatMessage message;
  final BubbleDirection direction;
  final BubblePosition position;
}

DateTime _day(DateTime d) {
  final l = d.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// Groups [messages] for display (pure Dart, no Flutter dependency).
///
/// * Messages are sorted chronologically (stable).
/// * A [ChatDateSeparatorEntry] is inserted before the first message of each
///   calendar day.
/// * Consecutive messages from the same sender on the same day, each within
///   [window] (default 5 minutes) of the previous one, form a group whose
///   members get [BubblePosition.first] / middle / last (or single).
///
/// ```dart
/// final entries = groupMessages(messages, currentUserId: 'me');
/// ```
List<ChatListEntry> groupMessages(
  List<ChatMessage> messages, {
  required String currentUserId,
  Duration window = const Duration(minutes: 5),
  bool dateSeparators = true,
}) {
  final sorted = [...messages];
  // Stable sort keeps input order for equal timestamps.
  _sortStable(sorted);

  bool joins(ChatMessage a, ChatMessage b) =>
      a.senderId == b.senderId &&
      _day(a.timestamp) == _day(b.timestamp) &&
      b.timestamp.difference(a.timestamp).abs() <= window;

  final result = <ChatListEntry>[];
  DateTime? currentDay;
  for (var i = 0; i < sorted.length; i++) {
    final m = sorted[i];
    final day = _day(m.timestamp);
    if (dateSeparators && day != currentDay) {
      result.add(ChatDateSeparatorEntry(day));
    }
    currentDay = day;
    final joinsPrev = i > 0 && joins(sorted[i - 1], m);
    final joinsNext = i < sorted.length - 1 && joins(m, sorted[i + 1]);
    final position = switch ((joinsPrev, joinsNext)) {
      (false, false) => BubblePosition.single,
      (false, true) => BubblePosition.first,
      (true, true) => BubblePosition.middle,
      (true, false) => BubblePosition.last,
    };
    result.add(
      ChatMessageEntry(
        message: m,
        direction: m.senderId == currentUserId
            ? BubbleDirection.sent
            : BubbleDirection.received,
        position: position,
      ),
    );
  }
  return result;
}

/// Stable in-place sort of messages by timestamp.
void _sortStable(List<ChatMessage> list) {
  if (list.length < 2) return;
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = a.$2.timestamp.compareTo(b.$2.timestamp);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  for (var i = 0; i < list.length; i++) {
    list[i] = indexed[i].$2;
  }
}

/// Label for a date separator: [today], [yesterday], or [formatDate] output.
///
/// ```dart
/// chatDateLabel(date, now: DateTime.now(), formatDate: (d) => '$d')
/// ```
String chatDateLabel(
  DateTime date, {
  required DateTime now,
  required String Function(DateTime date) formatDate,
  String today = 'Today',
  String yesterday = 'Yesterday',
}) {
  final d = _day(date);
  final n = _day(now);
  if (d == n) return today;
  if (d == DateTime(n.year, n.month, n.day - 1)) return yesterday;
  return formatDate(d);
}
