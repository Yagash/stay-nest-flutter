import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// A themed toggle switch with an optional [label] and [subtitle].
///
/// When a label is given the whole row is tappable (tapping the label
/// toggles the switch) and is announced as a single toggle to screen
/// readers.
///
/// ```dart
/// AppSwitch(
///   value: notifications,
///   label: 'Notifications',
///   subtitle: 'Push alerts for new orders',
///   onChanged: (v) => setState(() => notifications = v),
/// )
/// ```
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.enabled = true,
    this.activeTrackColor,
    this.semanticLabel,
    this.padding,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? subtitle;

  /// When false (or [onChanged] is null) the switch is disabled.
  final bool enabled;
  final Color? activeTrackColor;

  /// Screen reader label when there's no visible [label].
  final String? semanticLabel;
  final EdgeInsetsGeometry? padding;

  bool get _isEnabled => enabled && onChanged != null;

  @override
  Widget build(BuildContext context) {
    final toggle = Switch(
      value: value,
      onChanged: _isEnabled ? onChanged : null,
      activeTrackColor: activeTrackColor,
    );

    if (label == null) {
      return Semantics(label: semanticLabel, child: toggle);
    }

    final disabledColor = context.colors.onSurface.withValues(alpha: 0.38);
    return MergeSemantics(
      child: InkWell(
        onTap: _isEnabled ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Padding(
            padding:
                padding ??
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label!,
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: _isEnabled ? null : disabledColor,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: _isEnabled
                                ? context.colors.onSurfaceVariant
                                : disabledColor,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                toggle,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
