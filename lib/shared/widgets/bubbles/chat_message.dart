import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Delivery state of a [ChatMessage].
enum MessageStatus { sending, sent, delivered, read, failed }

/// Whether a bubble was sent by the current user or received from someone else.
enum BubbleDirection { sent, received }

/// Position of a bubble inside a group of consecutive messages from the same
/// sender. Drives corner radii, avatar and sender-name visibility.
enum BubblePosition { single, first, middle, last }

/// Horizontal placement of a bubble, independent of [BubbleDirection].
///
/// `start` is left in LTR layouts (right in RTL), `end` is the opposite side.
enum BubbleAlignment { start, end }

/// An emoji reaction aggregated on a message.
///
/// ```dart
/// const ChatReaction(emoji: '👍', count: 2, reactedByMe: true)
/// ```
@immutable
class ChatReaction {
  const ChatReaction({
    required this.emoji,
    this.count = 1,
    this.reactedByMe = false,
  });

  final String emoji;
  final int count;
  final bool reactedByMe;

  ChatReaction copyWith({String? emoji, int? count, bool? reactedByMe}) {
    return ChatReaction(
      emoji: emoji ?? this.emoji,
      count: count ?? this.count,
      reactedByMe: reactedByMe ?? this.reactedByMe,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ChatReaction &&
      other.emoji == emoji &&
      other.count == count &&
      other.reactedByMe == reactedByMe;

  @override
  int get hashCode => Object.hash(emoji, count, reactedByMe);
}

/// Immutable chat message model consumed by the bubble widgets.
///
/// [images] accepts either `String` URLs / asset paths or [ImageProvider]s.
///
/// ```dart
/// ChatMessage(
///   id: '1',
///   text: 'Hello!',
///   senderId: 'u1',
///   senderName: 'Ada',
///   timestamp: DateTime.now(),
///   status: MessageStatus.read,
/// )
/// ```
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.timestamp,
    this.text,
    this.images = const [],
    this.senderName,
    this.senderAvatarUrl,
    this.status = MessageStatus.sent,
    this.reactions = const [],
  });

  final String id;
  final String? text;

  /// Each entry is a `String` (http(s) URL or asset path) or an [ImageProvider].
  final List<Object> images;
  final String senderId;
  final String? senderName;
  final String? senderAvatarUrl;
  final DateTime timestamp;
  final MessageStatus status;
  final List<ChatReaction> reactions;

  bool get hasText => text != null && text!.trim().isNotEmpty;
  bool get hasImages => images.isNotEmpty;

  ChatMessage copyWith({
    String? text,
    List<Object>? images,
    String? senderName,
    String? senderAvatarUrl,
    DateTime? timestamp,
    MessageStatus? status,
    List<ChatReaction>? reactions,
  }) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      text: text ?? this.text,
      images: images ?? this.images,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      reactions: reactions ?? this.reactions,
    );
  }

  /// Returns a copy with [emoji] toggled for the current user: adds it (or
  /// increments) when not reacted yet, otherwise decrements / removes it.
  ChatMessage toggleReaction(String emoji) {
    final list = [...reactions];
    final index = list.indexWhere((r) => r.emoji == emoji);
    if (index == -1) {
      list.add(ChatReaction(emoji: emoji, reactedByMe: true));
    } else {
      final r = list[index];
      if (r.reactedByMe) {
        if (r.count <= 1) {
          list.removeAt(index);
        } else {
          list[index] = r.copyWith(count: r.count - 1, reactedByMe: false);
        }
      } else {
        list[index] = r.copyWith(count: r.count + 1, reactedByMe: true);
      }
    }
    return copyWith(reactions: list);
  }
}
