import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/alerts/app_alert.dart';
import '../../../shared/widgets/bottom_sheets/app_bottom_sheet.dart';
import '../../../shared/widgets/dialogs/app_alert_dialog.dart';
import '../../../shared/widgets/dialogs/app_confirm_dialog.dart';
import '../../../shared/widgets/feedback/app_empty_state.dart';
import '../../../shared/widgets/feedback/app_error_state.dart';
import '../../../shared/widgets/feedback/app_snack_bar.dart';
import '../../../shared/widgets/feedback/app_toast.dart';
import '../../../shared/widgets/loaders/app_loader.dart';
import '../../../shared/widgets/loaders/app_skeleton.dart';
import '../../../shared/widgets/overlays/app_loading_overlay.dart';
import '../../../shared/widgets/overlays/app_modal_overlay.dart';
import '../../../shared/widgets/overlays/app_tooltip.dart';
import '../gallery_layout.dart';

/// Gallery demos for alerts, dialogs, toasts, snackbars, loaders,
/// skeletons, empty/error states, tooltips, bottom sheets and overlays.
///
/// ```dart
/// ListView(children: const [FeedbackGallerySection()])
/// ```
class FeedbackGallerySection extends StatefulWidget {
  const FeedbackGallerySection({super.key});

  @override
  State<FeedbackGallerySection> createState() => _FeedbackGallerySectionState();
}

class _FeedbackGallerySectionState extends State<FeedbackGallerySection> {
  final Set<AppIntent> _dismissed = {};
  bool _skeletonLoading = true;
  bool _wrapperLoading = false;
  int _retryCount = 0;
  String? _lastResult;
  Timer? _wrapperTimer;
  Timer? _overlayTimer;
  AppLoadingOverlayHandle? _overlayHandle;

  @override
  void dispose() {
    _wrapperTimer?.cancel();
    _overlayTimer?.cancel();
    _overlayHandle?.hide();
    AppToast.dismiss();
    super.dispose();
  }

  void _setResult(String value) {
    if (mounted) setState(() => _lastResult = value);
  }

