import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Builds the label for a form field, appending a " *" marker in the error
/// color when [isRequired]. Screen readers hear "<label>, required".
///
/// ```dart
/// InputDecoration(label: appFieldLabel(context, 'Email', isRequired: true))
/// ```
Widget appFieldLabel(
  BuildContext context,
  String label, {
  bool isRequired = false,
  Color? requiredColor,
}) {
  if (!isRequired) return Text(label);
  return Semantics(
    label: '$label, required',
    excludeSemantics: true,
    child: Text.rich(
      TextSpan(
        text: label,
        children: [
          TextSpan(
            text: ' *',
            style: TextStyle(color: requiredColor ?? context.colors.error),
          ),
        ],
      ),
    ),
  );
}

/// Returns an [InputDecoration] that inherits everything from the theme's
/// `inputDecorationTheme` and applies only the given overrides. Used by all
/// App form fields so they look identical.
///
/// [borderRadius] re-shapes every outline border while keeping the theme's
/// border colors / widths.
///
/// ```dart
/// TextField(decoration: appInputDecoration(context, label: 'Name'))
/// ```
InputDecoration appInputDecoration(
  BuildContext context, {
  String? label,
  bool isRequired = false,
  String? hint,
  String? helperText,
  String? errorText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color? fillColor,
  BorderRadius? borderRadius,
  EdgeInsetsGeometry? contentPadding,
  bool enabled = true,
  String? counterText,
}) {
  var decoration = InputDecoration(
    label: label == null
        ? null
        : appFieldLabel(context, label, isRequired: isRequired),
    hintText: hint,
    helperText: helperText,
    helperMaxLines: 3,
    errorText: errorText,
    errorMaxLines: 3,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    fillColor: fillColor,
    contentPadding: contentPadding,
    enabled: enabled,
    counterText: counterText,
  );
  if (borderRadius != null) {
    final theme = Theme.of(context).inputDecorationTheme;
    InputBorder? reshape(InputBorder? b) => switch (b) {
      OutlineInputBorder() => b.copyWith(borderRadius: borderRadius),
      null => OutlineInputBorder(borderRadius: borderRadius),
      _ => b,
    };
    decoration = decoration.copyWith(
      border: reshape(theme.border),
      enabledBorder: reshape(theme.enabledBorder),
      focusedBorder: reshape(theme.focusedBorder),
      errorBorder: reshape(theme.errorBorder),
      focusedErrorBorder: reshape(theme.focusedErrorBorder),
      disabledBorder: reshape(theme.disabledBorder),
    );
  }
  return decoration;
}
