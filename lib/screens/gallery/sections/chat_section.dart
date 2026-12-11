import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/bubbles/app_bubble_status_icon.dart';
import '../../../shared/widgets/bubbles/app_chat_avatar.dart';
import '../../../shared/widgets/bubbles/app_chat_bubble.dart';
import '../../../shared/widgets/bubbles/app_chat_message_list.dart';
import '../../../shared/widgets/bubbles/app_expandable_text.dart';
import '../../../shared/widgets/bubbles/app_reaction_picker.dart';
import '../../../shared/widgets/bubbles/chat_message.dart';
import '../gallery_layout.dart';

const _me = 'me';
const _ada = 'ada';
const _grace = 'grace';

const _longText =
    'This is a long message to demonstrate collapsible text. Chat bubbles '
    'should not take over the whole screen when someone pastes a wall of '
    'text, so after a few lines the content is clamped and a "Read more" '
    'toggle appears. Tap it to expand the message and "Show less" to '
    'collapse it again. The toggle only appears when the text really '
    'overflows, so short messages stay clean.';

const _img1 = 'https://picsum.photos/id/1015/600/450';
const _img2 = 'https://picsum.photos/id/1025/400/400';
const _img3 = 'https://picsum.photos/id/1035/400/400';
const _img4 = 'https://picsum.photos/id/1045/400/400';
const _img5 = 'https://picsum.photos/id/1055/400/400';

/// Gallery section demoing the chat bubble components (items 52-61).
class ChatGallerySection extends StatefulWidget {
  const ChatGallerySection({super.key});

  @override
  State<ChatGallerySection> createState() => _ChatGallerySectionState();
}

