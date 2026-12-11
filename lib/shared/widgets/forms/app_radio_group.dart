import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// One choice of an [AppRadioGroup].
@immutable
class AppRadioOption<T> {
  const AppRadioOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String? subtitle;
  final bool enabled;
}

/// A labeled set of radio buttons laid out vertically or horizontally
/// (wrapping). Uses the [RadioGroup] ancestor API; each option row is a
/// >= 48 px touch target.
///
/// ```dart
/// AppRadioGroup<String>(
///   label: 'Plan',
///   value: plan,
///   axis: Axis.horizontal,
///   options: const [
///     AppRadioOption(value: 'free', label: 'Free'),
///     AppRadioOption(value: 'pro', label: 'Pro'),
///   ],
///   onChanged: (v) => setState(() => plan = v),
/// )
/// ```
class AppRadioGroup<T> extends StatelessWidget {
  const AppRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.isRequired = false,
    this.axis = Axis.vertical,
    this.enabled = true,
    this.errorText,
    this.activeColor,
  });

  final List<AppRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? label;

  /// Only adds the " *" marker; validate via your own logic / [errorText].
  final bool isRequired;
  final Axis axis;
  final bool enabled;
  final String? errorText;
  final Color? activeColor;

  bool get _active => enabled && onChanged != null;

  @override
  Widget build(BuildContext context) {
    final children = [for (final o in options) _option(context, o)];
    final labelStyle = context.textStyles.bodyLarge?.copyWith(
      color: _active
          ? context.colors.onSurfaceVariant
          : context.colors.onSurface.withValues(alpha: 0.38),
    );
    return Semantics(
      container: true,
      label: label,
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (v) {
          if (v != null && _active) onChanged!(v);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null)
              ExcludeSemantics(
                child: Text.rich(
                  TextSpan(
                    text: label,
                    children: [
                      if (isRequired)
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: context.colors.error),
                        ),
                    ],
                  ),
                  style: labelStyle,
                ),
              ),
            if (axis == Axis.vertical)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              )
            else
              Wrap(spacing: AppSpacing.sm, children: children),
            if (errorText != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.lg),
                child: Text(
                  errorText!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, AppRadioOption<T> o) {
    final enabled = _active && o.enabled;
    final textColor = enabled
        ? context.colors.onSurface
        : context.colors.onSurface.withValues(alpha: 0.38);
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: enabled ? () => onChanged!(o.value) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: axis == Axis.vertical
                ? MainAxisSize.max
                : MainAxisSize.min,
            children: [
              Radio<T>(
                value: o.value,
                enabled: enabled,
                activeColor: activeColor,
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        o.label,
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: textColor,
                        ),
                      ),
                      if (o.subtitle != null)
                        Text(
                          o.subtitle!,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
