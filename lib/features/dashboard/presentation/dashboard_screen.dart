import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../../shell/main_drawer.dart';
import '../data/dashboard_repository.dart';

/// Home tab. Shows the three async states every data screen needs:
/// loading (skeleton) → success (content) or error (retry).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.repository});

  /// Injectable for tests.
  final DashboardRepository? repository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardRepository _repository =
      widget.repository ?? DashboardRepository();

  DashboardStats? _stats;
  Object? _error;
  bool _loading = true;
  bool _showWelcome = true;

  static const _months = ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _stats == null; // keep old data visible while refreshing
      _error = null;
    });
    try {
      final stats = await _repository.load();
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _stats = null;
        _loading = false;
      });
    }
  }

  void _simulateError() {
    _repository.failNextLoad = true;
    setState(() => _stats = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const MainDrawer(),
      appBar: AppHeader(
        title: 'Dashboard',
        subtitle: 'Welcome back, Alex',
        actions: [
          AppTooltip(
            message: 'Notifications',
            child: IconButton(
              icon: AppBadge.count(
                count: 4,
                child: const Icon(Icons.notifications_outlined),
              ),
              onPressed: () => context.push(DemoRoutes.notifications),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (value) => switch (value) {
              'error' => _simulateError(),
              _ => _load(),
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'reload', child: Text('Reload')),
              PopupMenuItem(value: 'error', child: Text('Simulate error')),
            ],
          ),
        ],
      ),
      body: AppRefreshWrapper(onRefresh: _load, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_error != null) {
      return ListView(
        children: [
          AppErrorState(
            title: 'Could not load dashboard',
            message: '$_error',
            onRetry: _load,
          ),
        ],
      );
    }

    final stats = _stats;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        AppBreadcrumbs(
          items: [
            AppBreadcrumb(
              label: 'Home',
              icon: Icons.home_outlined,
              onTap: () {},
            ),
            AppBreadcrumb(label: 'Analytics', onTap: () {}),
            const AppBreadcrumb(label: 'Overview'),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_showWelcome) ...[
          AppAlert(
            intent: AppIntent.info,
            title: 'New: dark mode',
            message: 'Pick a theme colour and mode in Settings.',
            actionLabel: 'Open settings',
            onAction: () => context.push(AppRoutes.settings),
            onDismiss: () => setState(() => _showWelcome = false),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (_loading || stats == null)
          const _DashboardSkeleton()
        else
          ..._content(context, stats),
      ],
    );
  }

  List<Widget> _content(BuildContext context, DashboardStats stats) {
    return [
      AppResponsiveGrid(
        minItemWidth: 220,
        mobileColumns: 2,
        children: [
          _StatCard(
            label: 'Revenue',
            value: '\$${(stats.revenue / 1000).toStringAsFixed(1)}k',
            icon: Icons.payments_outlined,
            badge: const AppBadge(label: '+12%', intent: AppIntent.success),
          ),
          _StatCard(
            label: 'Orders',
            value: '${stats.orders}',
            icon: Icons.shopping_bag_outlined,
            badge: const AppBadge(label: '+4%', intent: AppIntent.success),
            onTap: () => context.push(DemoRoutes.orders),
          ),
          _StatCard(
            label: 'Customers',
            value: '${stats.customers}',
            icon: Icons.people_outline,
            badge: const AppBadge(label: 'Stable'),
          ),
          _StatCard(
            label: 'Conversion',
            value: '${stats.conversionRate}%',
            icon: Icons.trending_down,
            badge: const AppBadge(label: '-0.3%', intent: AppIntent.warning),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      AppCard(
        variant: AppCardVariant.outlined,
        title: 'Monthly sales goal',
        subtitle: '\$50k target',
        trailing: AppCircularProgress(
          value: stats.salesGoalProgress,
          showPercentage: true,
        ),
        child: AppLinearProgress(
          value: stats.salesGoalProgress,
          label: 'October',
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      AppAreaChart(
        title: 'Revenue',
        subtitle: 'Thousands of dollars',
        series: [AppChartSeries.fromValues('Revenue', stats.monthlyRevenue)],
        xLabels: _months,
        yLabelFormatter: (v) => '\$${v.toInt()}k',
      ),
      const SizedBox(height: AppSpacing.lg),
      AppResponsiveGrid(
        minItemWidth: 320,
        children: [
          AppBarChart(
            title: 'Orders per month',
            series: [AppChartSeries.fromValues('Orders', stats.monthlyOrders)],
            xLabels: _months,
          ),
          AppPieChart(
            title: 'Traffic sources',
            donut: true,
            centerLabel: 'Visits',
            slices: [
              for (final e in stats.trafficSources.entries)
                AppChartSlice(label: e.key, value: e.value),
            ],
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      AppCard(
        title: 'Store setup',
        subtitle: '2 of 4 steps done',
        child: const AppStepProgress(
          currentStep: 2,
          steps: [
            AppStep(title: 'Account'),
            AppStep(title: 'Products'),
            AppStep(title: 'Payments'),
            AppStep(title: 'Launch'),
          ],
        ),
      ),
    ];
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.badge,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Widget badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.elevated,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: context.colors.primary),
              const Spacer(),
              badge,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: context.textStyles.headlineSmall),
          Text(
            label,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: AppSkeleton.rect(height: 110)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: AppSkeleton.rect(height: 110)),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppSkeleton.rect(height: 240),
        SizedBox(height: AppSpacing.lg),
        AppSkeleton.paragraph(lines: 4),
      ],
    );
  }
}