class _ChatGallerySectionState extends State<ChatGallerySection> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  final _timers = <Timer>[];
  late List<ChatMessage> _conversation;
  late ChatMessage _reactionDemo;
  int _nextId = 100;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    _conversation = [
      ChatMessage(
        id: 'c1',
        senderId: _ada,
        senderName: 'Ada Lovelace',
        text: 'Hey! Did you get a chance to look at the new design system?',
        timestamp: yesterday,
      ),
      ChatMessage(
        id: 'c2',
        senderId: _me,
        text: 'Yes, it looks great.',
        timestamp: yesterday.add(const Duration(minutes: 2)),
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'c3',
        senderId: _ada,
        senderName: 'Ada Lovelace',
        text: 'Here are the screenshots from this morning.',
        timestamp: now.subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        id: 'c4',
        senderId: _ada,
        senderName: 'Ada Lovelace',
        images: const [_img1, _img2, _img3],
        timestamp: now.subtract(const Duration(minutes: 29)),
        reactions: const [ChatReaction(emoji: '❤️', count: 2)],
      ),
      ChatMessage(
        id: 'c5',
        senderId: _ada,
        senderName: 'Ada Lovelace',
        text: _longText,
        timestamp: now.subtract(const Duration(minutes: 28)),
      ),
      ChatMessage(
        id: 'c6',
        senderId: _me,
        text: 'Thanks! Long-press any bubble to react.',
        timestamp: now.subtract(const Duration(minutes: 10)),
        status: MessageStatus.read,
      ),
      ChatMessage(
        id: 'c7',
        senderId: _me,
        text: 'This one failed to send.',
        timestamp: now.subtract(const Duration(minutes: 9)),
        status: MessageStatus.failed,
      ),
    ];
    _reactionDemo = ChatMessage(
      id: 'r1',
      senderId: _grace,
      senderName: 'Grace Hopper',
      text: 'Tap a reaction to toggle it, long-press to add one.',
      timestamp: now,
      reactions: const [
        ChatReaction(emoji: '👍', count: 3, reactedByMe: true),
        ChatReaction(emoji: '😂'),
      ],
    );
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _updateMessage(String id, ChatMessage Function(ChatMessage) change) {
    setState(() {
      _conversation = [
        for (final m in _conversation) m.id == id ? change(m) : m,
      ];
    });
  }

  void _send() {
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    final id = 'm${_nextId++}';
    setState(() {
      _conversation = [
        ..._conversation,
        ChatMessage(
          id: id,
          senderId: _me,
          text: text,
          timestamp: DateTime.now(),
          status: MessageStatus.sending,
        ),
      ];
    });
    _composer.clear();
    _deliverLater(id);
    _scrollToEnd();
  }

  void _deliverLater(String id) {
    _timers.add(
      Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        _updateMessage(id, (m) => m.copyWith(status: MessageStatus.delivered));
      }),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppDurations.medium,
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _pickReaction(ChatMessage message) async {
    final emoji = await showAppReactionPicker(
      context,
      selected: {
        for (final r in message.reactions)
          if (r.reactedByMe) r.emoji,
      },
    );
    if (emoji == null || !mounted) return;
    if (message.id == _reactionDemo.id) {
      setState(() => _reactionDemo = _reactionDemo.toggleReaction(emoji));
    } else {
      _updateMessage(message.id, (m) => m.toggleReaction(emoji));
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  ChatMessage _msg(
    String text, {
    String sender = _ada,
    MessageStatus status = MessageStatus.read,
    List<Object> images = const [],
    List<ChatReaction> reactions = const [],
  }) {
    return ChatMessage(
      id: text,
      senderId: sender,
      senderName: sender == _ada ? 'Ada Lovelace' : null,
      text: text.isEmpty ? null : text,
      images: images,
      timestamp: DateTime(2026, 1, 1, 9, 41),
      status: status,
      reactions: reactions,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GalleryGroup(
          title: 'Chat bubbles',
          description:
              'AppChatBubble with direction, alignment override, grouping, '
              'status, collapsible text, images, reactions and overrides.',
          children: [
            GalleryItem(
              title: 'Sent & received',
              description: 'Default colors and sides.',
              child: Column(
                children: [
                  AppChatBubble(
                    message: _msg('Hi there! How are you?'),
                    direction: BubbleDirection.received,
                  ),
                  AppChatBubble(
                    message: _msg('Doing great, thanks!', sender: _me),
                    isMe: true,
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Alignment override',
              description:
                  'Sent bubble placed on the start side and received bubble '
                  'on the end side (alignment is independent of direction).',
              child: Column(
                children: [
                  AppChatBubble(
                    message: _msg('Sent, aligned start', sender: _me),
                    isMe: true,
                    alignment: BubbleAlignment.start,
                  ),
                  AppChatBubble(
                    message: _msg('Received, aligned end'),
                    alignment: BubbleAlignment.end,
                    showAvatar: false,
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Grouped messages',
              description:
                  'first / middle / last positions change the corner radii. '
                  'Name shows on the first received bubble, avatar on the last.',
              child: Column(
                children: [
                  for (final (i, p) in BubblePosition.values.skip(1).indexed)
                    AppChatBubble(
                      message: _msg('Received message ${i + 1} (${p.name})'),
                      position: p,
                    ),
                  for (final (i, p) in BubblePosition.values.skip(1).indexed)
                    AppChatBubble(
                      message: _msg(
                        'Sent message ${i + 1} (${p.name})',
                        sender: _me,
                      ),
                      isMe: true,
                      position: p,
                    ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Delivery status',
              description:
                  'sending, sent, delivered, read, failed (with retry).',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final s in MessageStatus.values)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppBubbleStatusIcon(status: s),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              AppBubbleStatusIcon.labelFor(s),
                              style: context.textStyles.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                  for (final s in MessageStatus.values)
                    AppChatBubble(
                      message: _msg(
                        'Status: ${s.name}',
                        sender: _me,
                        status: s,
                      ),
                      isMe: true,
                      onRetry: () => _snack('Retrying…'),
                    ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Timestamp / status hidden',
              child: AppChatBubble(
                message: _msg('No meta information', sender: _me),
                isMe: true,
                showTimestamp: false,
                showStatus: false,
              ),
            ),
            GalleryItem(
              title: 'Collapsible long message',
              description: 'maxLines: 3 with Read more / Show less.',
              child: AppChatBubble(message: _msg(_longText), maxLines: 3),
            ),
            GalleryItem(
              title: 'Image attachments',
              description:
                  'Single image full width; 2+ in a grid; more than 4 shows '
                  '"+N". Tap an image. Offline images show a placeholder.',
              child: Column(
                children: [
                  AppChatBubble(
                    message: _msg('', images: const [_img1]),
                    onImageTap: (i) => _snack('Opened image ${i + 1}'),
                  ),
                  AppChatBubble(
                    message: _msg(
                      'Two photos with a caption',
                      sender: _me,
                      images: const [_img2, _img3],
                    ),
                    isMe: true,
                    onImageTap: (i) => _snack('Opened image ${i + 1}'),
                  ),
                  AppChatBubble(
                    message: _msg(
                      '',
                      images: const [_img1, _img2, _img3, _img4, _img5],
                    ),
                    onImageTap: (i) => _snack('Opened image ${i + 1}'),
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Reactions (interactive)',
              child: AppChatBubble(
                message: _reactionDemo,
                onReactionTap: (e) => setState(
                  () => _reactionDemo = _reactionDemo.toggleReaction(e),
                ),
                onLongPress: () => _pickReaction(_reactionDemo),
              ),
            ),
            GalleryItem(
              title: 'Customization',
              description:
                  'Color, radius, padding and width overrides on one bubble.',
              child: Column(
                children: [
                  AppChatBubble(
                    message: _msg('Tertiary themed bubble', sender: _me),
                    isMe: true,
                    backgroundColor: context.colors.tertiaryContainer,
                    foregroundColor: context.colors.onTertiaryContainer,
                    readStatusColor: context.colors.tertiary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  AppChatBubble(
                    message: _msg(
                      'Success colored, wider (90%) bubble with extra '
                      'padding and a larger avatar.',
                    ),
                    backgroundColor: context.semantic.successContainer,
                    foregroundColor: context.semantic.onSuccessContainer,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    maxWidthFactor: 0.9,
                    avatarRadius: AppSpacing.xl,
                  ),
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Chat subcomponents',
          children: [
            GalleryItem(
              title: 'AppChatAvatar',
              description: 'Initials fallback, icon fallback, color override.',
              child: Wrap(
                spacing: AppSpacing.md,
                children: [
                  const AppChatAvatar(name: 'Ada Lovelace'),
                  const AppChatAvatar(),
                  const AppChatAvatar(
                    name: 'Grace Hopper',
                    imageUrl: 'https://picsum.photos/id/64/100/100',
                  ),
                  AppChatAvatar(
                    name: 'Alan Turing',
                    radius: AppSpacing.xl,
                    backgroundColor: context.colors.tertiary,
                    foregroundColor: context.colors.onTertiary,
                  ),
                ],
              ),
            ),
            const GalleryItem(
              title: 'AppExpandableText',
              child: AppExpandableText(_longText, maxLines: 2),
            ),
            GalleryItem(
              title: 'AppReactionPicker',
              description: 'Inline picker; also used by the bottom sheet.',
              child: AppReactionPicker(
                selected: const {'❤️'},
                onSelected: (e) => _snack('Picked $e'),
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Conversation demo',
          description:
              'AppChatMessageList groups messages, adds date separators and '
              'wires callbacks. Send a message (sending -> delivered), '
              'long-press to react, tap reactions to toggle.',
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                border: Border.all(color: context.colors.outlineVariant),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 420,
                    child: AppChatMessageList(
                      controller: _scroll,
                      messages: _conversation,
                      currentUserId: _me,
                      collapsedMaxLines: 3,
                      onMessageLongPress: _pickReaction,
                      onReactionTap: (m, e) =>
                          _updateMessage(m.id, (x) => x.toggleReaction(e)),
                      onImageTap: (m, i) => _snack('Opened image ${i + 1}'),
                      onRetry: (m) {
                        _updateMessage(
                          m.id,
                          (x) => x.copyWith(status: MessageStatus.sending),
                        );
                        _deliverLater(m.id);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('chat-composer'),
                            controller: _composer,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: 'Type a message',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filled(
                          tooltip: 'Send',
                          onPressed: _send,
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
