import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/charts/charts.dart';
import '../../../shared/widgets/pagination/pagination.dart';
import '../../../shared/widgets/progress/progress.dart';
import '../gallery_layout.dart';

/// Gallery for charts, pagination and progress components.
class DataVizGallerySection extends StatelessWidget {
  const DataVizGallerySection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LineChartsGroup(),
        _BarChartsGroup(),
        _PieChartsGroup(),
        _ChartStatesGroup(),
        _PaginationGroup(),
        _LinearProgressGroup(),
        _CircularProgressGroup(),
        _StepProgressGroup(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sample data
// ---------------------------------------------------------------------------

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

final _revenue = AppChartSeries.fromValues('Revenue', [12, 18, 15, 24, 28, 34]);
final _costs = AppChartSeries.fromValues('Costs', [8, 10, 13, 12, 16, 18]);
final _profit = AppChartSeries.fromValues('Profit', [4, 8, 2, 12, 12, 16]);

final _online = AppChartSeries.fromValues('Online', [42, 55, 38, 61, 70]);
final _store = AppChartSeries.fromValues('In store', [30, 28, 35, 33, 45]);
final _phone = AppChartSeries.fromValues('Phone', [8, 12, 9, 14, 10]);

const _traffic = [
  AppChartSlice(label: 'Direct', value: 38),
  AppChartSlice(label: 'Search', value: 27),
  AppChartSlice(label: 'Social', value: 18),
  AppChartSlice(label: 'Email', value: 11),
  AppChartSlice(label: 'Referral', value: 6),
];

String _currency(double v) => '\$${defaultChartNumberFormatter(v)}k';

// ---------------------------------------------------------------------------
// Charts
// ---------------------------------------------------------------------------

class _LineChartsGroup extends StatefulWidget {
  const _LineChartsGroup();

  @override
  State<_LineChartsGroup> createState() => _LineChartsGroupState();
}

class _LineChartsGroupState extends State<_LineChartsGroup> {
  bool _curved = true;
  bool _dots = true;
  bool _grid = true;
  bool _tooltip = true;
  bool _filled = false;

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Line & area charts',
      description:
          'AppLineChart / AppAreaChart (fl_chart). Colors come from the theme '
          'palette, so they follow the brand colours and dark mode. Tap or '
          'hover for tooltips; tap a legend entry to hide/show a series.',
      children: [
        GalleryItem(
          title: 'Default line chart',
          description: 'Two series, month labels, axis titles.',
          child: AppLineChart(
            title: 'Revenue vs costs',
            subtitle: 'First half of 2026',
            series: [_revenue, _costs],
            xLabels: _months,
            xAxisLabel: 'Month',
            yAxisLabel: 'USD (k)',
          ),
        ),
        GalleryItem(
          title: 'Interactive options',
          description: 'Toggle curved, dots, grid, tooltip and filled (area) at runtime.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _toggle(
                    'Curved',
                    _curved,
                    (v) => setState(() => _curved = v),
                  ),
                  _toggle('Dots', _dots, (v) => setState(() => _dots = v)),
                  _toggle('Grid', _grid, (v) => setState(() => _grid = v)),
                  _toggle(
                    'Tooltip',
                    _tooltip,
                    (v) => setState(() => _tooltip = v),
                  ),
                  _toggle(
                    'Filled',
                    _filled,
                    (v) => setState(() => _filled = v),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppLineChart(
                series: [_revenue, _costs, _profit],
                xLabels: _months,
                curved: _curved,
                showDots: _dots,
                showGrid: _grid,
                showTooltip: _tooltip,
                filled: _filled,
                minY: 0,
                yLabelFormatter: _currency,
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Area chart',
          description: 'AppAreaChart = AppLineChart(filled: true).',
          child: AppAreaChart(
            title: 'Active users',
            series: [
              AppChartSeries.fromValues('Users', [
                120,
                180,
                160,
                240,
                300,
                280,
                360,
                420,
                390,
                470,
                520,
                610,
              ]),
            ],
            xLabels: const [
              'J',
              'F',
              'M',
              'A',
              'M',
              'J',
              'J',
              'A',
              'S',
              'O',
              'N',
              'D',
            ],
            minY: 0,
          ),
        ),
        GalleryItem(
          title: 'Responsive height',
          description: 'aspectRatio: 2.4 — height follows the available width.',
          child: AppLineChart(
            series: [_profit],
            xLabels: _months,
            aspectRatio: 2.4,
            minY: 0,
            showLegend: false,
          ),
        ),
      ],
    );
  }
}

class _BarChartsGroup extends StatelessWidget {
  const _BarChartsGroup();

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Bar charts',
      description:
          'AppBarChart: one series = simple bars, several = grouped bars, '
          'stacked: true = stacked bars. Horizontal grid lines and themed '
          'tooltips.',
      children: [
        GalleryItem(
          title: 'Single series',
          child: AppBarChart(
            title: 'Orders per day',
            series: [_online],
            xLabels: _days,
            yAxisLabel: 'Orders',
          ),
        ),
        GalleryItem(
          title: 'Grouped',
          child: AppBarChart(series: [_online, _store, _phone], xLabels: _days),
        ),
        GalleryItem(
          title: 'Stacked',
          child: AppBarChart(
            series: [_online, _store, _phone],
            xLabels: _days,
            stacked: true,
            barWidth: AppSpacing.xl,
          ),
        ),
      ],
    );
  }
}

