import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/badges/app_badge.dart';
import '../gallery_layout.dart';
import '../../../shared/widgets/basic/app_avatar.dart';
import '../../../shared/widgets/basic/app_carousel.dart';
import '../../../shared/widgets/basic/app_chip.dart';
import '../../../shared/widgets/basic/app_divider.dart';
import '../../../shared/widgets/basic/app_filter_chip.dart';
import '../../../shared/widgets/basic/app_filter_chip_group.dart';
import '../../../shared/widgets/basic/app_image_placeholder.dart';
import '../../../shared/widgets/basic/app_image_viewer.dart';
import '../../../shared/widgets/basic/app_list_tile.dart';
import '../../../shared/widgets/basic/app_network_image.dart';
import '../../../shared/widgets/basic/app_switch.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/cards/app_card.dart';

String _demoImage(int n) => 'https://picsum.photos/seed/$n/600/400';

/// Gallery section demoing buttons, badges, cards and basic UI widgets.
class BasicGallerySection extends StatelessWidget {
  const BasicGallerySection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ButtonsGroup(),
        _BadgesGroup(),
        _CardsGroup(),
        _SwitchGroup(),
        _ChipsGroup(),
        _DividerGroup(),
        _ListTileGroup(),
        _AvatarGroup(),
        _MediaGroup(),
      ],
    );
  }
}

