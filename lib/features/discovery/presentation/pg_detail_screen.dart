import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared_widgets.dart';
import '../data/pg_models.dart';
import '../state/discovery_scope.dart';
import '../state/saved_pgs_controller.dart';
import 'widgets/availability_widgets.dart';
import 'widgets/pg_photo_view.dart';
import 'widgets/room_sheet.dart';
import 'widgets/save_pg_button.dart';

/// Full PG listing: photos, price & live availability, amenities, location,
/// floors → rooms → beds, and house rules. Booking is not available yet.
class PgDetailScreen extends StatefulWidget {
  const PgDetailScreen({super.key, required this.pgId});

  final String pgId;

  @override
  State<PgDetailScreen> createState() => _PgDetailScreenState();
}

class _PgDetailScreenState extends State<PgDetailScreen> {
  PgListing? _pg;
  bool _loading = true;
  Object? _error;
  int _tab = 0;
  bool _openRoomsOnly = false;

  /// Title + solid app bar only once the photo header has scrolled away.
  bool _collapsed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pg == null && _error == null && _loading) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pg = await DiscoveryScope.of(context).getById(widget.pgId);
      if (!mounted) return;
      setState(() {
        _pg = pg;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pg = _pg;
    if (_loading) return const _LoadingScaffold();
    if (_error != null) {
      return Scaffold(
        appBar: const AppHeader(title: 'PG details'),
        body: AppErrorState(
          title: 'Could not load this PG',
          message: '$_error',
          onRetry: _load,
        ),
      );
    }
    if (pg == null) {
      return Scaffold(
        appBar: const AppHeader(title: 'PG details'),
        body: AppEmptyState(
          icon: Icons.domain_disabled_outlined,
          title: 'This PG is not available',
          message: 'It may have been unpublished by the owner.',
          actionLabel: 'Find other PGs',
          onAction: () => context.go(AppRoutes.search),
        ),
      );
    }

    final roomCount = pg.rooms.length;
    return Scaffold(
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) {
          final collapsed = n.metrics.pixels > 200;
          if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 280,
              title: _collapsed
                  ? Text(pg.name, maxLines: 1, overflow: TextOverflow.ellipsis)
                  : null,
              leading: _collapsed
                  ? null
                  : Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: IconButton.filled(
                        tooltip: 'Back',
                        icon: const BackButtonIcon(),
                        color: context.colors.onSurface,
                        style: IconButton.styleFrom(
                          backgroundColor: context.colors.surface.withValues(
                            alpha: 0.92,
                          ),
                        ),
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.home),
                      ),
                    ),
              actions: [
                SavePgButton(
                  pgId: pg.id,
                  pgName: pg.name,
                  onImage: !_collapsed,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _PhotoHeader(pg: pg),
              ),
            ),
            SliverToBoxAdapter(
              child: _Constrained(child: _Summary(pg: pg)),
            ),
            SliverToBoxAdapter(
              child: _Constrained(
                child: AppTabBar(
                  tabs: [
                    const AppTabItem(label: 'Overview'),
                    AppTabItem(label: 'Rooms', badgeCount: roomCount),
                    const AppTabItem(label: 'House rules'),
                  ],
                  selectedIndex: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _Constrained(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: switch (_tab) {
                    0 => _OverviewTab(pg: pg),
                    1 => _RoomsTab(
                      pg: pg,
                      openOnly: _openRoomsOnly,
                      onOpenOnlyChanged: (v) =>
                          setState(() => _openRoomsOnly = v),
                    ),
                    _ => _RulesTab(policies: pg.policies),
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(pg: pg),
    );
  }
}

/// Swipeable photos filling the app bar, with a "2/5" counter.
class _PhotoHeader extends StatefulWidget {
  const _PhotoHeader({required this.pg});
  final PgListing pg;

  @override
  State<_PhotoHeader> createState() => _PhotoHeaderState();
}

class _PhotoHeaderState extends State<_PhotoHeader> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.pg.photos;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          AppCarousel(
            height: constraints.maxHeight,
            showIndicators: false,
            itemCount: photos.length,
            semanticLabel: 'Photos of ${widget.pg.name}',
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => PgPhotoView(
              photo: photos[i],
              height: constraints.maxHeight,
              showCaption: false,
            ),
          ),
          Positioned(
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: AppBadge(
              label:
                  '${_index + 1}/${photos.length} · ${photos[_index].kind.label}',
              icon: Icons.photo_library_outlined,
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps content readable on tablets / desktop.
class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 840),
      child: child,
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.pg});
  final PgListing pg;

  @override
  Widget build(BuildContext context) {
    final price = pg.startingPrice;
    final deposits = pg.rooms
        .map(
          (r) => r.pricingMode == PricingMode.perRoom
              ? r.roomDeposit
              : r.beds
                    .map((b) => b.deposit)
                    .whereType<int>()
                    .fold<int?>(null, (m, d) => m == null || d < m ? d : m),
        )
        .whereType<int>();
    final minDeposit = deposits.isEmpty
        ? null
        : deposits.reduce((a, b) => a < b ? a : b);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pg.name,
            style: context.textStyles.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              AppBadge(label: pg.category.label, icon: pg.category.icon),
              const AppBadge(
                label: 'Verified by StayNest',
                icon: Icons.verified_outlined,
                intent: AppIntent.info,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: context.colors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  pg.address.full,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            variant: AppCardVariant.outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PriceLabel(
                      amount: price.amount,
                      mode: price.mode,
                      prefix: 'From',
                      large: true,
                    ),
                    OpenBedsBadge(openBeds: pg.openBeds),
                  ],
                ),
                if (minDeposit != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Security deposit from ${formatInr(minDeposit)}',
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AvailabilityBar(availability: pg.availability),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Availability updated '
                  '${formatTimeAgo(pg.availabilityUpdatedAt)} by the PG owner',
                  style: context.textStyles.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.pg});
  final PgListing pg;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('About this PG'),
        AppExpandableText(pg.description, maxLines: 3),
        const SizedBox(height: AppSpacing.xl),
        const _Heading('Amenities'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final a in pg.amenities) _AmenityTag(amenity: a)],
        ),
        const SizedBox(height: AppSpacing.xl),
        _Heading('Photos (${pg.photos.length})'),
        AppResponsiveGrid(
          minItemWidth: 140,
          spacing: AppSpacing.sm,
          children: [
            for (final p in pg.photos)
              PgPhotoView(photo: p, height: 100, radius: AppRadius.md),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const _Heading('Location'),
        AppCard(
          variant: AppCardVariant.outlined,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MapPreview(address: pg.address),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pg.address.short,
                            style: context.textStyles.titleSmall,
                          ),
                          Text(
                            'PIN ${pg.address.pinCode}',
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AppButton(
                      label: 'Copy address',
                      leadingIcon: Icons.copy,
                      variant: AppButtonVariant.text,
                      size: AppButtonSize.small,
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: pg.address.full),
                        );
                        if (!context.mounted) return;
                        AppToast.show(context, 'Address copied');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AmenityTag extends StatelessWidget {
  const _AmenityTag({required this.amenity});
  final Amenity amenity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(amenity.icon, size: 18, color: context.colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Text(amenity.label, style: context.textStyles.labelLarge),
        ],
      ),
    );
  }
}

