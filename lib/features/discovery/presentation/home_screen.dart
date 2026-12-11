import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../shared_widgets.dart';
import '../../alerts/state/notifications_controller.dart';
import '../../session/state/session_controller.dart';
import '../data/pg_models.dart';
import '../state/discovery_scope.dart';
import 'widgets/pg_card.dart';

/// Discover tab: search entry, quick shortcuts, PGs with beds open now and
/// recently updated listings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PgListing>? _listings;
  Object? _error;
  bool _showBookingNote = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listings == null && _error == null) _load();
    NotificationsScope.read(context).load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final listings = await DiscoveryScope.of(context).search();
      if (!mounted) return;
      setState(() => _listings = listings);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _listings = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionScope.watch(context).user;
    final unread = NotificationsScope.watch(context).unreadCount;

    return Scaffold(
      appBar: AppHeader(
        titleWidget: const AppLogo(height: 34),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: AppBadge.count(
              count: unread,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: AppRefreshWrapper(
        onRefresh: _load,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: _buildBody(context, user),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CustomerUser? user) {
    final repo = DiscoveryScope.of(context);
    final listings = _listings;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg)
          .withNavInset(context),
      children: [
        _Padded(
          child: Text(
            user == null ? 'Hi there 👋' : 'Hi ${user.firstName} 👋',
            style: context.textStyles.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _Padded(
          child: Text(
            'Find a verified PG that feels like home.',
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _Padded(child: _SearchEntry(onTap: () => context.go(AppRoutes.search))),
        const SizedBox(height: AppSpacing.xl),
        const _SectionTitle('Looking for'),
        const SizedBox(height: AppSpacing.sm),
        _Padded(
          child: Row(
            children: [
              for (final (i, c) in PgCategory.values.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(child: _CategoryTile(category: c)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const _SectionTitle('Popular localities'),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: repo.popularLocalities.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final locality = repo.popularLocalities[i];
              return AppChip(
                label: locality,
                icon: Icons.place_outlined,
                onTap: () => context.go(AppRoutes.searchWith(text: locality)),
              );
            },
          ),
        ),
        if (_showBookingNote) ...[
          const SizedBox(height: AppSpacing.xl),
          _Padded(
            child: AppAlert(
              intent: AppIntent.info,
              title: 'Online booking is coming soon',
              message:
                  'Browse rooms, prices and live bed availability now. '
                  'Save PGs you like to hear when beds open up.',
              onDismiss: () => setState(() => _showBookingNote = false),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        if (_error != null)
          AppErrorState(
            title: 'Could not load PGs',
            message: '$_error',
            onRetry: _load,
          )
        else if (listings == null)
          const _LoadingSection()
        else ...[
          _SectionTitle(
            'Beds open now',
            actionLabel: 'See all',
            onAction: () => context.go(AppRoutes.search),
          ),
          const SizedBox(height: AppSpacing.sm),
          _HorizontalListings(
            listings: listings.where((p) => p.hasOpenings).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SectionTitle('Recently updated'),
          const SizedBox(height: AppSpacing.sm),
          _Padded(
            child: AppResponsiveGrid(
              minItemWidth: 300,
              children: [
                for (final pg
                    in [...listings]..sort(
                      (a, b) => b.availabilityUpdatedAt.compareTo(
                        a.availabilityUpdatedAt,
                      ),
                    ))
                  PgCard(
                    pg: pg,
                    onTap: () => context.push(AppRoutes.pgDetail(pg.id)),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _Padded(
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.textStyles.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (actionLabel != null)
            AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}

/// Looks like a search box; opens the Search tab.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: 'Search PGs',
      excludeSemantics: true,
      child: Material(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md + 2,
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: colors.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Search by area, city or PG name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(Icons.tune, color: colors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});
  final PgCategory category;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      variant: AppCardVariant.outlined,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      semanticLabel: '${category.label} PGs',
      onTap: () => context.go(AppRoutes.searchWith(category: category.name)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colors.primary.withValues(alpha: 0.1),
            foregroundColor: colors.primary,
            child: Icon(category.icon, size: 26),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelLarge,
          ),
        ],
      ),
    );
  }
}

class _HorizontalListings extends StatelessWidget {
  const _HorizontalListings({required this.listings});
  final List<PgListing> listings;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) {
      return const _Padded(
        child: AppEmptyState(
          compact: true,
          icon: Icons.bed_outlined,
          title: 'No open beds right now',
          message: 'Save PGs to get notified when beds open up.',
        ),
      );
    }
    // Text scale grows the card body; give the strip room for it.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 165 + 145 * scale.clamp(1.0, 1.6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: listings.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final pg = listings[i];
          return Align(
            alignment: Alignment.topCenter,
            child: PgCard(
              pg: pg,
              width: 280,
              photoHeight: 130,
              onTap: () => context.push(AppRoutes.pgDetail(pg.id)),
            ),
          );
        },
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return _Padded(
      child: Column(
        children: [
          for (var i = 0; i < 2; i++) ...[
            const AppSkeleton.rect(height: 150, width: double.infinity),
            const SizedBox(height: AppSpacing.sm),
            AppSkeleton.paragraph(lines: 2),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}
