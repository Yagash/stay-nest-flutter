import '../../../shared_widgets.dart';

class Conversation {
  const Conversation({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unread = 0,
    this.status = AppAvatarStatus.offline,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final AppAvatarStatus status;
  final String? avatarUrl;
}

/// In-memory chat data. A real app would load this from an API/socket.
class ChatRepository {
  ChatRepository._();

  static const currentUserId = 'me';

  static const conversations = [
    Conversation(
      id: '1',
      name: 'Priya Sharma',
      lastMessage: 'See you at 6!',
      time: '10:42',
      unread: 2,
      status: AppAvatarStatus.online,
    ),
    Conversation(
      id: '2',
      name: 'Design Team',
      lastMessage: 'New mockups are up',
      time: '09:15',
      unread: 1,
      status: AppAvatarStatus.busy,
    ),
    Conversation(
      id: '3',
      name: 'Marcus Lee',
      lastMessage: 'Thanks for the help 🙏',
      time: 'Yesterday',
      status: AppAvatarStatus.away,
    ),
    Conversation(
      id: '4',
      name: 'Support Bot',
      lastMessage: 'Your ticket #812 was closed',
      time: 'Mon',
    ),
  ];

  static Conversation? byId(String id) {
    for (final c in conversations) {
      if (c.id == id) return c;
    }
    return null;
  }

  static List<ChatMessage> messagesFor(Conversation c) {
    final now = DateTime.now();
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
    return [
      ChatMessage(
        id: 'm1',
        senderId: c.id,
        senderName: c.name,
        timestamp: ago(60 * 26),
        text: 'Hey! Did you get the files?',
      ),
      ChatMessage(
        id: 'm2',
        senderId: currentUserId,
        timestamp: ago(60 * 26 - 2),
        text: 'Yes, got them. Looking now.',
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'm3',
        senderId: c.id,
        senderName: c.name,
        timestamp: ago(40),
        text: 'Here are some photos from the trip',
        images: const [
          'https://picsum.photos/seed/trip1/600/400',
          'https://picsum.photos/seed/trip2/600/400',
        ],
        reactions: const [ChatReaction(emoji: '😍', count: 2)],
      ),
      ChatMessage(
        id: 'm4',
        senderId: c.id,
        senderName: c.name,
        timestamp: ago(39),
        text:
            'Also, a quick recap of the plan: we meet at the station at 6, grab dinner near the river, '
            'then head to the concert. Tickets are already on my phone, so just bring a jacket because '
            'it gets cold after sunset. If anything changes I will message here. Long messages like this '
            'one collapse so the chat stays readable — tap "Read more" to expand.',
      ),
      ChatMessage(
        id: 'm5',
        senderId: currentUserId,
        timestamp: ago(5),
        text: 'Perfect, sounds great!',
        status: MessageStatus.delivered,
        reactions: const [ChatReaction(emoji: '👍', reactedByMe: true)],
      ),
      ChatMessage(
        id: 'm6',
        senderId: currentUserId,
        timestamp: ago(4),
        text: 'This one failed to send',
        status: MessageStatus.failed,
      ),
    ];
  }
}
