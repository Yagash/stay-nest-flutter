import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';
import '../data/chat_repository.dart';

/// One conversation. Demonstrates the chat bubble widgets end to end.
class ChatConversationScreen extends StatefulWidget {
  const ChatConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  final _timers = <Timer>[];
  late final Conversation? _conversation = ChatRepository.byId(
    widget.conversationId,
  );
  late List<ChatMessage> _messages = _conversation == null
      ? []
      : ChatRepository.messagesFor(_conversation);
  var _nextId = 100;

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Open at the newest message, like every chat app.
    _scrollToBottom(animate: false);
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(
          end,
          duration: AppDurations.medium,
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(end);
      }
    });
  }

  void _replace(ChatMessage updated) {
    setState(
      () => _messages = [
        for (final m in _messages) m.id == updated.id ? updated : m,
      ],
    );
  }

  void _send() {
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    final message = ChatMessage(
      id: 'local${_nextId++}',
      senderId: ChatRepository.currentUserId,
      timestamp: DateTime.now(),
      text: text,
      status: MessageStatus.sending,
    );
    setState(() => _messages = [..._messages, message]);
    _composer.clear();
    _scrollToBottom();
    // Pretend the server confirms delivery shortly after.
    _timers.add(
      Timer(const Duration(milliseconds: 800), () {
        if (mounted) {
          _replace(message.copyWith(status: MessageStatus.delivered));
        }
      }),
    );
  }

  Future<void> _react(ChatMessage message) async {
    final emoji = await showAppReactionPicker(context);
    if (emoji != null) _replace(message.toggleReaction(emoji));
  }

  @override
  Widget build(BuildContext context) {
    final c = _conversation;
    if (c == null) {
      return Scaffold(
        appBar: const AppHeader(title: 'Chat'),
        body: AppEmptyState(
          title: 'Conversation not found',
          icon: Icons.forum_outlined,
          actionLabel: 'Back',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    return Scaffold(
      appBar: AppHeader(
        titleWidget: Row(
          children: [
            AppAvatar(name: c.name, status: c.status, size: AppAvatarSize.sm),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          AppButton.icon(
            icon: Icons.call_outlined,
            tooltip: 'Call',
            variant: AppButtonVariant.text,
            onPressed: () => AppToast.show(context, 'Calling ${c.name}…'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: AppChatMessageList(
              messages: _messages,
              currentUserId: ChatRepository.currentUserId,
              controller: _scroll,
              collapsedMaxLines: 3,
              onMessageLongPress: _react,
              onReactionTap: (m, emoji) => _replace(m.toggleReaction(emoji)),
              onImageTap: (m, index) => AppImageViewer.open(
                context,
                images: m.images,
                initialIndex: index,
              ),
              onRetry: (m) {
                _replace(m.copyWith(status: MessageStatus.sending));
                _timers.add(
                  Timer(const Duration(milliseconds: 800), () {
                    if (mounted) {
                      _replace(m.copyWith(status: MessageStatus.sent));
                    }
                  }),
                );
              },
            ),
          ),
          const AppDivider(spacing: 0),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _composer,
                      hint: 'Message',
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppButton.icon(
                    icon: Icons.send,
                    tooltip: 'Send',
                    variant: AppButtonVariant.primary,
                    onPressed: _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
