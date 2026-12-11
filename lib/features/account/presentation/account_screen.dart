import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../../alerts/state/notifications_controller.dart';
import '../../discovery/state/saved_pgs_controller.dart';
import '../../session/state/session_controller.dart';

/// Account tab: profile, shortcuts, settings, help and sign out.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Sign out?',
      message: 'You can sign back in with Google any time.',
      confirmLabel: 'Sign out',
    );
    if (!ok || !context.mounted) return;
    SavedPgsScope.read(context).clear();
    await SessionScope.read(context).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionScope.watch(context).user;
    final saved = SavedPgsScope.watch(context).count;
    final unread = NotificationsScope.watch(context).unreadCount;

    return Scaffold(
      appBar: const AppHeader(title: 'Account'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg).withNavInset(context),
            children: [
              if (user != null)
                AppCard(
                  variant: AppCardVariant.outlined,
                  child: Row(
                    children: [
                      AppAvatar(
                        name: user.name,
                        imageUrl: user.photoUrl,
                        size: AppAvatarSize.lg,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: context.textStyles.titleLarge,
                            ),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            const AppBadge(
                              label: 'Signed in with Google',
                              icon: Icons.verified_user_outlined,
                              intent: AppIntent.success,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              _Group(
                children: [
                  AppListTile(
                    leading: const Icon(Icons.favorite_border),
                    title: 'Saved PGs',
                    trailing: _CountTrailing(count: saved),
                    onTap: () => context.go(AppRoutes.saved),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: 'Notifications',
                    trailing: _CountTrailing(count: unread, highlight: true),
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.tune),
                    title: 'Notification settings',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        context.push(AppRoutes.notificationPreferences),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _Group(
                children: [
                  AppListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: 'Appearance',
                    subtitle: 'Light, dark or system theme',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.help_outline),
                    title: 'Help & support',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showAppAlertDialog(
                      context,
                      title: 'Help & support',
                      message:
                          'Questions about a listing or your account? '
                          'Write to support@staynest.app and we\'ll reply '
                          'within one working day.',
                      intent: AppIntent.info,
                    ),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.info_outline),
                    title: 'About StayNest',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'StayNest',
                      applicationVersion: '1.0.0',
                      applicationIcon: const AppLogo(
                        variant: AppLogoVariant.appIcon,
                        height: 48,
                      ),
                      applicationLegalese: 'PG discovery for India.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _Group(
                title: 'Developer',
                children: [
                  AppListTile(
                    leading: const Icon(Icons.widgets_outlined),
                    title: 'Component gallery',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.gallery),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.route_outlined),
                    title: 'All screens',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.screens),
                  ),
                  AppListTile(
                    leading: const Icon(Icons.science_outlined),
                    title: 'Template demo app',
                    subtitle: 'Original starter screens (shop, chat…)',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(DemoRoutes.dashboard),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Sign out',
                leadingIcon: Icons.logout,
                variant: AppButtonVariant.outlined,
                expand: true,
                onPressed: () => _signOut(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children, this.title});
  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              title!,
              style: context.textStyles.titleSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
        AppCard(
          variant: AppCardVariant.outlined,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _CountTrailing extends StatelessWidget {
  const _CountTrailing({required this.count, this.highlight = false});
  final int count;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count > 0)
          highlight
              ? AppBadge.count(count: count)
              : Text('$count', style: context.textStyles.labelLarge),
        const SizedBox(width: AppSpacing.xs),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}
