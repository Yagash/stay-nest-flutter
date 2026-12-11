import 'package:flutter/material.dart';

import '../../../shared_widgets.dart';
import '../gallery_layout.dart';

/// Runtime theme controls + a view of every design token.
class ThemeGallerySection extends StatelessWidget {
  const ThemeGallerySection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.watch(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GalleryGroup(
          title: 'Global theme',
          description:
              'Colours are fixed to the StayNest logo: navy (primary), orange '
              '(secondary) and leaf green (tertiary). Theme mode changes '
              'ThemeController; every component reads its colours from the theme, '
              'so it updates without any code change. The choice is saved.',
          children: [
            GalleryItem(
              title: 'Theme mode',
              child: Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode),
                      ),
                    ],
                    selected: {controller.mode},
                    onSelectionChanged: (s) => controller.setMode(s.first),
                  ),
                  TextButton.icon(
                    onPressed: controller.reset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset to defaults'),
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Light and dark side by side',
              description: 'The same widgets rendered with AppTheme.light and AppTheme.dark.',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final light = _ThemePreview(
                    theme: AppTheme.light(),
                    label: 'Light',
                  );
                  final dark = _ThemePreview(
                    theme: AppTheme.dark(),
                    label: 'Dark',
                  );
                  if (constraints.maxWidth < 560) {
                    return Column(
                      children: [
                        light,
                        const SizedBox(height: AppSpacing.md),
                        dark,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: light),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: dark),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Color tokens',
          children: [
            GalleryItem(
              title: 'ColorScheme (StayNest brand)',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _ColorChip(
                    'primary',
                    context.colors.primary,
                    context.colors.onPrimary,
                  ),
                  _ColorChip(
                    'primaryContainer',
                    context.colors.primaryContainer,
                    context.colors.onPrimaryContainer,
                  ),
                  _ColorChip(
                    'secondary',
                    context.colors.secondary,
                    context.colors.onSecondary,
                  ),
                  _ColorChip(
                    'secondaryContainer',
                    context.colors.secondaryContainer,
                    context.colors.onSecondaryContainer,
                  ),
                  _ColorChip(
                    'tertiary',
                    context.colors.tertiary,
                    context.colors.onTertiary,
                  ),
                  _ColorChip(
                    'surface',
                    context.colors.surface,
                    context.colors.onSurface,
                  ),
                  _ColorChip(
                    'surfaceContainerHighest',
                    context.colors.surfaceContainerHighest,
                    context.colors.onSurface,
                  ),
                  _ColorChip(
                    'outline',
                    context.colors.outline,
                    context.colors.surface,
                  ),
                  _ColorChip(
                    'outlineVariant',
                    context.colors.outlineVariant,
                    context.colors.onSurface,
                  ),
                  _ColorChip(
                    'error',
                    context.colors.error,
                    context.colors.onError,
                  ),
                  _ColorChip(
                    'disabled',
                    context.theme.disabledColor,
                    context.colors.surface,
                  ),
                ],
              ),
            ),
            GalleryItem(
              title: 'Semantic colors (AppSemanticColors extension)',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final intent in AppIntent.values) ...[
                    _ColorChip(
                      intent.name,
                      context.semantic.forIntent(intent).main,
                      context.semantic.forIntent(intent).onMain,
                    ),
                    _ColorChip(
                      '${intent.name}Container',
                      context.semantic.forIntent(intent).container,
                      context.semantic.forIntent(intent).onContainer,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Typography',
          children: [
            GalleryItem(
              title: 'TextTheme (AppTextStyles)',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (name, style) in [
                    ('headlineMedium', context.textStyles.headlineMedium),
                    ('headlineSmall', context.textStyles.headlineSmall),
                    ('titleLarge', context.textStyles.titleLarge),
                    ('titleMedium', context.textStyles.titleMedium),
                    ('bodyLarge', context.textStyles.bodyLarge),
                    ('bodyMedium', context.textStyles.bodyMedium),
                    ('bodySmall', context.textStyles.bodySmall),
                    ('labelLarge', context.textStyles.labelLarge),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Text(name, style: style),
                    ),
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          title: 'Spacing, radius and elevation',
          children: [
            GalleryItem(
              title: 'AppSpacing',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (name, value) in const [
                    ('xs', AppSpacing.xs),
                    ('sm', AppSpacing.sm),
                    ('md', AppSpacing.md),
                    ('lg', AppSpacing.lg),
                    ('xl', AppSpacing.xl),
                    ('xxl', AppSpacing.xxl),
                    ('xxxl', AppSpacing.xxxl),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            child: Text(
                              '$name ${value.toInt()}',
                              style: context.textStyles.bodySmall,
                            ),
                          ),
                          Container(
                            width: value,
                            height: AppSpacing.md,
                            decoration: BoxDecoration(
                              color: context.colors.primary,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            GalleryItem(
              title: 'AppRadius and AppShadows',
              child: Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  for (final (name, radius, shadow) in [
                    (
                      'sm',
                      AppRadius.sm,
                      AppShadows.small(context.colors.shadow),
                    ),
                    (
                      'md',
                      AppRadius.md,
                      AppShadows.small(context.colors.shadow),
                    ),
                    (
                      'lg',
                      AppRadius.lg,
                      AppShadows.medium(context.colors.shadow),
                    ),
                    (
                      'xl',
                      AppRadius.xl,
                      AppShadows.medium(context.colors.shadow),
                    ),
                    (
                      'xxl',
                      AppRadius.xxl,
                      AppShadows.large(context.colors.shadow),
                    ),
                  ])
                    Container(
                      width: 72,
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(radius),
                        boxShadow: shadow,
                      ),
                      child: Text(name, style: context.textStyles.labelLarge),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip(this.name, this.color, this.onColor);

  final String name;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Text(
        name,
        style: context.textStyles.labelMedium?.copyWith(color: onColor),
      ),
    );
  }
}

/// Renders a few widgets under a forced theme so light & dark can be compared.
class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.theme, required this.label});

  final ThemeData theme;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: DefaultTextStyle(
            style: context.textStyles.bodyMedium!.copyWith(
              color: context.colors.onSurface,
            ),
            child: const ThemePreviewContent(),
          ),
        ),
      ),
    );
  }
}

/// Sample content shown in each light/dark preview panel — real library
/// components, so this proves they follow whichever theme wraps them.
class ThemePreviewContent extends StatefulWidget {
  const ThemePreviewContent({super.key});

  @override
  State<ThemePreviewContent> createState() => _ThemePreviewContentState();
}

class _ThemePreviewContentState extends State<ThemePreviewContent> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview',
          style: context.textStyles.titleMedium?.copyWith(
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(label: 'Primary', onPressed: () {}),
            AppButton(
              label: 'Outlined',
              variant: AppButtonVariant.outlined,
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppBadge(label: 'Active', intent: AppIntent.success),
            AppBadge(label: 'Pending', intent: AppIntent.warning),
            AppBadge(label: 'Failed', intent: AppIntent.error),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const AppAlert(
          intent: AppIntent.info,
          message: 'Alerts use semantic colors.',
        ),
        const SizedBox(height: AppSpacing.md),
        const AppTextField(label: 'Text field', hint: 'Type here'),
        const SizedBox(height: AppSpacing.sm),
        AppSwitch(
          value: _enabled,
          label: 'Switch',
          onChanged: (v) => setState(() => _enabled = v),
        ),
        const AppLinearProgress(value: 0.6, showPercentage: true),
      ],
    );
  }
}
