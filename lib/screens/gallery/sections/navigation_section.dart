import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/data/app_data_table.dart';
import '../../../shared/widgets/data/app_refresh_wrapper.dart';
import '../../../shared/widgets/drawers/app_drawer.dart';
import '../../../shared/widgets/drawers/app_drawer_header.dart';
import '../../../shared/widgets/layout/app_responsive_builder.dart';
import '../../../shared/widgets/layout/app_responsive_grid.dart';
import '../../../shared/widgets/layout/app_responsive_layout.dart';
import '../../../shared/widgets/navigation/app_adaptive_scaffold.dart';
import '../../../shared/widgets/navigation/app_bottom_nav_bar.dart';
import '../../../shared/widgets/navigation/app_breadcrumbs.dart';
import '../../../shared/widgets/navigation/app_header.dart';
import '../../../shared/widgets/navigation/app_nav_item.dart';
import '../../../shared/widgets/navigation/app_navigation_rail.dart';
import '../../../shared/widgets/navigation/app_tabs.dart';
import '../gallery_layout.dart';

const _navItems = [
  AppNavItem(
    id: 'home',
    route: '/home',
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
  ),
  AppNavItem(
    id: 'inbox',
    route: '/inbox',
    label: 'Inbox',
    icon: Icons.inbox_outlined,
    selectedIcon: Icons.inbox,
    badgeCount: 4,
  ),
  AppNavItem(
    id: 'stats',
    route: '/stats',
    label: 'Stats',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
  ),
  AppNavItem(
    id: 'settings',
    route: '/settings',
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    tooltip: 'App settings',
  ),
];

/// Same items as [_navItems], grouped for the drawer (flat indexes match).
final _navSections = [
  AppNavSection(items: _navItems.sublist(0, 3)),
  AppNavSection(title: 'Preferences', items: _navItems.sublist(3)),
];

String _time(DateTime t) =>
    [t.hour, t.minute, t.second].map((v) => '$v'.padLeft(2, '0')).join(':');

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Gallery section for navigation, data and layout components.
class NavigationGallerySection extends StatefulWidget {
  const NavigationGallerySection({super.key});

  @override
  State<NavigationGallerySection> createState() =>
      _NavigationGallerySectionState();
}

class _NavigationGallerySectionState extends State<NavigationGallerySection> {
  /// Shared selection driving bottom nav, rail, drawer and adaptive scaffold.
  final _navIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _navIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _HeaderDemos(),
        _NavDemos(navIndex: _navIndex),
        _AdaptiveDemo(navIndex: _navIndex),
        const _TabsDemos(),
        const _BreadcrumbDemos(),
        const _DataTableDemos(),
        const _RefreshDemos(),
        const _ResponsiveDemos(),
      ],
    );
  }
}

// ---------------------------------------------------------------- Headers --

class _HeaderDemos extends StatefulWidget {
  const _HeaderDemos();

  @override
  State<_HeaderDemos> createState() => _HeaderDemosState();
}

class _HeaderDemosState extends State<_HeaderDemos> {
  int _tab = 0;