class _PieChartsGroup extends StatefulWidget {
  const _PieChartsGroup();

  @override
  State<_PieChartsGroup> createState() => _PieChartsGroupState();
}

class _PieChartsGroupState extends State<_PieChartsGroup> {
  String? _tapped;

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Pie & donut charts',
      description:
          'AppPieChart: tap a slice to highlight it, tap the legend to hide '
          'slices. Percentages are computed from the visible slices.',
      children: [
        GalleryItem(
          title: 'Pie',
          child: AppPieChart(
            title: 'Traffic sources',
            slices: _traffic,
            onSliceTapped: (i) => setState(() => _tapped = _traffic[i].label),
          ),
        ),
        if (_tapped != null)
          Text(
            'Last tapped slice: $_tapped',
            style: context.textStyles.bodySmall,
          ),
        GalleryItem(
          title: 'Donut with center label',
          child: AppPieChart(
            slices: _traffic,
            donut: true,
            centerLabel: '12.4k',
            centerSubLabel: 'visits',
            height: 260,
          ),
        ),
        GalleryItem(
          title: 'Without percentages',
          child: AppPieChart(
            slices: _traffic.take(3).toList(),
            donut: true,
            showPercentages: false,
            height: 200,
          ),
        ),
      ],
    );
  }
}

