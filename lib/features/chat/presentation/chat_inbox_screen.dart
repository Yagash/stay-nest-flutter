import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../../shell/main_drawer.dart';
import '../data/chat_repository.dart';

/// Chat tab: searchable conversation list.
class ChatInboxScreen extends StatefulWidget {
  const ChatInboxScreen({super.key});

  @override
  State<ChatInboxScreen> createState() => _ChatInboxScreenState();
}

class _ChatInboxScreenState extends State<ChatInboxScreen> {
  String _query = '';
  Set<String> _filter = {'All'};

  @override
  Widget build(BuildContext context) {
    final unreadOnly = _filter.contains('Unread');
    final visible = ChatRepository.conversations.where((c) {
      final matches = c.name.toLowerCase().contains(_query.toLowerCase());
      return matches && (!unreadOnly || c.unread > 0);
    }).toList();

    return Scaffold(
      drawer: const MainDrawer(),
      appBar: const AppHeader(title: 'Chats'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: AppSearchField(
              hint: 'Search conversations',
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppFilterChipGroup<String>(
                options: const ['All', 'Unread'],
                selected: _filter,
                multiSelect: false,
                allowEmpty: false,
                onChanged: (value) => setState(() => _filter = value),
              ),
            ),
          ),
          const AppDivider(),
          Expanded(
            child: visible.isEmpty
                ? AppEmptyState(
                    title: 'No conversations',
                    message: 'Nothing matches "$_query".',
                    icon: Icons.search_off,
                  )
                : ListView.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const AppDivider(indent: 72),
                    itemBuilder: (context, index) {
                      final c = visible[index];
                      return AppListTile(
                        leading: AppAvatar(name: c.name, status: c.status),
                        title: c.name,
                        subtitle: c.lastMessage,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(c.time, style: context.textStyles.bodySmall),
                            if (c.unread > 0) ...[
                              const SizedBox(height: AppSpacing.xs),
                              AppBadge.count(count: c.unread),
                            ],
                          ],
                        ),
                        onTap: () =>
                            context.push(DemoRoutes.chatConversation(c.id)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
