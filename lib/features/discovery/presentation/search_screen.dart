import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../data/discovery_repository.dart';
import '../data/pg_models.dart';
import '../state/discovery_scope.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/pg_card.dart';

/// Search tab: free-text search, quick filters, full filter sheet and sort.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialText, this.initialCategory});

  /// Pre-filled from the URL (`/search?q=…&category=…`).
  final String? initialText;
  final PgCategory? initialCategory;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _text = TextEditingController(text: widget.initialText ?? '');
  late PgQuery _query = PgQuery(
    text: widget.initialText ?? '',
    categories: {?widget.initialCategory},
  );

  List<PgListing>? _results;
  Object? _error;
  bool _loading = false;
  int _request = 0; // ignores out-of-order responses

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_results == null && !_loading && _error == null) _run();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final id = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await DiscoveryScope.of(context).search(_query);
      if (!mounted || id != _request) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || id != _request) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _update(PgQuery query) {
    _query = query;
    _run();
  }

  Future<void> _openFilters() async {
    final next = await showPgFilterSheet(context, _query);
    if (next != null && mounted) _update(next);
  }

  Future<void> _openSort() async {
    final sort = await showAppActionSheet<PgSort>(
      context,
      title: 'Sort by',
      actions: [
        for (final s in PgSort.values)
          AppBottomSheetAction(
            label: s.label,
            value: s,
            icon: s == _query.sort ? Icons.check : null,
          ),
      ],
    );
    if (sort != null && mounted) _update(_query.copyWith(sort: sort));
  }

  @override
  Widget build(BuildContext context) {
    final filterCount = _query.activeFilterCount;

    return Scaffold(
      appBar: const AppHeader(title: 'Find a PG'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: AppSearchField(
                  controller: _text,
                  hint: 'Area, city, PIN code or PG name',
                  onChanged: (v) => _update(_query.copyWith(text: v)),
                  onCleared: () => _update(_query.copyWith(text: '')),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  children: [
                    AppFilterChip(
                      label: filterCount == 0
                          ? 'Filters'
                          : 'Filters ($filterCount)',
                      icon: Icons.tune,
                      selected: filterCount > 0,
                      showCheckmark: false,
                      onSelected: (_) => _openFilters(),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppFilterChip(
                      label: 'Beds open now',
                      selected: _query.availableOnly,
                      onSelected: (v) =>
                          _update(_query.copyWith(availableOnly: v)),
                    ),
                    for (final c in PgCategory.values) ...[
                      const SizedBox(width: AppSpacing.sm),
                      AppFilterChip(
                        label: c.label,
                        selected: _query.categories.contains(c),
                        onSelected: (v) => _update(
                          _query.copyWith(
                            categories: v
                                ? {..._query.categories, c}
                                : ({..._query.categories}..remove(c)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _results == null
                            ? 'Searching…'
                            : _results!.length == 1
                            ? '1 PG found'
                            : '${_results!.length} PGs found',
                        style: context.textStyles.titleSmall,
                      ),
                    ),
                    AppButton(
                      label: _query.sort.label,
                      leadingIcon: Icons.swap_vert,
                      variant: AppButtonVariant.text,
                      size: AppButtonSize.small,
                      onPressed: _openSort,
                    ),
                  ],
                ),
              ),
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              Expanded(child: _buildResults(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    if (_error != null) {
      return ListView(
        children: [
          AppErrorState(
            title: 'Search failed',
            message: '$_error',
            onRetry: _run,
          ),
        ],
      );
    }
    final results = _results;
    if (results == null) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.lg).withNavInset(context),
        children: const [
          AppSkeleton.rect(height: 150, width: double.infinity),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton.rect(height: 150, width: double.infinity),
        ],
      );
    }
    if (results.isEmpty) {
      return ListView(
        children: [
          AppEmptyState(
            icon: Icons.search_off,
            title: 'No PGs match',
            message: 'Try another area or remove some filters.',
            actionLabel: _query.activeFilterCount > 0 ? 'Clear filters' : null,
            onAction: _query.activeFilterCount > 0
                ? () => _update(_query.clearedFilters())
                : null,
          ),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg).withNavInset(context),
      children: [
        AppResponsiveGrid(
          minItemWidth: 300,
          spacing: AppSpacing.lg,
          children: [
            for (final pg in results)
              PgCard(
                pg: pg,
                onTap: () => context.push(AppRoutes.pgDetail(pg.id)),
              ),
          ],
        ),
      ],
    );
  }
}
