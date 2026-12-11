import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Labeled checkbox; the whole row (>= 48 px tall) toggles the value.
///
/// With [tristate] the value cycles false -> true -> null.
///
/// ```dart
/// AppCheckbox(
///   value: newsletter,
///   label: 'Subscribe to newsletter',
///   subtitle: 'One email per month',
///   onChanged: (v) => setState(() => newsletter = v ?? false),
/// )
/// ```
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.subtitle,
    this.labelWidget,
    this.enabled = true,
    this.tristate = false,
    this.isError = false,
    this.activeColor,
    this.checkColor,
    this.contentPadding,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final String? label;
  final String? subtitle;

  /// Custom label (e.g. with a link); takes precedence over [label].
  final Widget? labelWidget;
  final bool enabled;
  final bool tristate;

  /// Draws the box in the error color (used by [AppCheckboxFormField]).
  final bool isError;
  final Color? activeColor;
  final Color? checkColor;

  /// Defaults to zero horizontal padding so it lines up with text fields.
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final title = labelWidget ?? (label == null ? null : Text(label!));
    return CheckboxListTile(
      value: value,
      tristate: tristate,
      onChanged: enabled ? onChanged : null,
      enabled: enabled && onChanged != null,
      isError: isError,
      title: title,
      subtitle: subtitle == null ? null : Text(subtitle!),
      activeColor: activeColor,
      checkColor: checkColor,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding:
          contentPadding ??
          const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}