/// Stand-in for an embedded map until a maps SDK is added.
class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.address});
  final PgAddress address;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'Map of ${address.short}',
      excludeSemantics: true,
      child: Container(
        height: 140,
        color: colors.surfaceContainerHigh,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _GridPainter(colors.outlineVariant)),
            ),
            Center(
              child: Icon(Icons.location_on, size: 44, color: colors.secondary),
            ),
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Text(
                '${address.latitude.toStringAsFixed(4)}, '
                '${address.longitude.toStringAsFixed(4)}',
                style: context.textStyles.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x + 40, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}

class _RoomsTab extends StatelessWidget {
  const _RoomsTab({
    required this.pg,
    required this.openOnly,
    required this.onOpenOnlyChanged,
  });

  final PgListing pg;
  final bool openOnly;
  final ValueChanged<bool> onOpenOnlyChanged;

  @override
  Widget build(BuildContext context) {
    final floors = [
      for (final f in pg.floors)
        (
          floor: f,
          rooms: openOnly
              ? f.rooms.where((r) => r.isAvailable).toList()
              : f.rooms,
        ),
    ].where((e) => e.rooms.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppFilterChip(
              label: 'Rooms with openings',
              selected: openOnly,
              onSelected: onOpenOnlyChanged,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (floors.isEmpty)
          const AppEmptyState(
            compact: true,
            icon: Icons.bed_outlined,
            title: 'No rooms with openings',
            message: 'Save this PG to hear when a bed opens up.',
          ),
        for (final entry in floors) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              '${entry.floor.name} · ${entry.rooms.length} '
              '${entry.rooms.length == 1 ? 'room' : 'rooms'}',
              style: context.textStyles.titleSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          for (final room in entry.rooms) ...[
            _RoomCard(room: room, pgName: pg.name),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.pgName});
  final Room room;
  final String pgName;

  @override
  Widget build(BuildContext context) {
    final features = [
      room.sharingLabel,
      if (room.hasAc) 'AC',
      if (room.hasAttachedBath) 'Attached bath',
    ].join(' · ');

    return AppCard(
      variant: AppCardVariant.outlined,
      onTap: () => showRoomSheet(context, room: room, pgName: pgName),
      semanticLabel: 'Room ${room.number}, $features',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Room ${room.number}',
                      style: context.textStyles.titleMedium,
                    ),
                    Text(
                      features,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          PriceLabel(amount: room.startingRent, mode: room.pricingMode),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [for (final b in room.beds) BedPill(bed: b)],
          ),
          if (room.pricingMode == PricingMode.perRoom) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              room.isAvailable
                  ? 'Rented as a whole room'
                  : 'Rented as a whole room · not available',
              style: context.textStyles.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RulesTab extends StatelessWidget {
  const _RulesTab({required this.policies});
  final PgPolicies policies;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppListTile(
          leading: const Icon(Icons.schedule_outlined),
          title: 'Entry timings',
          subtitle: policies.entryTimings,
        ),
        AppListTile(
          leading: const Icon(Icons.people_outline),
          title: 'Visitors',
          subtitle: policies.visitorRules,
        ),
        AppListTile(
          leading: const Icon(Icons.badge_outlined),
          title: 'Who can stay',
          subtitle: policies.occupancyRules,
        ),
        const SizedBox(height: AppSpacing.lg),
        const _Heading('House rules'),
        for (final rule in policies.houseRules)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 18,
                  color: context.colors.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(rule)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      text,
      style: context.textStyles.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Sticky footer: price + "Get updates" (saves the PG). Booking comes later.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.pg});
  final PgListing pg;

  @override
  Widget build(BuildContext context) {
    final saved = SavedPgsScope.watch(context).isSaved(pg.id);
    final price = pg.startingPrice;

    return Material(
      elevation: AppElevation.high,
      color: context.colors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PriceLabel(
                      amount: price.amount,
                      mode: price.mode,
                      prefix: 'From',
                    ),
                    Text(
                      'Online booking coming soon',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              AppButton(
                label: saved ? 'Getting updates' : 'Get updates',
                leadingIcon: saved
                    ? Icons.notifications_active
                    : Icons.notifications_none,
                variant: saved
                    ? AppButtonVariant.outlined
                    : AppButtonVariant.primary,
                onPressed: () {
                  final nowSaved = SavedPgsScope.read(context).toggle(pg.id);
                  AppToast.show(
                    context,
                    nowSaved
                        ? 'Saved. We\'ll tell you when beds or prices change.'
                        : 'Updates turned off for ${pg.name}',
                    intent: nowSaved ? AppIntent.success : AppIntent.info,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'PG details'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: const [
          AppSkeleton.rect(height: 220, width: double.infinity),
          SizedBox(height: AppSpacing.lg),
          AppSkeleton.line(width: 220, height: 24),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton.paragraph(lines: 4),
        ],
      ),
    );
  }
}
