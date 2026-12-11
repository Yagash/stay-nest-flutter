import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../../shell/main_drawer.dart';

/// Profile tab: avatar, tabs, photo carousel, image viewer, chips.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static final _photos = [
    for (var i = 1; i <= 5; i++) 'https://picsum.photos/seed/profile$i/800/600',
  ];

  final _interests = <String>['Flutter', 'Design', 'Hiking', 'Photography'];
  bool _following = false;
  bool _loggingOut = false;

  Future<void> _logout() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to use the app.',
      confirmLabel: 'Log out',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _loggingOut = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _loggingOut = false);
    context.go(DemoRoutes.login);
  }

  void _showShareCard() {
    AppModalOverlay.show<void>(
      context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppAvatar(name: 'Alex Morgan', size: AppAvatarSize.xl),
          const SizedBox(height: AppSpacing.md),
          Text('Share profile', style: context.textStyles.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          const Text('example.com/@alex'),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Copy link',
            leadingIcon: Icons.link,
            onPressed: () {
              Navigator.of(context).pop();
              AppToast.show(context, 'Link copied', intent: AppIntent.success);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppHeader(
        title: 'Profile',
        actions: [
          AppButton.icon(
            icon: Icons.share_outlined,
            tooltip: 'Share profile',
            variant: AppButtonVariant.text,
            onPressed: _showShareCard,
          ),
          AppButton.icon(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            variant: AppButtonVariant.text,
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: AppLoadingOverlay(
        isLoading: _loggingOut,
        message: 'Signing out…',
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: AppBadge.dot(
                child: AppAvatar(
                  name: 'Alex Morgan',
                  imageUrl: 'https://picsum.photos/seed/alex/200/200',
                  size: AppAvatarSize.xl,
                  status: AppAvatarStatus.online,
                  onTap: () => AppImageViewer.open(
                    context,
                    images: ['https://picsum.photos/seed/alex/800/800'],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Alex Morgan',
              textAlign: TextAlign.center,
              style: context.textStyles.headlineSmall,
            ),
            Text(
              'Mobile developer · Chennai',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                AppBadge(
                  label: 'Pro member',
                  intent: AppIntent.success,
                  icon: Icons.verified,
                ),
                AppBadge(label: 'Level 7', intent: AppIntent.info),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: _following ? 'Following' : 'Follow',
                    leadingIcon: _following
                        ? Icons.check
                        : Icons.person_add_alt,
                    variant: _following
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.primary,
                    expand: true,
                    onPressed: () => setState(() => _following = !_following),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Message',
                    leadingIcon: Icons.chat_bubble_outline,
                    variant: AppButtonVariant.outlined,
                    expand: true,
                    onPressed: () =>
                        context.go(DemoRoutes.chatConversation('1')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTabs(
              viewHeight: 320,
              tabs: const [
                AppTabItem(label: 'Photos', icon: Icons.photo_library_outlined),
                AppTabItem(label: 'About', icon: Icons.info_outline),
                AppTabItem(
                  label: 'Stats',
                  icon: Icons.bar_chart,
                  badgeCount: 2,
                ),
              ],
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: AppCarousel(
                    height: 260,
                    autoPlay: true,
                    itemCount: _photos.length,
                    itemBuilder: (context, index) => GestureDetector(
                      onTap: () => AppImageViewer.open(
                        context,
                        images: _photos,
                        initialIndex: index,
                      ),
                      child: AppNetworkImage(
                        url: _photos[index],
                        semanticLabel: 'Photo ${index + 1}',
                      ),
                    ),
                  ),
                ),
                _AboutTab(
                  interests: _interests,
                  onRemoveInterest: (i) => setState(() => _interests.remove(i)),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: Column(
                    children: [
                      AppLinearProgress(
                        value: 0.82,
                        label: 'Profile completeness',
                        showPercentage: true,
                      ),
                      SizedBox(height: AppSpacing.lg),
                      AppLinearProgress(
                        value: 0.45,
                        label: 'Weekly goal',
                        showPercentage: true,
                        intent: AppIntent.warning,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Log out',
              leadingIcon: Icons.logout,
              variant: AppButtonVariant.destructive,
              expand: true,
              onPressed: _logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutTab extends StatelessWidget {
  const _AboutTab({required this.interests, required this.onRemoveInterest});

  final List<String> interests;
  final ValueChanged<String> onRemoveInterest;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      children: [
        const AppListTile(
          leading: Icon(Icons.email_outlined),
          title: 'alex@example.com',
          subtitle: 'Email',
        ),
        const AppListTile(
          leading: Icon(Icons.cake_outlined),
          title: 'March 14',
          subtitle: 'Birthday',
        ),
        const AppDivider(label: 'Interests'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final interest in interests)
              AppChip(
                label: interest,
                onDeleted: () => onRemoveInterest(interest),
                deleteTooltip: 'Remove $interest',
              ),
          ],
        ),
      ],
    );
  }
}