class _ChartStatesGroup extends StatelessWidget {
  const _ChartStatesGroup();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GalleryGroup(
      title: 'Chart states & customization',
      description:
          'Empty-data state, AppChartCard with a custom child and '
          'component-level overrides (colors, background, radius, bar width).',
      children: [
        const GalleryItem(
          title: 'Empty data',
          child: AppLineChart(
            title: 'Sessions',
            series: [AppChartSeries(name: 'Sessions', points: [])],
            height: 160,
          ),
        ),
        const GalleryItem(
          title: 'Empty pie with custom message',
          child: AppPieChart(
            slices: [],
            height: 160,
            emptyMessage: 'No traffic recorded yet',
          ),
        ),
        GalleryItem(
          title: 'AppChartCard wrapping custom content',
          child: AppChartCard(
            title: 'Custom card',
            subtitle: 'Any widget can be the plot',
            height: 120,
            legend: [
              AppChartLegendEntry(label: 'Target', color: c.tertiary),
              AppChartLegendEntry(label: 'Actual', color: c.primary),
            ],
            child: Center(
              child: Text(
                '87% of target',
                style: context.textStyles.headlineMedium,
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'Overrides',
          description: 'colors: [tertiary, secondary], backgroundColor, radius, barWidth.',
          child: AppBarChart(
            series: [_online, _store],
            xLabels: _days,
            colors: [c.tertiary, c.secondary],
            backgroundColor: c.tertiaryContainer.withValues(alpha: 0.3),
            radius: AppRadius.lg,
            barWidth: AppSpacing.sm,
          ),
        ),
        GalleryItem(
          title: 'Per-series color + no card',
          child: AppLineChart(
            decorated: false,
            series: [
              AppChartSeries(
                name: 'Errors',
                color: context.semantic.error,
                points: _profit.points,
              ),
            ],
            xLabels: _months,
            height: 180,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Pagination
// ---------------------------------------------------------------------------

/// A page of results returned by the fake repository.
class _UserPage {
  const _UserPage(this.items, this.totalItems);
  final List<String> items;
  final int totalItems;
}

/// Fake API: lives in the gallery (not the widget) to show that
/// AppPagination only deals with callbacks.
Future<_UserPage> _fakeUserRepository({
  required int page,
  required int pageSize,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 600));
  const total = 137;
  final start = (page - 1) * pageSize;
  final end = math.min(start + pageSize, total);
  return _UserPage([for (var i = start; i < end; i++) 'User #${i + 1}'], total);
}

class _PaginationGroup extends StatefulWidget {
  const _PaginationGroup();

  @override
  State<_PaginationGroup> createState() => _PaginationGroupState();
}

class _PaginationGroupState extends State<_PaginationGroup> {
  final _items = [for (var i = 1; i <= 95; i++) 'Item $i'];
  late final _local = AppPaginationController(
    pageSize: 10,
    totalItems: _items.length,
  );
  final _remote = AppPaginationController(pageSize: 5);
  List<String> _remoteItems = const [];
  bool _loading = false;
  int _request = 0;

  int _variantPage = 6;
  int _compactPage = 3;

  @override
  void initState() {
    super.initState();
    _remote.addListener(_onRemoteChanged);
    _loading = true;
    _load();
  }

  (int, int)? _lastKey;

  void _onRemoteChanged() {
    if (_lastKey == (_remote.page, _remote.pageSize)) return;
    setState(() => _loading = true);
    _load();
  }

  Future<void> _load() async {
    final id = ++_request;
    _lastKey = (_remote.page, _remote.pageSize);
    final result = await _fakeUserRepository(
      page: _remote.page,
      pageSize: _remote.pageSize,
    );
    if (!mounted || id != _request) return;
    setState(() {
      _remoteItems = result.items;
      _loading = false;
    });
    _remote.setTotalItems(result.totalItems);
  }

  @override
  void dispose() {
    _remote.removeListener(_onRemoteChanged);
    _remote.dispose();
    _local.dispose();
    super.dispose();
  }

  Widget _list(List<String> rows) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final r in rows) Chip(label: Text(r))],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Pagination',
      description:
          'AppPagination is stateless and only reports changes. '
          'AppPaginationController holds page / pageSize / totalItems and '
          'works for local and API-driven lists.',
      children: [
        GalleryItem(
          title: 'Local list (95 items)',
          description:
              'List.pageSlice(page, pageSize) + controller; page size dropdown '
              'resets to page 1.',
          child: ListenableBuilder(
            listenable: _local,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _list(_items.pageSlice(_local.page, _local.pageSize)),
                const SizedBox(height: AppSpacing.md),
                AppPagination(
                  currentPage: _local.page,
                  totalItems: _local.totalItems,
                  pageSize: _local.pageSize,
                  pageSizeOptions: const [5, 10, 20, 50],
                  onPageChanged: _local.goTo,
                  onPageSizeChanged: _local.setPageSize,
                  showFirstLast: true,
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          title: 'API-driven (fake 600ms repository)',
          description: 'Shows a loader while the page is being fetched.',
          child: ListenableBuilder(
            listenable: _remote,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppSpacing.xxxl * 3,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedOpacity(
                          opacity: _loading ? 0.4 : 1,
                          duration: AppDurations.fast,
                          child: SingleChildScrollView(
                            child: _list(_remoteItems),
                          ),
                        ),
                      ),
                      if (_loading)
                        const Center(
                          child: AppCircularProgress(
                            size: AppProgressSize.small,
                            semanticLabel: 'Loading users',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppPagination(
                  currentPage: _remote.page,
                  totalItems: _remote.totalItems,
                  pageSize: _remote.pageSize,
                  pageSizeOptions: const [5, 10, 25],
                  onPageChanged: _remote.goTo,
                  onPageSizeChanged: _remote.setPageSize,
                  enabled: !_loading,
                ),
              ],
            ),
          ),
        ),
        GalleryItem(
          title: 'totalPages only, siblingCount: 2',
          child: AppPagination(
            currentPage: _variantPage,
            totalPages: 30,
            siblingCount: 2,
            onPageChanged: (p) => setState(() => _variantPage = p),
          ),
        ),
        GalleryItem(
          title: 'Compact mode',
          description:
              'mode: compact, or automatic when the numbers do not fit '
              '(right: constrained to 320px).',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPagination(
                currentPage: _compactPage,
                totalPages: 10,
                mode: AppPaginationMode.compact,
                onPageChanged: (p) => setState(() => _compactPage = p),
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 320,
                  child: AppPagination(
                    currentPage: _compactPage,
                    totalPages: 10,
                    showFirstLast: true,
                    onPageChanged: (p) => setState(() => _compactPage = p),
                  ),
                ),
              ),
            ],
          ),
        ),
        const GalleryItem(
          title: 'Disabled',
          child: AppPagination(
            currentPage: 2,
            totalPages: 5,
            onPageChanged: null,
          ),
        ),
        Builder(
          builder: (context) => GalleryItem(
            title: 'Custom colors & radius',
            child: AppPagination(
              currentPage: _variantPage.clamp(1, 12),
              totalPages: 12,
              activeColor: context.colors.tertiary,
              activeTextColor: context.colors.onTertiary,
              textColor: context.colors.tertiary,
              radius: AppRadius.pill,
              onPageChanged: (p) => setState(() => _variantPage = p),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Progress
// ---------------------------------------------------------------------------

class _LinearProgressGroup extends StatefulWidget {
  const _LinearProgressGroup();

  @override
  State<_LinearProgressGroup> createState() => _LinearProgressGroupState();
}

class _LinearProgressGroupState extends State<_LinearProgressGroup> {
  double _value = 0.45;
  double _upload = 0;
  Timer? _timer;

  void _startUpload() {
    _timer?.cancel();
    setState(() => _upload = 0);
    _timer = Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted) return t.cancel();
      setState(() => _upload = math.min(1, _upload + 0.03));
      if (_upload >= 1) t.cancel();
    });
  }

  void _resetUpload() {
    _timer?.cancel();
    setState(() => _upload = 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uploading = _timer?.isActive ?? false;
    final done = _upload >= 1;
    return GalleryGroup(
      title: 'Linear progress',
      description:
          'AppLinearProgress: value 0..1 = determinate, null = indeterminate.',
      children: [
        GalleryItem(
          title: 'Determinate (drag the slider)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppLinearProgress(
                value: _value,
                label: 'Profile completion',
                showPercentage: true,
              ),
              Slider(
                value: _value,
                label: formatProgressPercent(_value),
                divisions: 20,
                onChanged: (v) => setState(() => _value = v),
              ),
            ],
          ),
        ),
        const GalleryItem(
          title: 'Indeterminate',
          child: AppLinearProgress(label: 'Syncing…'),
        ),
        GalleryItem(
          title: 'Simulate upload',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppLinearProgress(
                value: _upload,
                label: done ? 'Upload complete' : 'report.pdf',
                showPercentage: true,
                intent: done ? AppIntent.success : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    onPressed: uploading ? null : _startUpload,
                    icon: const Icon(Icons.upload),
                    label: const Text('Start upload'),
                  ),
                  OutlinedButton(
                    onPressed: _upload == 0 ? null : _resetUpload,
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Intents & thickness',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final intent in AppIntent.values) ...[
                AppLinearProgress(
                  value: 0.2 + 0.2 * intent.index,
                  label: intent.name,
                  showPercentage: true,
                  intent: intent,
                  thickness: AppSpacing.xs + AppSpacing.xxs * intent.index,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
        GalleryItem(
          title: 'Overrides',
          description: 'color, trackColor, radius: AppRadius.none, thickness.',
          child: AppLinearProgress(
            value: 0.66,
            color: context.colors.tertiary,
            trackColor: context.colors.tertiaryContainer,
            radius: AppRadius.none,
            thickness: AppSpacing.md,
          ),
        ),
      ],
    );
  }
}

class _CircularProgressGroup extends StatefulWidget {
  const _CircularProgressGroup();

  @override
  State<_CircularProgressGroup> createState() => _CircularProgressGroupState();
}

class _CircularProgressGroupState extends State<_CircularProgressGroup> {
  double _value = 0.7;

  void _step(double delta) =>
      setState(() => _value = (_value + delta).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Circular progress',
      description:
          'AppCircularProgress with small / medium / large sizes, '
          'percentage in the center and an optional label.',
      children: [
        GalleryItem(
          title: 'Determinate sizes (use the buttons)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final size in AppProgressSize.values)
                    AppCircularProgress(
                      value: _value,
                      size: size,
                      showPercentage: size != AppProgressSize.small,
                      label: size.name,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: 'Decrease progress',
                    onPressed: _value <= 0 ? null : () => _step(-0.1),
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.outlined(
                    tooltip: 'Increase progress',
                    onPressed: _value >= 1 ? null : () => _step(0.1),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Indeterminate',
          child: Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              for (final size in AppProgressSize.values)
                AppCircularProgress(size: size),
            ],
          ),
        ),
        GalleryItem(
          title: 'Intents & overrides',
          child: Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.md,
            children: [
              const AppCircularProgress(
                value: 1,
                intent: AppIntent.success,
                showPercentage: true,
                label: 'Done',
              ),
              const AppCircularProgress(
                value: 0.9,
                intent: AppIntent.warning,
                showPercentage: true,
                label: 'Quota',
              ),
              AppCircularProgress(
                value: 0.35,
                dimension: AppSpacing.xxxl + AppSpacing.xl,
                strokeWidth: AppSpacing.md,
                color: context.colors.tertiary,
                trackColor: context.colors.tertiaryContainer,
                showPercentage: true,
                label: 'Custom',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepProgressGroup extends StatefulWidget {
  const _StepProgressGroup();

  @override
  State<_StepProgressGroup> createState() => _StepProgressGroupState();
}

class _StepProgressGroupState extends State<_StepProgressGroup> {
  static const _steps = [
    AppStep(title: 'Cart', subtitle: '3 items'),
    AppStep(title: 'Shipping', subtitle: 'Address'),
    AppStep(title: 'Payment', subtitle: 'Card or PayPal'),
    AppStep(title: 'Review'),
  ];
  int _current = 1;
  bool _paymentError = false;

  @override
  Widget build(BuildContext context) {
    final errors = _paymentError ? {2} : <int>{};
    return GalleryGroup(
      title: 'Step progress',
      description:
          'AppStepProgress: completed steps show a check, the current step is '
          'highlighted, errorSteps are shown in the error color.',
      children: [
        GalleryItem(
          title: 'Horizontal (tap a step, or use Back / Next)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppStepProgress(
                steps: _steps,
                currentStep: _current,
                errorSteps: errors,
                onStepTapped: (i) => setState(() => _current = i),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: _current > 0
                        ? () => setState(() => _current--)
                        : null,
                    child: const Text('Back'),
                  ),
                  FilledButton(
                    onPressed: _current < _steps.length
                        ? () => setState(() => _current++)
                        : null,
                    child: Text(
                      _current >= _steps.length - 1 ? 'Finish' : 'Next',
                    ),
                  ),
                  FilterChip(
                    label: const Text('Payment error'),
                    selected: _paymentError,
                    onSelected: (v) => setState(() => _paymentError = v),
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Vertical',
          child: AppStepProgress(
            steps: _steps,
            currentStep: _current,
            errorSteps: errors,
            axis: Axis.vertical,
            onStepTapped: (i) => setState(() => _current = i),
          ),
        ),
        GalleryItem(
          title: 'Many steps on a narrow width (scrolls)',
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 320,
              child: AppStepProgress(
                currentStep: 3,
                steps: [
                  for (var i = 1; i <= 7; i++) AppStep(title: 'Stage $i'),
                ],
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'Custom colors',
          child: AppStepProgress(
            steps: _steps.take(3).toList(),
            currentStep: 1,
            activeColor: context.colors.tertiary,
            completedColor: context.semantic.success,
            inactiveColor: context.colors.outlineVariant,
            indicatorSize: AppSpacing.xl + AppSpacing.xs,
          ),
        ),
      ],
    );
  }
}
