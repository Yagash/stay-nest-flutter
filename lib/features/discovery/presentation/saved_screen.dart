import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../data/pg_models.dart';
import '../state/discovery_scope.dart';
import '../state/saved_pgs_controller.dart';
import 'widgets/pg_card.dart';

/// Saved tab: the customer's shortlist.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<PgListing>? _listings;
  Object? _error;
  List<String> _loadedIds = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-fetch whenever the saved set changes (watch() subscribes us).
    final ids = SavedPgsScope.watch(context).ids;
    final current = _listings;
    final loadedIds = {for (final p in current ?? const <PgListing>[]) p.id};
    if (current != null && ids.every(loadedIds.contains)) {
      // Only removals: filter locally instead of refetching.
      _loadedIds = ids;
      _listings = [for (final id in ids) current.firstWhere((p) => p.id == id)];
      return;
    }
    if (!_sameIds(ids, _loadedIds) || (current == null && _error == null)) {
      _loadedIds = ids;
      _load(ids);
    }
  }

  bool _sameIds(List<String> a, List<String> b) =>
      a.length == b.length && a.toSet().containsAll(b);

  Future<void> _load(List<String> ids) async {
    setState(() => _error = null);
    try {
      final found = await DiscoveryScope.of(context).getByIds(ids);
      if (!mounted) return;
      // Keep the saved order (most recent first).
      final byId = {for (final p in found) p.id: p};
      setState(() => _listings = [for (final id in ids) ?byId[id]]);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = SavedPgsScope.watch(context).count;
    return Scaffold(
      appBar: AppHeader(
        title: 'Saved',
        subtitle: count == 0 ? null : '$count ${count == 1 ? 'PG' : 'PGs'}',
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_error != null) {
      return AppErrorState(
        title: 'Could not load saved PGs',
        message: '$_error',
        onRetry: () => _load(_loadedIds),
      );
    }
    final listings = _listings;
    if (listings == null) return const Center(child: AppLoader());
    if (listings.isEmpty) {
      return AppEmptyState(
        icon: Icons.favorite_border,
        title: 'No saved PGs yet',
        message:
            'Tap the heart on a PG to save it. We\'ll let you know when '
            'beds open up or prices change.',
        actionLabel: 'Discover PGs',
        onAction: () => context.go(AppRoutes.search),
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg).withNavInset(context),
          children: [
            AppResponsiveGrid(
              minItemWidth: 300,
              spacing: AppSpacing.lg,
              children: [
                for (final pg in listings)
                  PgCard(
                    pg: pg,
                    onTap: () => context.push(AppRoutes.pgDetail(pg.id)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
