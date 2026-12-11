import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';

class _Notice {
  _Notice(
    this.id,
    this.title,
    this.body,
    this.intent,
    this.time, {
    this.unread = true,
  });
  final int id;
  final String title;
  final String body;
  final AppIntent intent;
  final String time;
  bool unread;
}

/// Inbox of alerts. Shows alerts, tabs, dot badges, toasts and snackbars.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _tab = 0;
  final _items = [
    _Notice(
      1,
      'Payment received',
      '\$249.00 from Priya Sharma',
      AppIntent.success,
      '2m',
    ),
    _Notice(
      2,
      'Low stock',
      'Wireless Mouse has 3 units left',
      AppIntent.warning,
      '1h',
    ),
    _Notice(
      3,
      'Payout failed',
      'Update your bank details',
      AppIntent.error,
      '3h',
    ),
    _Notice(
      4,
      'New feature',
      'Charts now support dark mode',
      AppIntent.info,
      '1d',
      unread: false,
    ),
    _Notice(
      5,
      'Order shipped',
      'Order #1007 is on its way',
      AppIntent.info,
      '2d',
    ),
  ];

  bool _showBanner = true;

  int get _unreadCount => _items.where((n) => n.unread).length;

  void _dismiss(_Notice n) {
    final index = _items.indexOf(n);
    setState(() => _items.remove(n));
    showAppSnackBar(
      context,
      'Notification removed',
      actionLabel: 'Undo',
      onAction: () => setState(() => _items.insert(index, n)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _tab == 0 ? _items : _items.where((n) => n.unread).toList();

    return Scaffold(
      appBar: AppHeader(
        title: 'Notifications',
        actions: [
          AppButton(
            label: 'Mark all read',
            variant: AppButtonVariant.text,
            onPressed: _unreadCount == 0
                ? null
                : () {
                    setState(() {
                      for (final n in _items) {
                        n.unread = false;
                      }
                    });
                    AppToast.show(
                      context,
                      'All caught up!',
                      intent: AppIntent.success,
                    );
                  },
          ),
        ],
        bottom: AppTabBar(
          selectedIndex: _tab,
          onChanged: (i) => setState(() => _tab = i),
          tabs: [
            const AppTabItem(label: 'All'),
            AppTabItem(label: 'Unread', badgeCount: _unreadCount),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (_showBanner) ...[
            AppAlert(
              intent: AppIntent.warning,
              title: 'Action needed',
              message:
                  'Verify your business details to keep receiving payouts.',
              actionLabel: 'Verify',
              onAction: () => showAppAlertDialog(
                context,
                title: 'Verification',
                message: 'This would open the verification flow.',
              ),
              onDismiss: () => setState(() => _showBanner = false),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (visible.isEmpty)
            const AppEmptyState(
              title: 'No notifications',
              message: "You're all caught up.",
              icon: Icons.notifications_off_outlined,
            )
          else
            for (final n in visible)
              AppListTile(
                leading: AppBadge.dot(
                  isVisible: n.unread,
                  child: Icon(
                    n.intent.icon,
                    color: context.semantic.forIntent(n.intent).main,
                  ),
                ),
                title: n.title,
                subtitle: n.body,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(n.time, style: context.textStyles.bodySmall),
                    AppButton.icon(
                      icon: Icons.close,
                      tooltip: 'Remove ${n.title}',
                      variant: AppButtonVariant.text,
                      size: AppButtonSize.small,
                      onPressed: () => _dismiss(n),
                    ),
                  ],
                ),
                onTap: () => setState(() => n.unread = false),
              ),
        ],
      ),
    );
  }
}
