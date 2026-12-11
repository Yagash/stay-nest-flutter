import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';
import '../data/notification_models.dart';
import '../state/notifications_controller.dart';

/// What the customer wants to be notified about, and on which channels.
/// Push is the only channel in the first release; others are shown as
/// "coming soon". Account & security messages can't be turned off.
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    NotificationsScope.read(context).load();
  }

  Future<void> _set(NotificationCategory c, bool enabled) async {
    try {
      await NotificationsScope.read(context).setEnabled(c, enabled);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Could not update. Try again.',
        intent: AppIntent.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = NotificationsScope.watch(context);

    return Scaffold(
      appBar: const AppHeader(title: 'Notification settings'),
      body: !controller.isLoaded
          ? const Center(child: AppLoader())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    const _Section('What to notify me about'),
                    for (final c in NotificationCategory.values)
                      _CategoryRow(
                        category: c,
                        enabled: controller.isEnabled(c),
                        onChanged: (v) => _set(c, v),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    const _Section('How to reach me'),
                    for (final ch in NotificationChannel.values)
                      AppListTile(
                        leading: Icon(ch.icon),
                        title: ch.label,
                        subtitle: ch.isAvailable
                            ? 'On for this device'
                            : 'Coming soon',
                        enabled: ch.isAvailable,
                        trailing: ch.isAvailable
                            ? const AppBadge(
                                label: 'On',
                                intent: AppIntent.success,
                              )
                            : const AppBadge(label: 'Soon'),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'We never include passwords or personal details in '
                      'notifications. You can also turn notifications off '
                      'in your phone\'s settings.',
                      style: context.textStyles.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      title,
      style: context.textStyles.titleSmall?.copyWith(
        color: context.colors.primary,
      ),
    ),
  );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.enabled,
    required this.onChanged,
  });

  final NotificationCategory category;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final locked = category.isTransactional;
    final soon = !category.isAvailable;
    final subtitle = locked
        ? '${category.description}. Always on for your security.'
        : soon
        ? '${category.description}. Coming soon.'
        : category.description;

    if (locked) {
      return AppListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        title: category.label,
        subtitle: subtitle,
        trailing: const AppBadge(
          label: 'Always on',
          icon: Icons.lock_outline,
          intent: AppIntent.info,
        ),
      );
    }
    return AppSwitch(
      label: category.label,
      subtitle: subtitle,
      value: enabled,
      enabled: !locked && !soon,
      onChanged: onChanged,
    );
  }
}