Widget _wrap(List<Widget> children) => Wrap(
  spacing: AppSpacing.sm,
  runSpacing: AppSpacing.sm,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

// ---------------------------------------------------------------- Buttons --

class _ButtonsGroup extends StatefulWidget {
  const _ButtonsGroup();

  @override
  State<_ButtonsGroup> createState() => _ButtonsGroupState();
}

class _ButtonsGroupState extends State<_ButtonsGroup> {
  bool _loading = false;
  int _taps = 0;

  void _tap() => setState(() => _taps++);

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Buttons',
      description:
          'One AppButton: variant × shape × size, icons, loading, disabled.',
      children: [
        for (final shape in AppButtonShape.values)
          GalleryItem(
            title: 'Variants — ${shape.name}',
            child: _wrap([
              for (final v in AppButtonVariant.values)
                AppButton(
                  label: v.name[0].toUpperCase() + v.name.substring(1),
                  variant: v,
                  shape: shape,
                  onPressed: _tap,
                ),
            ]),
          ),
        GalleryItem(
          title: 'Sizes',
          child: _wrap([
            for (final s in AppButtonSize.values)
              AppButton(label: s.name, size: s, onPressed: _tap),
          ]),
        ),
        GalleryItem(
          title: 'With icons',
          description: 'Tapped $_taps times',
          child: _wrap([
            AppButton(
              label: 'Add to cart',
              leadingIcon: Icons.add_shopping_cart,
              onPressed: _tap,
            ),
            AppButton(
              label: 'Next',
              trailingIcon: Icons.arrow_forward,
              variant: AppButtonVariant.outlined,
              onPressed: _tap,
            ),
            AppButton(
              label: 'Delete',
              leadingIcon: Icons.delete_outline,
              variant: AppButtonVariant.destructive,
              onPressed: _tap,
            ),
          ]),
        ),
        GalleryItem(
          title: 'Icon-only (AppButton.icon)',
          child: _wrap([
            for (final v in AppButtonVariant.values)
              AppButton.icon(
                icon: Icons.favorite_border,
                tooltip: 'Like (${v.name})',
                variant: v,
                onPressed: _tap,
              ),
            for (final s in AppButtonSize.values)
              AppButton.icon(
                icon: Icons.share,
                tooltip: 'Share ${s.name}',
                size: s,
                shape: AppButtonShape.rounded,
                onPressed: _tap,
              ),
          ]),
        ),
        GalleryItem(
          title: 'Loading',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSwitch(
                value: _loading,
                label: 'Show loading state',
                onChanged: (v) => setState(() => _loading = v),
              ),
              _wrap([
                AppButton(
                  label: 'Submit order',
                  isLoading: _loading,
                  onPressed: _tap,
                ),
                AppButton(
                  label: 'Outlined',
                  variant: AppButtonVariant.outlined,
                  isLoading: _loading,
                  onPressed: _tap,
                ),
                AppButton.icon(
                  icon: Icons.refresh,
                  tooltip: 'Refresh',
                  isLoading: _loading,
                  onPressed: _tap,
                ),
              ]),
            ],
          ),
        ),
        GalleryItem(
          title: 'Disabled (onPressed: null)',
          child: _wrap([
            for (final v in AppButtonVariant.values)
              AppButton(label: v.name, variant: v, onPressed: null),
            const AppButton.icon(
              icon: Icons.lock,
              tooltip: 'Locked',
              onPressed: null,
            ),
          ]),
        ),
        GalleryItem(
          title: 'Expanded & custom',
          description: 'expand, width, radius, background/foreground overrides',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppButton(label: 'Full width', expand: true, onPressed: _tap),
              const SizedBox(height: AppSpacing.sm),
              _wrap([
                AppButton(label: 'Width 220', width: 220, onPressed: _tap),
                AppButton(
                  label: 'Custom colors',
                  radius: AppRadius.xl,
                  backgroundColor: context.colors.tertiary,
                  foregroundColor: context.colors.onTertiary,
                  onPressed: _tap,
                ),
                AppButton(
                  label: 'Success',
                  leadingIcon: Icons.check,
                  backgroundColor: context.semantic.success,
                  foregroundColor: context.semantic.onSuccess,
                  onPressed: _tap,
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- Badges --

class _BadgesGroup extends StatefulWidget {
  const _BadgesGroup();

  @override
  State<_BadgesGroup> createState() => _BadgesGroupState();
}

class _BadgesGroupState extends State<_BadgesGroup> {
  int _count = 3;

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Badges',
      description: 'AppBadge: status, count and dot.',
      children: [
        GalleryItem(
          title: 'Status',
          child: _wrap([
            const AppBadge(label: 'Neutral'),
            const AppBadge(label: 'Active', intent: AppIntent.success),
            const AppBadge(label: 'Pending', intent: AppIntent.warning),
            const AppBadge(label: 'Info', intent: AppIntent.info),
            const AppBadge(
              label: 'Failed',
              intent: AppIntent.error,
              icon: Icons.error_outline,
            ),
            AppBadge(
              label: 'Custom',
              backgroundColor: context.colors.tertiaryContainer,
              foregroundColor: context.colors.onTertiaryContainer,
              radius: AppRadius.sm,
            ),
          ]),
        ),
        GalleryItem(
          title: 'Count',
          description: 'Hidden at 0, capped at max (99+)',
          child: _wrap([
            AppBadge.count(
              count: _count,
              child: const Icon(Icons.notifications_outlined),
            ),
            const AppBadge.count(count: 120, child: Icon(Icons.mail_outline)),
            const AppBadge.count(count: 0, child: Icon(Icons.chat_outlined)),
            const AppBadge.count(
              count: 0,
              showZero: true,
              child: Icon(Icons.inbox_outlined),
            ),
            const AppBadge.count(count: 7),
            const AppBadge.count(count: 1200, max: 999),
            const AppBadge.count(count: 5, intent: AppIntent.info),
            AppButton.icon(
              icon: Icons.remove,
              tooltip: 'Decrease count',
              size: AppButtonSize.small,
              onPressed: _count == 0 ? null : () => setState(() => _count--),
            ),
            AppButton.icon(
              icon: Icons.add,
              tooltip: 'Increase count',
              size: AppButtonSize.small,
              onPressed: () => setState(() => _count += 25),
            ),
          ]),
        ),
        GalleryItem(
          title: 'Dot',
          child: _wrap([
            const AppBadge.dot(child: Icon(Icons.shopping_bag_outlined)),
            const AppBadge.dot(child: AppAvatar(name: 'Grace Hopper')),
            const AppBadge.dot(intent: AppIntent.success),
          ]),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Cards --

class _CardsGroup extends StatefulWidget {
  const _CardsGroup();

  @override
  State<_CardsGroup> createState() => _CardsGroupState();
}

class _CardsGroupState extends State<_CardsGroup> {
  int _clicks = 0;

  @override
  Widget build(BuildContext context) {
    Widget sized(Widget child) => SizedBox(width: 280, child: child);
    return GalleryGroup(
      title: 'Cards',
      description: 'AppCard variants, slots, clickable and overrides.',
      children: [
        GalleryItem(
          title: 'Variants',
          child: _wrap([
            for (final v in AppCardVariant.values)
              sized(
                AppCard(
                  variant: v,
                  title: v.name[0].toUpperCase() + v.name.substring(1),
                  subtitle: 'AppCardVariant.${v.name}',
                  child: const Text('Cards group related content.'),
                ),
              ),
          ]),
        ),
        GalleryItem(
          title: 'Clickable',
          child: _wrap([
            sized(
              AppCard(
                variant: AppCardVariant.outlined,
                leading: const Icon(Icons.touch_app_outlined),
                title: 'Open details',
                subtitle: 'Clicked $_clicks times',
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _clicks++),
              ),
            ),
          ]),
        ),
        GalleryItem(
          title: 'Header, footer & overrides',
          child: _wrap([
            sized(
              AppCard(
                variant: AppCardVariant.elevated,
                header: AppNetworkImage(url: _demoImage(11), height: 140),
                title: 'Mountain cabin',
                subtitle: 'From \$120 / night',
                trailing: const AppBadge(label: 'New', intent: AppIntent.info),
                footer: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppButton(
                    label: 'Book',
                    size: AppButtonSize.small,
                    onPressed: () {},
                  ),
                ),
              ),
            ),
            sized(
              AppCard(
                color: context.colors.primaryContainer,
                radius: AppRadius.xxl,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  'Custom color, radius & padding',
                  style: context.textStyles.titleMedium?.copyWith(
                    color: context.colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- Switch --

class _SwitchGroup extends StatefulWidget {
  const _SwitchGroup();

  @override
  State<_SwitchGroup> createState() => _SwitchGroupState();
}

class _SwitchGroupState extends State<_SwitchGroup> {
  bool _wifi = true;
  bool _plain = false;

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Toggle switch',
      children: [
        GalleryItem(
          title: 'AppSwitch',
          description: 'Tap the label to toggle',
          child: Column(
            children: [
              AppSwitch(
                value: _wifi,
                label: 'Wi‑Fi',
                subtitle: _wifi ? 'Connected' : 'Off',
                onChanged: (v) => setState(() => _wifi = v),
              ),
              const AppSwitch(
                value: true,
                label: 'Disabled (on)',
                enabled: false,
                onChanged: null,
              ),
              const AppSwitch(
                value: false,
                label: 'Disabled (off)',
                onChanged: null,
              ),
              AppSwitch(
                value: _wifi,
                label: 'Custom track color',
                activeTrackColor: context.semantic.success,
                onChanged: (v) => setState(() => _wifi = v),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppSwitch(
                  value: _plain,
                  semanticLabel: 'Standalone switch',
                  onChanged: (v) => setState(() => _plain = v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Chips --

class _ChipsGroup extends StatefulWidget {
  const _ChipsGroup();

  @override
  State<_ChipsGroup> createState() => _ChipsGroupState();
}

class _ChipsGroupState extends State<_ChipsGroup> {
  final _tags = ['Flutter', 'Dart', 'Material'];
  bool _inStock = true;
  Set<String> _sizes = {'M'};
  Set<String> _sort = {'Newest'};
  String? _lastTapped;

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Chips',
      children: [
        GalleryItem(
          title: 'AppChip',
          description: _lastTapped == null
              ? 'Deletable, tappable, intent-tinted'
              : 'Tapped: $_lastTapped',
          child: _wrap([
            for (final t in _tags)
              AppChip(
                label: t,
                onDeleted: () => setState(() => _tags.remove(t)),
              ),
            AppChip(
              label: 'Tap me',
              icon: Icons.bolt,
              onTap: () => setState(() => _lastTapped = 'Tap me'),
            ),
            const AppChip(
              label: 'Shipped',
              icon: Icons.local_shipping_outlined,
              intent: AppIntent.success,
            ),
            const AppChip(label: 'Overdue', intent: AppIntent.error),
            const AppChip(
              label: 'Ada',
              avatar: AppAvatar(name: 'Ada Lovelace', size: AppAvatarSize.xs),
            ),
            const AppChip(label: 'Disabled', enabled: false),
            if (_tags.length < 3)
              AppButton(
                label: 'Reset',
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: () => setState(
                  () => _tags
                    ..clear()
                    ..addAll(['Flutter', 'Dart', 'Material']),
                ),
              ),
          ]),
        ),
        GalleryItem(
          title: 'AppFilterChip',
          child: _wrap([
            AppFilterChip(
              label: 'In stock',
              selected: _inStock,
              onSelected: (v) => setState(() => _inStock = v),
            ),
            const AppFilterChip(
              label: 'Disabled',
              selected: false,
              onSelected: null,
            ),
          ]),
        ),
        GalleryItem(
          title: 'Filter group — multi select',
          description: 'Selected: ${_sizes.join(', ')}',
          child: AppFilterChipGroup<String>(
            options: const ['XS', 'S', 'M', 'L', 'XL'],
            selected: _sizes,
            semanticLabel: 'Size filter',
            onChanged: (s) => setState(() => _sizes = s),
          ),
        ),
        GalleryItem(
          title: 'Filter group — single select',
          description: 'Selected: ${_sort.join(', ')}',
          child: AppFilterChipGroup<String>(
            options: const ['Newest', 'Price ↑', 'Price ↓', 'Rating'],
            selected: _sort,
            multiSelect: false,
            allowEmpty: false,
            onChanged: (s) => setState(() => _sort = s),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Dividers --

class _DividerGroup extends StatelessWidget {
  const _DividerGroup();

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Dividers',
      children: [
        GalleryItem(
          title: 'AppDivider',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppDivider(),
              const AppDivider(label: 'OR'),
              const AppDivider(indent: AppSpacing.xl, endIndent: AppSpacing.xl),
              AppDivider(thickness: 3, color: context.colors.primary),
              SizedBox(
                height: AppSpacing.xxxl * 2,
                child: const Row(
                  children: [
                    Expanded(child: Text('Left', textAlign: TextAlign.center)),
                    AppDivider(axis: Axis.vertical),
                    Expanded(
                      child: Text('Middle', textAlign: TextAlign.center),
                    ),
                    AppDivider(axis: Axis.vertical, label: 'OR'),
                    Expanded(child: Text('Right', textAlign: TextAlign.center)),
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

// ------------------------------------------------------------- List tiles --

class _ListTileGroup extends StatefulWidget {
  const _ListTileGroup();

  @override
  State<_ListTileGroup> createState() => _ListTileGroupState();
}

class _ListTileGroupState extends State<_ListTileGroup> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    const items = ['Inbox', 'Starred', 'Sent'];
    const icons = [Icons.inbox_outlined, Icons.star_border, Icons.send];
    return GalleryGroup(
      title: 'List tiles',
      children: [
        GalleryItem(
          title: 'AppListTile',
          description: 'Tap to select; dense; disabled',
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                AppListTile(
                  leading: Icon(icons[i]),
                  title: items[i],
                  subtitle: i == 0 ? '3 unread messages' : null,
                  trailing: i == 0 ? const AppBadge.count(count: 3) : null,
                  selected: _selected == i,
                  onTap: () => setState(() => _selected = i),
                ),
              const AppListTile(
                leading: Icon(Icons.drafts_outlined),
                title: 'Drafts (dense)',
                dense: true,
              ),
              const AppListTile(
                leading: Icon(Icons.delete_outline),
                title: 'Trash (disabled)',
                enabled: false,
              ),
              AppListTile(
                leading: const AppAvatar(name: 'Alan Turing'),
                title: 'Alan Turing',
                subtitle: 'Custom tile color',
                tileColor: context.colors.surfaceContainerHigh,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Avatars --

class _AvatarGroup extends StatelessWidget {
  const _AvatarGroup();

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      title: 'Avatars',
      children: [
        GalleryItem(
          title: 'Sizes (initials)',
          child: _wrap([
            for (final s in AppAvatarSize.values)
              AppAvatar(name: 'Ada Lovelace', size: s),
            const AppAvatar(name: 'Custom', diameter: 96),
          ]),
        ),
        GalleryItem(
          title: 'Image, fallback, icon',
          description: 'Broken URL falls back to initials',
          child: _wrap([
            AppAvatar(
              name: 'Linus Torvalds',
              imageUrl: _demoImage(21),
              size: AppAvatarSize.lg,
            ),
            const AppAvatar(
              name: 'Broken Image',
              imageUrl: 'https://invalid.example/nope.png',
              size: AppAvatarSize.lg,
            ),
            const AppAvatar(icon: Icons.group, size: AppAvatarSize.lg),
            const AppAvatar(size: AppAvatarSize.lg),
            for (final n in ['Grace Hopper', 'Alan Turing', 'Barbara Liskov'])
              AppAvatar(name: n, size: AppAvatarSize.lg),
          ]),
        ),
        GalleryItem(
          title: 'Status & tap',
          child: _wrap([
            for (final s in AppAvatarStatus.values)
              AppAvatar(
                name: 'Katherine Johnson',
                status: s,
                size: AppAvatarSize.lg,
              ),
            AppAvatar(
              name: 'Tap Me',
              status: AppAvatarStatus.online,
              onTap: () => ScaffoldMessenger.maybeOf(
                context,
              )?.showSnackBar(const SnackBar(content: Text('Avatar tapped'))),
            ),
            AppAvatar(
              name: 'Override',
              backgroundColor: context.colors.inverseSurface,
              foregroundColor: context.colors.onInverseSurface,
            ),
          ]),
        ),
      ],
    );
  }
}

// ------------------------------------------- Carousel, viewer, placeholder --

class _MediaGroup extends StatefulWidget {
  const _MediaGroup();

  @override
  State<_MediaGroup> createState() => _MediaGroupState();
}

class _MediaGroupState extends State<_MediaGroup> {
  int _page = 0;
  bool _autoPlay = true;

  @override
  Widget build(BuildContext context) {
    final urls = [for (var i = 1; i <= 5; i++) _demoImage(i)];
    return GalleryGroup(
      title: 'Media',
      description: 'Carousel, image viewer and image placeholder.',
      children: [
        GalleryItem(
          title: 'AppCarousel',
          description: 'Page ${_page + 1} of ${urls.length}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSwitch(
                value: _autoPlay,
                label: 'Auto-play',
                onChanged: (v) => setState(() => _autoPlay = v),
              ),
              AppCarousel(
                height: 180,
                itemCount: urls.length,
                autoPlay: _autoPlay,
                viewportFraction: 0.85,
                semanticLabel: 'Featured images',
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => AppNetworkImage(
                  url: urls[i],
                  semanticLabel: 'Slide ${i + 1}',
                ),
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'AppImageViewer',
          description: 'Tap a thumbnail: pinch / double-tap zoom, swipe',
          child: _wrap([
            for (var i = 0; i < 4; i++)
              Semantics(
                button: true,
                label: 'Open image ${i + 1}',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => AppImageViewer.open(
                    context,
                    images: urls.take(4).toList(),
                    initialIndex: i,
                  ),
                  child: AppNetworkImage(
                    url: urls[i],
                    width: 96,
                    height: 72,
                    radius: AppRadius.md,
                  ),
                ),
              ),
          ]),
        ),
        GalleryItem(
          title: 'AppImagePlaceholder / AppNetworkImage',
          description: 'Standalone placeholder, broken URL fallback',
          child: _wrap([
            const AppImagePlaceholder(width: 120, height: 90),
            const AppImagePlaceholder(
              icon: Icons.photo_camera_outlined,
              label: 'No photo',
              width: 120,
              height: 90,
              radius: AppRadius.lg,
            ),
            const AppImagePlaceholder(isLoading: true, width: 120, height: 90),
            const AppNetworkImage(
              url: 'https://invalid.example/missing.jpg',
              width: 120,
              height: 90,
              radius: AppRadius.lg,
              errorLabel: 'Unavailable',
            ),
            AppNetworkImage(
              url: _demoImage(42),
              width: 120,
              height: 90,
              radius: AppRadius.lg,
            ),
          ]),
        ),
      ],
    );
  }
}
