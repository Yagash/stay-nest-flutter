import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../shared_widgets.dart';

/// One entry in the screen directory.
class ScreenEntry {
  const ScreenEntry(this.title, this.route, this.icon, this.widgets);

  final String title;
  final String route;
  final IconData icon;

  /// Library widgets this screen uses — handy when testing a component.
  final List<String> widgets;
}

/// Every route in the app (StayNest first, then the template demo), with
/// the widgets it exercises.
/// Also used by the route tests, so a new screen only needs adding here.
const screenEntries = <ScreenEntry>[
  // ── StayNest customer app ──
  ScreenEntry('Welcome / sign in', AppRoutes.welcome, Icons.login, [
    'AppLogo',
    'AppCarousel (autoplay)',
    'AppButton (loading)',
    'SessionController',
  ]),
  ScreenEntry('Home', AppRoutes.home, Icons.home_outlined, [
    'AppHeader',
    'AppBadge.count',
    'AppChip',
    'AppAlert',
    'PgCard',
    'AppResponsiveGrid',
    'AppSkeleton',
    'AppErrorState',
    'AppRefreshWrapper',
    'AppAdaptiveScaffold',
  ]),
  ScreenEntry('Search', AppRoutes.search, Icons.search, [
    'AppSearchField',
    'AppFilterChip',
    'AppFilterChipGroup',
    'AppRangeSlider',
    'AppSwitch',
    'showAppActionSheet',
    'AppEmptyState',
  ]),
  ScreenEntry('PG details', '/pg/pg_1001', Icons.apartment_outlined, [
    'SliverAppBar + AppCarousel',
    'AppTabBar',
    'AvailabilityBar',
    'BedPill',
    'AppExpandableText',
    'showAppBottomSheet',
    'AppToast',
  ]),
  ScreenEntry('Saved', AppRoutes.saved, Icons.favorite_border, [
    'SavedPgsController',
    'AppEmptyState',
  ]),
  ScreenEntry('Account', AppRoutes.account, Icons.person_outline, [
    'AppAvatar',
    'AppListTile',
    'showAppConfirmDialog',
    'showAboutDialog',
  ]),
  ScreenEntry(
    'Notifications',
    AppRoutes.notifications,
    Icons.notifications_outlined,
    ['AppTabBar', 'AppBadge.dot', 'showAppSnackBar', 'AppEmptyState'],
  ),
  ScreenEntry(
    'Notification settings',
    AppRoutes.notificationPreferences,
    Icons.tune,
    ['AppSwitch', 'AppListTile', 'AppBadge'],
  ),
  // ── Template demo (/demo) ──
  ScreenEntry(
    'Demo: Dashboard',
    DemoRoutes.dashboard,
    Icons.dashboard_outlined,
    [
      'AppHeader',
      'AppBadge',
      'AppTooltip',
      'AppBreadcrumbs',
      'AppAlert',
      'AppResponsiveGrid',
      'AppCard',
      'AppCircularProgress',
      'AppLinearProgress',
      'AppAreaChart',
      'AppBarChart',
      'AppPieChart',
      'AppStepProgress',
      'AppSkeleton',
      'AppErrorState',
      'AppRefreshWrapper',
      'AppAdaptiveScaffold',
      'AppDrawer',
    ],
  ),
  ScreenEntry('Demo: Shop', DemoRoutes.shop, Icons.storefront_outlined, [
    'Product list (setState practice)',
    'Cart badge',
  ]),
  ScreenEntry(
    'Demo: Product detail',
    '/demo/shop/products/2',
    Icons.inventory_2_outlined,
    ['QuantitySelector', 'SnackBar'],
  ),
  ScreenEntry('Demo: Cart', DemoRoutes.cart, Icons.shopping_cart_outlined, [
    'Shared cart state',
  ]),
  ScreenEntry('Demo: Chat inbox', DemoRoutes.chat, Icons.chat_bubble_outline, [
    'AppSearchField',
    'AppFilterChipGroup',
    'AppListTile',
    'AppAvatar',
    'AppBadge.count',
    'AppDivider',
    'AppEmptyState',
  ]),
  ScreenEntry('Demo: Chat conversation', '/demo/chat/1', Icons.forum_outlined, [
    'AppChatMessageList',
    'AppChatBubble',
    'Reactions',
    'AppExpandableText',
    'AppBubbleImages',
    'AppImageViewer',
    'showAppReactionPicker',
    'AppTextField',
    'AppButton.icon',
    'AppToast',
  ]),
  ScreenEntry('Demo: Profile', DemoRoutes.profile, Icons.person_outline, [
    'AppAvatar',
    'AppBadge.dot',
    'AppButton',
    'AppTabs',
    'AppCarousel',
    'AppNetworkImage',
    'AppImageViewer',
    'AppChip',
    'AppModalOverlay',
    'AppLoadingOverlay',
    'showAppConfirmDialog',
  ]),
  ScreenEntry('Demo: Orders', DemoRoutes.orders, Icons.receipt_long_outlined, [
    'AppDataTable (sortable, selectable)',
    'AppPagination',
    'AppPaginationController',
    'AppSearchField',
    'AppFilterChipGroup',
    'showAppBottomSheet',
    'showAppConfirmDialog',
    'AppLoadingOverlay.runWithLoading',
    'showAppSnackBar',
    'AppEmptyState',
    'AppErrorState',
  ]),
  ScreenEntry(
    'Demo: Notifications',
    DemoRoutes.notifications,
    Icons.notifications_outlined,
    [
      'AppTabBar',
      'AppAlert',
      'AppBadge.dot',
      'AppListTile',
      'showAppSnackBar (undo)',
      'AppToast',
      'showAppAlertDialog',
    ],
  ),
  ScreenEntry(
    'Settings (appearance)',
    AppRoutes.settings,
    Icons.settings_outlined,
    [
      'ThemeController',
      'AppRadioGroup',
      'AppFilterChip',
      'AppSlider',
      'AppSwitch',
      'showAppActionSheet',
      'AppTooltip',
    ],
  ),
  ScreenEntry('Demo: Login', DemoRoutes.login, Icons.login, [
    'Form',
    'AppTextField',
    'AppPasswordField',
    'AppValidators',
    'AppCheckbox',
    'AppButton (loading)',
    'AppDivider',
  ]),
  ScreenEntry('Demo: Register', DemoRoutes.register, Icons.person_add_alt, [
    'AppStepProgress',
    'AppTextField.multiline',
    'AppPasswordField (strength)',
    'AppDropdown',
    'AppDatePickerField',
    'AppTimePickerField',
    'AppRadioGroup',
    'AppSlider',
    'AppRangeSlider',
    'AppCheckboxFormField',
  ]),
  ScreenEntry('Component gallery', AppRoutes.gallery, Icons.palette_outlined, [
    'Every component, every variant',
  ]),
  ScreenEntry(
    'Not found page',
    '/this-page-does-not-exist',
    Icons.explore_off_outlined,
    ['errorBuilder', 'AppErrorState'],
  ),
];

class ScreensIndexScreen extends StatelessWidget {
  const ScreensIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(
        title: 'All screens',
        subtitle: 'Tap a screen to open its route',
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: screenEntries.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final e = screenEntries[index];
          return AppCard(
            variant: AppCardVariant.outlined,
            leading: Icon(e.icon, color: context.colors.primary),
            title: e.title,
            subtitle: e.route,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(e.route),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [for (final w in e.widgets) AppBadge(label: w)],
            ),
          );
        },
      ),
    );
  }
}
