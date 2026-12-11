import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared_widgets.dart';
import '../data/notification_models.dart';
import '../state/notifications_controller.dart';

/// Notification inbox: All / Unread, tap to mark read and open the PG.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  int _tab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    NotificationsScope.read(context).load();
  }

  Future<void> _open(CustomerNotification n) async {
    final controller = NotificationsScope.read(context);
    if (!n.isRead) controller.markRead(n.id);
    final pgId = n.pgId;
    if (pgId != null) context.push(AppRoutes.pgDetail(pgId));
  }

  @override
  Widget build(BuildContext context) {
    final controller = NotificationsScope.watch(context);
    final unread = controller.unreadCount;

    return Scaffold(
      appBar: AppHeader(
        title: 'Notifications',
        actions: [
          if (unread > 0)
            IconButton(
              tooltip: 'Mark all as read',
              icon: const Icon(Icons.done_all),
              onPressed: () {
                controller.markAllRead();
                showAppSnackBar(context, 'All notifications marked as read');
              },
            ),
          IconButton(
            tooltip: 'Notification settings',
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(AppRoutes.notificationPreferences),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              AppTabBar(
                tabs: [
                  const AppTabItem(label: 'All'),
                  AppTabItem(label: 'Unread', badgeCount: unread),
                ],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              Expanded(child: _body(context, controller)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, NotificationsController controller) {
    if (controller.error != null && !controller.isLoaded) {
      return AppErrorState(
        title: 'Could not load notifications',
        message: '${controller.error}',
        onRetry: () => controller.load(force: true),
      );
    }
    if (!controller.isLoaded) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const [
          AppSkeleton.listTile(),
          SizedBox(height: AppSpacing.md),
          AppSkeleton.listTile(),
          SizedBox(height: AppSpacing.md),
          AppSkeleton.listTile(),
        ],
      );
    }
    final items = _tab == 0 ? controller.items : controller.unread;
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_none,
        title: _tab == 0 ? 'No notifications yet' : 'You\'re all caught up',
        message: _tab == 0
            ? 'Save PGs to get updates on beds and prices.'
            : 'No unread notifications.',
      );
    }
    return AppRefreshWrapper(
      onRefresh: () => controller.load(force: true),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) =>
            _NotificationTile(notification: items[i], onTap: _open),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final CustomerNotification notification;
  final ValueChanged<CustomerNotification> onTap;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final colors = context.colors;
    final security = n.category.isTransactional;

    return Semantics(
      label: n.isRead ? null : 'Unread',
      child: InkWell(
        onTap: () => onTap(n),
        child: Container(
          color: n.isRead ? null : colors.primary.withValues(alpha: 0.06),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: security
                    ? context.semantic.infoContainer
                    : colors.secondaryContainer,
                foregroundColor: security
                    ? context.semantic.onInfoContainer
                    : colors.onSecondaryContainer,
                child: Icon(n.category.icon, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: context.textStyles.titleSmall?.copyWith(
                        fontWeight: n.isRead
                            ? FontWeight.w500
                            : FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(n.body, style: context.textStyles.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${n.category.label} · ${formatTimeAgo(n.createdAt)}',
                      style: context.textStyles.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!n.isRead)
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    top: AppSpacing.xs,
                  ),
                  child: AppBadge.dot(semanticLabel: 'Unread'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
