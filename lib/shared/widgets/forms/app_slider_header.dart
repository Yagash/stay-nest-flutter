import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Header row shared by `AppSlider` and `AppRangeSlider`: label on the start
/// side, formatted value on the end side.
class AppSliderHeader extends StatelessWidget {
  const AppSliderHeader({
    super.key,
    this.label,
    this.valueText,
    this.enabled = true,
  });

  final String? label;
  final String? valueText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (label == null && valueText == null) return const SizedBox.shrink();
    final muted = context.colors.onSurface.withValues(alpha: 0.38);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppSpacing.sm,
        children: [
          if (label != null)
            Text(
              label!,
              style: context.textStyles.bodyLarge?.copyWith(
                color: enabled ? context.colors.onSurfaceVariant : muted,
              ),
            ),
          if (valueText != null)
            ExcludeSemantics(
              child: Text(
                valueText!,
                style: context.textStyles.labelLarge?.copyWith(
                  color: enabled ? context.colors.primary : muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