  Widget _frame(PreferredSizeWidget header, {Decoration? decoration}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: DecoratedBox(
        decoration:
            decoration ??
            BoxDecoration(
              border: Border.all(color: context.colors.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
        child: SizedBox(height: header.preferredSize.height, child: header),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final back = IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => _toast(context, 'Back pressed'),
    );
    final more = IconButton(
      tooltip: 'More options',
      icon: const Icon(Icons.more_vert),
      onPressed: () => _toast(context, 'More pressed'),
    );
    return GalleryGroup(
      title: 'Header (AppHeader)',
      description:
          'PreferredSizeWidget app bar with standard / large / transparent '
          'variants. Shown inline here; in apps pass it to Scaffold.appBar.',
      children: [
        GalleryItem(
          title: 'Standard',
          child: _frame(
            const AppHeader(title: 'Inbox', automaticallyImplyLeading: false),
          ),
        ),
        GalleryItem(
          title: 'Subtitle, back button, search slot, actions',
          child: _frame(
            AppHeader(
              title: 'Messages',
              subtitle: '3 unread',
              leading: back,
              onSearch: () => _toast(context, 'Search pressed'),
              actions: [more],
            ),
          ),
        ),
        GalleryItem(
          title: 'Large',
          child: _frame(
            AppHeader(
              title: 'Library',
              subtitle: 'All your saved items',
              variant: AppHeaderVariant.large,
              automaticallyImplyLeading: false,
              actions: [more],
            ),
          ),
        ),
        GalleryItem(
          title: 'Transparent (over a colored area)',
          child: _frame(
            AppHeader(
              title: 'Gallery',
              centerTitle: true,
              variant: AppHeaderVariant.transparent,
              foregroundColor: colors.onPrimaryContainer,
              leading: back,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primaryContainer, colors.tertiaryContainer],
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'With tabs (AppTabBar as bottom)',
          child: _frame(
            AppHeader(
              title: 'Orders',
              automaticallyImplyLeading: false,
              bottom: AppTabBar(
                tabs: const [
                  AppTabItem(label: 'Open', badgeCount: 2),
                  AppTabItem(label: 'Shipped'),
                  AppTabItem(label: 'Closed'),
                ],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'Customized colors',
          child: _frame(
            AppHeader(
              title: 'Custom header',
              automaticallyImplyLeading: false,
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              onSearch: () => _toast(context, 'Search pressed'),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Navigation --

class _NavDemos extends StatelessWidget {
  const _NavDemos({required this.navIndex});

  final ValueNotifier<int> navIndex;

  void _openDrawerPage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<int>(
          valueListenable: navIndex,
          builder: (context, index, _) => Scaffold(
            appBar: const AppHeader(title: 'Drawer in a Scaffold'),
            drawer: AppDrawer(
              header: const AppDrawerHeader(
                title: 'Jane Doe',
                subtitle: 'jane@example.com',
                avatar: CircleAvatar(child: Text('JD')),
              ),
              sections: _navSections,
              selectedIndex: index,
              onSelected: (i) => navIndex.value = i,
            ),
            body: Center(child: Text('Selected: ${_navItems[index].label}')),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: navIndex,
      builder: (context, index, _) {
        void select(int i) => navIndex.value = i;
        final colors = context.colors;
        return GalleryGroup(
          title: 'Navigation (shared AppNavItem list)',
          description:
              'Bottom bar, rail and drawer all use the same items and the same '
              'selected index — select in one and the others follow.',
          children: [
            Text(
              'Selected: ${_navItems[index].label} (${_navItems[index].route})',
              style: context.textStyles.titleSmall,
            ),
            GalleryItem(
              title: 'AppBottomNavBar',
              child: AppBottomNavBar(
                items: _navItems,
                selectedIndex: index,
                onSelected: select,
              ),
            ),
            GalleryItem(
              title: 'AppBottomNavBar — selected labels only, custom indicator',
              child: AppBottomNavBar(
                items: _navItems,
                selectedIndex: index,
                onSelected: select,
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                indicatorColor: colors.tertiaryContainer,
              ),
            ),
            GalleryItem(
              title: 'AppNavigationRail (toggle extended, leading/trailing)',
              child: SizedBox(
                height: 440,
                child: Row(
                  children: [
                    AppNavigationRail(
                      items: _navItems,
                      selectedIndex: index,
                      onSelected: select,
                      showExtendToggle: true,
                      leading: FloatingActionButton.small(
                        heroTag: null,
                        tooltip: 'Compose',
                        onPressed: () => _toast(context, 'Compose pressed'),
                        child: const Icon(Icons.edit),
                      ),
                      trailing: IconButton(
                        tooltip: 'Help',
                        icon: const Icon(Icons.help_outline),
                        onPressed: () => _toast(context, 'Help pressed'),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Selected: ${_navItems[index].label}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            GalleryItem(
              title:
                  'AppNavigationRail — icon-only with tooltips, custom colors',
              child: SizedBox(
                height: 320,
                child: Row(
                  children: [
                    AppNavigationRail(
                      items: _navItems,
                      selectedIndex: index,
                      onSelected: select,
                      labelType: NavigationRailLabelType.none,
                      backgroundColor: colors.surfaceContainerLow,
                      indicatorColor: colors.tertiaryContainer,
                    ),
                  ],
                ),
              ),
            ),
            GalleryItem(
              title: 'AppDrawer inline (sections, header, footer)',
              child: Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  SizedBox(
                    width: 304,
                    height: 440,
                    child: AppDrawer(
                      header: const AppDrawerHeader(
                        title: 'Jane Doe',
                        subtitle: 'jane@example.com',
                        avatar: CircleAvatar(child: Text('JD')),
                      ),
                      sections: _navSections,
                      selectedIndex: index,
                      onSelected: select,
                      footer: ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Sign out'),
                        onTap: () => _toast(context, 'Sign out pressed'),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 304,
                    height: 440,
                    child: AppDrawer(
                      items: _navItems,
                      selectedIndex: index,
                      onSelected: select,
                      header: AppDrawerHeader(
                        title: 'Custom colors',
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                      ),
                      selectedColor: colors.tertiaryContainer,
                      selectedForegroundColor: colors.onTertiaryContainer,
                      backgroundColor: colors.surfaceContainerLow,
                    ),
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'AppDrawer in a real Scaffold',
              description: 'Opens a page; tap the menu button to open it.',
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: () => _openDrawerPage(context),
                  icon: const Icon(Icons.menu),
                  label: const Text('Open drawer demo'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// --------------------------------------------------------------- Adaptive --

class _AdaptiveDemo extends StatefulWidget {
  const _AdaptiveDemo({required this.navIndex});

  final ValueNotifier<int> navIndex;

  @override
  State<_AdaptiveDemo> createState() => _AdaptiveDemoState();
}

class _AdaptiveDemoState extends State<_AdaptiveDemo> {
  ScreenSize _size = ScreenSize.mobile;

  static const _widths = {
    ScreenSize.mobile: 380.0,
    ScreenSize.tablet: 760.0,
    ScreenSize.desktop: 1100.0,
  };

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'AppAdaptiveScaffold',
      description:
          'Bottom bar on mobile, rail on tablet, extended rail on desktop — '
          'chosen from the space it gets.',
      children: [
        GalleryItem(
          title: 'Preview width',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<ScreenSize>(
                segments: const [
                  ButtonSegment(
                    value: ScreenSize.mobile,
                    label: Text('Mobile'),
                    icon: Icon(Icons.phone_android),
                  ),
                  ButtonSegment(
                    value: ScreenSize.tablet,
                    label: Text('Tablet'),
                    icon: Icon(Icons.tablet),
                  ),
                  ButtonSegment(
                    value: ScreenSize.desktop,
                    label: Text('Desktop'),
                    icon: Icon(Icons.desktop_windows),
                  ),
                ],
                selected: {_size},
                onSelectionChanged: (s) => setState(() => _size = s.first),
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: context.colors.outlineVariant),
                  ),
                  child: SizedBox(
                    width: _widths[_size],
                    height: 420,
                    child: ValueListenableBuilder<int>(
                      valueListenable: widget.navIndex,
                      builder: (context, index, _) => AppAdaptiveScaffold(
                        items: _navItems,
                        selectedIndex: index,
                        onSelected: (i) => widget.navIndex.value = i,
                        showRailExtendToggle: true,
                        appBar: AppHeader(
                          title: _navItems[index].label,
                          automaticallyImplyLeading: false,
                        ),
                        body: Center(
                          child: Text(
                            '${_navItems[index].label} page\n'
                            '(${_size.name} layout)',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------- Tabs --

class _TabsDemos extends StatefulWidget {
  const _TabsDemos();

  @override
  State<_TabsDemos> createState() => _TabsDemosState();
}

class _TabsDemosState extends State<_TabsDemos> {
  int _controlled = 0;
  int _tabCount = 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dynamicTabs = [
      for (var i = 0; i < _tabCount; i++)
        AppTabItem(label: 'Category ${i + 1}'),
    ];
    Widget view(String text, IconData icon) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon), Text(text)],
      ),
    );
    return GalleryGroup(
      title: 'Tabs (AppTabs)',
      description:
          'One component: view mode (children) or controlled mode '
          '(selectedIndex + onChanged).',
      children: [
        GalleryItem(
          title: 'Primary, with views, icons and badges (swipe or tap)',
          child: AppTabs(
            viewHeight: 140,
            tabs: const [
              AppTabItem(label: 'Chats', icon: Icons.chat_bubble_outline),
              AppTabItem(
                label: 'Calls',
                icon: Icons.call_outlined,
                badgeCount: 3,
              ),
              AppTabItem(label: 'People', icon: Icons.people_outline),
            ],
            children: [
              view('Chats view', Icons.chat_bubble_outline),
              view('Calls view', Icons.call_outlined),
              view('People view', Icons.people_outline),
            ],
          ),
        ),
        GalleryItem(
          title: 'Secondary, scrollable, controlled — tab count can change',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTabs(
                tabs: dynamicTabs,
                selectedIndex: _controlled.clamp(0, _tabCount - 1),
                onChanged: (i) => setState(() => _controlled = i),
                variant: AppTabsVariant.secondary,
                isScrollable: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Showing content for Category ${_controlled + 1}'),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  OutlinedButton(
                    onPressed: _tabCount < 8
                        ? () => setState(() => _tabCount++)
                        : null,
                    child: const Text('Add tab'),
                  ),
                  OutlinedButton(
                    onPressed: _tabCount > 1
                        ? () => setState(() {
                            _tabCount--;
                            _controlled = _controlled.clamp(0, _tabCount - 1);
                          })
                        : null,
                    child: const Text('Remove tab'),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Customized colors',
          child: AppTabs(
            viewHeight: 80,
            backgroundColor: colors.surfaceContainerHigh,
            indicatorColor: colors.tertiary,
            labelColor: colors.tertiary,
            tabs: const [
              AppTabItem(label: 'Day'),
              AppTabItem(label: 'Week', badgeCount: 5),
              AppTabItem(label: 'Month'),
            ],
            children: [
              view('Daily', Icons.today),
              view('Weekly', Icons.view_week),
              view('Monthly', Icons.calendar_month),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ Breadcrumbs --

class _BreadcrumbDemos extends StatelessWidget {
  const _BreadcrumbDemos();

  @override
  Widget build(BuildContext context) {
    AppBreadcrumb crumb(String label, {IconData? icon}) => AppBreadcrumb(
      label: label,
      icon: icon,
      onTap: () => _toast(context, 'Navigate to $label'),
    );
    final long = [
      crumb('Home', icon: Icons.home_outlined),
      crumb('Catalog'),
      crumb('Clothing'),
      crumb('Men'),
      crumb('Shoes'),
      const AppBreadcrumb(label: 'Running shoes'),
    ];
    return GalleryGroup(
      title: 'Breadcrumbs (AppBreadcrumbs)',
      description: 'The last crumb is the current page (not tappable).',
      children: [
        GalleryItem(
          title: 'Short',
          child: AppBreadcrumbs(
            items: [
              crumb('Home', icon: Icons.home_outlined),
              crumb('Settings'),
              const AppBreadcrumb(label: 'Profile'),
            ],
          ),
        ),
        GalleryItem(
          title: 'Collapsed (maxItems: 3) — tap "…" for hidden pages',
          child: AppBreadcrumbs(items: long, maxItems: 3),
        ),
        GalleryItem(
          title: 'Full trail, wraps on narrow widths',
          child: AppBreadcrumbs(items: long),
        ),
        GalleryItem(
          title: 'Horizontal scroll + custom separator and colors',
          child: AppBreadcrumbs(
            items: long,
            overflow: AppBreadcrumbsOverflow.scroll,
            separator: Text('/', style: context.textStyles.bodyMedium),
            linkColor: context.colors.tertiary,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Data table --

class _User {
  const _User(this.name, this.role, this.age, this.active);

  final String name;
  final String role;
  final int age;
  final bool active;
}

const _users = [
  _User('Alice Johnson', 'Admin', 34, true),
  _User('Bob Smith', 'Editor', 28, true),
  _User('Carla Gomez', 'Viewer', 45, false),
  _User('Deepak Rao', 'Editor', 31, true),
  _User('Emma Brown', 'Admin', 39, false),
  _User('Farid Khan', 'Viewer', 23, true),
  _User('Grace Lee', 'Editor', 52, true),
  _User('Hiro Tanaka', 'Viewer', 27, false),
];

class _DataTableDemos extends StatefulWidget {
  const _DataTableDemos();

  @override
  State<_DataTableDemos> createState() => _DataTableDemosState();
}

class _DataTableDemosState extends State<_DataTableDemos> {
  bool _loading = false;
  bool _empty = false;
  bool _striped = true;
  int _selected = 0;

  // Controlled (server-side style) sorting demo.
  List<_User> _serverRows = _users;

  List<AppDataColumn<_User>> _columns(BuildContext context) => [
    AppDataColumn<_User>(
      label: 'Name',
      valueGetter: (u) => u.name,
      sortValue: (u) => u.name,
    ),
    AppDataColumn<_User>(
      label: 'Role',
      valueGetter: (u) => u.role,
      sortValue: (u) => u.role,
    ),
    AppDataColumn<_User>(
      label: 'Age',
      numeric: true,
      tooltip: 'Age in years',
      valueGetter: (u) => u.age,
      sortValue: (u) => u.age,
    ),
    AppDataColumn<_User>(
      label: 'Status',
      sortComparator: (a, b) => (a.active ? 0 : 1) - (b.active ? 0 : 1),
      cellBuilder: (context, u) {
        final c = context.semantic.forIntent(
          u.active ? AppIntent.success : AppIntent.warning,
        );
        return Chip(
          label: Text(u.active ? 'Active' : 'Inactive'),
          backgroundColor: c.container,
          labelStyle: context.textStyles.labelMedium?.copyWith(
            color: c.onContainer,
          ),
          side: BorderSide.none,
          visualDensity: VisualDensity.compact,
        );
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final columns = _columns(context);
    return GalleryGroup(
      title: 'Data table (AppDataTable)',
      description:
          'Sortable, selectable, striped, with loading and empty states. '
          'Scrolls horizontally on narrow widths.',
      children: [
        GalleryItem(
          title: 'Users — tap headers to sort, rows to open',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilterChip(
                    label: const Text('Loading'),
                    selected: _loading,
                    onSelected: (v) => setState(() => _loading = v),
                  ),
                  FilterChip(
                    label: const Text('Empty'),
                    selected: _empty,
                    onSelected: (v) => setState(() => _empty = v),
                  ),
                  FilterChip(
                    label: const Text('Striped'),
                    selected: _striped,
                    onSelected: (v) => setState(() => _striped = v),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('$_selected selected', style: context.textStyles.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              AppDataTable<_User>(
                columns: columns,
                rows: _empty ? const [] : _users,
                initialSortColumn: 0,
                selectable: true,
                striped: _striped,
                isLoading: _loading,
                emptyMessage: 'No users match your filters',
                onSelectionChanged: (s) => setState(() => _selected = s.length),
                onRowTap: (u) => _toast(context, 'Open ${u.name}'),
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Controlled sorting (onSort) + custom header',
          description:
              'The parent sorts the rows (as a server would) — the table '
              'only shows the indicator.',
          child: AppDataTable<_User>(
            columns: columns.sublist(0, 3),
            rows: _serverRows,
            headerColor: context.colors.primaryContainer,
            headerTextStyle: context.textStyles.titleSmall?.copyWith(
              color: context.colors.onPrimaryContainer,
            ),
            onSort: (index, ascending) {
              final cmp = columns[index].comparator!;
              setState(
                () => _serverRows = sortAppDataRows(
                  _users,
                  cmp,
                  ascending: ascending,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Refresh --

class _RefreshDemos extends StatefulWidget {
  const _RefreshDemos();

  @override
  State<_RefreshDemos> createState() => _RefreshDemosState();
}

class _RefreshDemosState extends State<_RefreshDemos> {
  DateTime? _lastRefreshed;
  int _count = 3;

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _lastRefreshed = DateTime.now();
      _count++;
    });
  }

  Future<void> _failingRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    throw Exception('Network unavailable');
  }

  Widget _box(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: context.colors.outlineVariant),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(height: 180, child: child),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final last = _lastRefreshed;
    return GalleryGroup(
      title: 'Pull to refresh (AppRefreshWrapper)',
      description: 'Pull down inside the boxes.',
      children: [
        GalleryItem(
          title: 'Non-scrollable child (scrollable: false)',
          child: _box(
            AppRefreshWrapper(
              scrollable: false,
              onRefresh: _refresh,
              child: Center(
                child: Text(
                  last == null
                      ? 'Never refreshed — pull down'
                      : 'Last refreshed: ${_time(last)}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'List child',
          child: _box(
            AppRefreshWrapper(
              onRefresh: _refresh,
              child: ListView.builder(
                itemCount: _count,
                itemBuilder: (_, i) => ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: Text('Item ${_count - i}'),
                ),
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'Error handling + custom colors',
          child: _box(
            AppRefreshWrapper(
              scrollable: false,
              onRefresh: _failingRefresh,
              onError: (e, _) => _toast(context, 'Refresh failed: $e'),
              color: context.colors.onTertiary,
              backgroundColor: context.colors.tertiary,
              child: const Center(child: Text('Pull — this refresh fails')),
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Responsive --

class _ResponsiveDemos extends StatelessWidget {
  const _ResponsiveDemos();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget tile(int i) => Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        'Tile ${i + 1}',
        style: context.textStyles.labelLarge?.copyWith(
          color: colors.onSecondaryContainer,
        ),
      ),
    );
    final gutter = responsiveValue<String>(
      context,
      mobile: 'compact',
      tablet: 'medium',
      desktop: 'wide',
    );
    return GalleryGroup(
      title: 'Responsive layout helpers',
      description:
          'AppResponsiveBuilder / AppResponsiveLayout / AppResponsiveGrid use '
          'the space they get (LayoutBuilder); responsiveValue uses the window.',
      children: [
        GalleryItem(
          title: 'AppResponsiveBuilder + responsiveValue',
          child: AppResponsiveBuilder(
            builder: (context, size, constraints) => Text(
              'This pane: ${size.name} '
              '(${constraints.maxWidth.round()} px wide)\n'
              'Window: ${context.screenSize.name}, '
              'responsiveValue → "$gutter"',
            ),
          ),
        ),
        GalleryItem(
          title: 'AppResponsiveLayout inside a 400px pane vs full width',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 400, child: _layoutDemo(context)),
              const SizedBox(height: AppSpacing.sm),
              _layoutDemo(context),
            ],
          ),
        ),
        GalleryItem(
          title: 'AppResponsiveGrid (minItemWidth: 160)',
          child: AppResponsiveGrid(
            minItemWidth: 160,
            children: [for (var i = 0; i < 8; i++) tile(i)],
          ),
        ),
        GalleryItem(
          title: 'AppResponsiveGrid (1 / 2 / 4 columns per size)',
          child: AppResponsiveGrid(
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 4,
            spacing: AppSpacing.sm,
            children: [for (var i = 0; i < 6; i++) tile(i)],
          ),
        ),
      ],
    );
  }

  Widget _layoutDemo(BuildContext context) {
    Widget chip(String text, IconData icon) =>
        Chip(avatar: Icon(icon), label: Text(text));
    return AppResponsiveLayout(
      mobile: (_) => chip('Mobile layout', Icons.phone_android),
      tablet: (_) => chip('Tablet layout', Icons.tablet),
      desktop: (_) => chip('Desktop layout', Icons.desktop_windows),
    );
  }
}