  void _simulateWrapperLoading() {
    setState(() => _wrapperLoading = true);
    _wrapperTimer?.cancel();
    _wrapperTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _wrapperLoading = false);
    });
  }

  void _simulateFullScreenLoading() {
    _overlayHandle?.hide();
    _overlayHandle = AppLoadingOverlay.show(context, message: 'Please wait…');
    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      _overlayHandle?.hide();
      _overlayHandle = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_lastResult != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: Text(
              'Last result: $_lastResult',
              style: context.textStyles.labelLarge,
            ),
          ),
        _alerts(context),
        _dialogs(context),
        _toastsAndSnackbars(context),
        _loaders(context),
        _skeletons(context),
        _states(context),
        _tooltips(context),
        _sheets(context),
        _overlays(context),
      ],
    );
  }

  Widget _alerts(BuildContext context) {
    return GalleryGroup(
      title: 'Alerts',
      description: 'Inline banners for status messages.',
      children: [
        GalleryItem(
          title: 'Intents (dismissible)',
          description: 'Tap × to dismiss; "Reset" brings them back.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final intent in AppIntent.values)
                if (!_dismissed.contains(intent))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppAlert(
                      intent: intent,
                      title:
                          '${intent.name[0].toUpperCase()}'
                          '${intent.name.substring(1)}',
                      message: 'This is an ${intent.name} alert message.',
                      onDismiss: () => setState(() => _dismissed.add(intent)),
                    ),
                  ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: _dismissed.isEmpty
                      ? null
                      : () => setState(_dismissed.clear),
                  child: const Text('Reset'),
                ),
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'With action / without icon',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppAlert(
                intent: AppIntent.warning,
                message: 'Your session expires in 5 minutes.',
                actionLabel: 'Extend',
                onAction: () => _setResult('Alert action pressed'),
              ),
              const SizedBox(height: AppSpacing.sm),
              const AppAlert(
                showIcon: false,
                message: 'Message-only alert without an icon.',
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Customized',
          description: 'Icon, colors and radius overridden.',
          child: AppAlert(
            icon: Icons.celebration_outlined,
            title: 'Custom',
            message: 'Uses tertiary colors and a pill radius.',
            backgroundColor: context.colors.tertiaryContainer,
            foregroundColor: context.colors.onTertiaryContainer,
            accentColor: context.colors.tertiary,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
          ),
        ),
      ],
    );
  }

  Widget _dialogs(BuildContext context) {
    return GalleryGroup(
      title: 'Dialogs',
      description: 'Alert and confirmation dialogs.',
      children: [
        GalleryItem(
          title: 'Alert dialog',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: () => showAppAlertDialog(
                  context,
                  title: 'Heads up',
                  message: 'A plain dialog without an intent icon.',
                ),
                child: const Text('Plain'),
              ),
              for (final intent in AppIntent.values)
                OutlinedButton(
                  onPressed: () => showAppAlertDialog(
                    context,
                    title: '${intent.name} dialog',
                    message:
                        'An informational dialog with the '
                        '${intent.name} intent.',
                    intent: intent,
                  ),
                  child: Text(intent.name),
                ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Confirmation dialog',
          description: 'Resolves to true/false; result shown at the top.',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.tonal(
                onPressed: () async {
                  final ok = await showAppConfirmDialog(
                    context,
                    title: 'Publish changes?',
                    message: 'Everyone will see the new version.',
                    confirmLabel: 'Publish',
                  );
                  _setResult('Confirm: $ok');
                },
                child: const Text('Confirm'),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  final ok = await showAppConfirmDialog(
                    context,
                    title: 'Delete item?',
                    message: 'This action cannot be undone.',
                    confirmLabel: 'Delete',
                    icon: Icons.delete_outline,
                    isDestructive: true,
                  );
                  _setResult('Destructive confirm: $ok');
                },
                child: const Text('Destructive'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toastsAndSnackbars(BuildContext context) {
    return GalleryGroup(
      title: 'Toasts & snackbars',
      description: 'Temporary notifications.',
      children: [
        GalleryItem(
          title: 'Toast',
          description: 'Overlay-based; tap to dismiss; new replaces old.',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final intent in AppIntent.values)
                OutlinedButton(
                  onPressed: () => AppToast.show(
                    context,
                    '${intent.name} toast',
                    intent: intent,
                  ),
                  child: Text('${intent.name} (bottom)'),
                ),
              OutlinedButton(
                onPressed: () => AppToast.show(
                  context,
                  'Shown at the top',
                  position: AppToastPosition.top,
                ),
                child: const Text('Top'),
              ),
              OutlinedButton(
                onPressed: () => AppToast.show(
                  context,
                  'Custom colored toast',
                  icon: Icons.palette_outlined,
                  backgroundColor: context.colors.tertiary,
                  foregroundColor: context.colors.onTertiary,
                ),
                child: const Text('Custom'),
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Snackbar',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: () => showAppSnackBar(context, 'Default snackbar'),
                child: const Text('Default'),
              ),
              for (final intent in AppIntent.values)
                OutlinedButton(
                  onPressed: () => showAppSnackBar(
                    context,
                    '${intent.name} snackbar',
                    intent: intent,
                  ),
                  child: Text(intent.name),
                ),
              OutlinedButton(
                onPressed: () => showAppSnackBar(
                  context,
                  'Item removed',
                  intent: AppIntent.warning,
                  actionLabel: 'Undo',
                  onAction: () => _setResult('Snackbar undo'),
                ),
                child: const Text('With action'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _loaders(BuildContext context) {
    return GalleryGroup(
      title: 'Loaders',
      children: [
        GalleryItem(
          title: 'Sizes',
          child: Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.lg,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final size in AppLoaderSize.values) AppLoader(size: size),
            ],
          ),
        ),
        GalleryItem(
          title: 'With message / custom color',
          child: Wrap(
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.lg,
            children: [
              const AppLoader(message: 'Loading products…'),
              AppLoader(
                size: AppLoaderSize.large,
                color: context.semantic.success,
                message: 'Custom color',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _skeletons(BuildContext context) {
    return GalleryGroup(
      title: 'Skeleton loaders',
      description: 'Shimmer placeholders (static when animations are off).',
      children: [
        const GalleryItem(
          title: 'Shapes',
          child: Row(
            children: [
              AppSkeleton.circle(),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  children: [
                    AppSkeleton.line(),
                    SizedBox(height: AppSpacing.sm),
                    AppSkeleton.rect(height: AppSpacing.xxxl),
                  ],
                ),
              ),
            ],
          ),
        ),
        const GalleryItem(
          title: 'Composites',
          child: Column(
            children: [
              AppSkeleton.listTile(),
              AppSkeleton.listTile(lines: 3, showAvatar: false),
              SizedBox(height: AppSpacing.sm),
              AppSkeleton.paragraph(),
            ],
          ),
        ),
        GalleryItem(
          title: 'isLoading wrapper',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Loading'),
                value: _skeletonLoading,
                onChanged: (v) => setState(() => _skeletonLoading = v),
              ),
              AppSkeleton.listTile(
                isLoading: _skeletonLoading,
                child: const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Icon(Icons.person)),
                  title: Text('Jane Doe'),
                  subtitle: Text('Loaded content'),
                ),
              ),
            ],
          ),
        ),
        GalleryItem(
          title: 'Customized',
          child: AppSkeleton.rect(
            height: AppSpacing.xxxl,
            baseColor: context.colors.primaryContainer,
            highlightColor: context.colors.primary.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
        ),
      ],
    );
  }

  Widget _states(BuildContext context) {
    return GalleryGroup(
      title: 'Empty & error states',
      children: [
        GalleryItem(
          title: 'Empty state',
          child: AppEmptyState(
            title: 'No orders yet',
            message: 'When you place an order it will show up here.',
            icon: Icons.receipt_long_outlined,
            actionLabel: 'Start shopping',
            onAction: () => _setResult('Empty state action'),
          ),
        ),
        const GalleryItem(
          title: 'Empty state (compact, no action)',
          child: AppEmptyState(
            compact: true,
            title: 'Nothing here',
            message: 'Try a different filter.',
          ),
        ),
        GalleryItem(
          title: 'Error state',
          description: 'Retries: $_retryCount',
          child: AppErrorState(
            message: 'We could not load this page. Check your connection.',
            onRetry: () => setState(() => _retryCount++),
          ),
        ),
        GalleryItem(
          title: 'Error state (custom icon, no retry)',
          child: AppErrorState(
            compact: true,
            title: 'Offline',
            message: 'You appear to be offline.',
            icon: Icons.wifi_off,
            iconColor: context.semantic.warning,
          ),
        ),
      ],
    );
  }

  Widget _tooltips(BuildContext context) {
    return GalleryGroup(
      title: 'Tooltips',
      description: 'Hover or long-press.',
      children: [
        GalleryItem(
          title: 'Variants',
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppTooltip(
                message: 'Shown below',
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.info_outline),
                ),
              ),
              AppTooltip(
                message: 'Shown above',
                preferBelow: false,
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.help_outline),
                ),
              ),
              AppTooltip(
                message: 'Rich tooltip',
                richMessage: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Bold ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onInverseSurface,
                      ),
                    ),
                    const TextSpan(text: 'and regular text'),
                  ],
                ),
                child: const Chip(label: Text('Rich')),
              ),
              AppTooltip(
                message: 'Custom colors',
                backgroundColor: context.colors.primary,
                textColor: context.colors.onPrimary,
                triggerMode: TooltipTriggerMode.tap,
                child: const Chip(label: Text('Tap me')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sheets(BuildContext context) {
    return GalleryGroup(
      title: 'Bottom sheets',
      children: [
        GalleryItem(
          title: 'Bottom sheet & action sheet',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: () async {
                  final result = await showAppBottomSheet<bool>(
                    context,
                    title: 'Filters',
                    child: const Text(
                      'Any widget can go here. The body scrolls when '
                      'it gets too tall.',
                    ),
                    actions: [
                      Builder(
                        builder: (ctx) => TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Reset'),
                        ),
                      ),
                      Builder(
                        builder: (ctx) => FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  );
                  _setResult('Bottom sheet: $result');
                },
                child: const Text('Bottom sheet'),
              ),
              OutlinedButton(
                onPressed: () async {
                  await showAppBottomSheet<void>(
                    context,
                    title: 'Tall content',
                    isScrollControlled: true,
                    child: Column(
                      children: [
                        for (var i = 1; i <= 30; i++)
                          ListTile(title: Text('Row $i')),
                      ],
                    ),
                  );
                  _setResult('Scroll-controlled sheet closed');
                },
                child: const Text('Scroll controlled'),
              ),
              OutlinedButton(
                onPressed: () async {
                  final choice = await showAppActionSheet<String>(
                    context,
                    title: 'Share',
                    message: 'Choose an option',
                    actions: const [
                      AppBottomSheetAction(
                        label: 'Copy link',
                        value: 'copy',
                        icon: Icons.link,
                      ),
                      AppBottomSheetAction(
                        label: 'Email',
                        value: 'email',
                        icon: Icons.email_outlined,
                      ),
                      AppBottomSheetAction(
                        label: 'Print (disabled)',
                        value: 'print',
                        icon: Icons.print_outlined,
                        enabled: false,
                      ),
                      AppBottomSheetAction(
                        label: 'Delete',
                        value: 'delete',
                        icon: Icons.delete_outline,
                        isDestructive: true,
                      ),
                    ],
                  );
                  _setResult('Action sheet: $choice');
                },
                child: const Text('Action sheet'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _overlays(BuildContext context) {
    return GalleryGroup(
      title: 'Overlays',
      children: [
        GalleryItem(
          title: 'Modal overlay',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: () async {
                final result = await AppModalOverlay.show<int>(
                  context,
                  builder: (ctx) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Rate us', style: ctx.textStyles.titleLarge),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 1; i <= 5; i++)
                            IconButton(
                              tooltip: '$i stars',
                              onPressed: () => Navigator.of(ctx).pop(i),
                              icon: const Icon(Icons.star_outline),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
                _setResult('Modal overlay: $result');
              },
              child: const Text('Open modal overlay'),
            ),
          ),
        ),
        GalleryItem(
          title: 'Loading overlay (wrapper)',
          description: 'Blocks input to the card for 2 seconds.',
          child: AppLoadingOverlay(
            isLoading: _wrapperLoading,
            message: 'Saving…',
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('A form or card behind the overlay.'),
                    const SizedBox(height: AppSpacing.xxxl),
                    FilledButton(
                      onPressed: _simulateWrapperLoading,
                      child: const Text('Simulate loading'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        GalleryItem(
          title: 'Full-screen loading overlay',
          description: 'Imperative show(); hides after 2 seconds.',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              onPressed: _simulateFullScreenLoading,
              child: const Text('Simulate full-screen loading'),
            ),
          ),
        ),
      ],
    );
  }
}
