import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/theme.dart';
import 'app_input_decoration.dart';
import 'app_validators.dart';

/// Themed text input built on [TextFormField].
///
/// [isRequired] adds a red " *" to the label and a required validator (run
/// before [validator]). Styling comes from the global `inputDecorationTheme`;
/// [fillColor], [borderRadius] and [contentPadding] override it per field.
///
/// ```dart
/// AppTextField(
///   label: 'Email',
///   isRequired: true,
///   keyboardType: TextInputType.emailAddress,
///   validator: AppValidators.email(),
/// )
///
/// AppTextField.multiline(label: 'Bio', maxLength: 200)
/// ```
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.maxLength,
    this.showCounter = false,
    this.helperText,
    this.focusNode,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
    this.contentPadding,
    this.textStyle,
  });

  /// Multiline variant: 3-6 lines, multiline keyboard, newline action and a
  /// character counter.
  const AppTextField.multiline({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.onChanged,
    this.onTap,
    this.maxLength,
    this.helperText,
    this.focusNode,
    this.autofillHints,
    this.inputFormatters,
    this.minLines = 3,
    this.maxLines = 6,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
    this.contentPadding,
    this.textStyle,
    this.textCapitalization = TextCapitalization.sentences,
  }) : obscureText = false,
       keyboardType = TextInputType.multiline,
       textInputAction = TextInputAction.newline,
       onSubmitted = null,
       showCounter = true;

  final String? label;
  final String? hint;
  final TextEditingController? controller;

  /// Ignored when [controller] is provided.
  final String? initialValue;
  final bool isRequired;

  /// Overrides [AppValidationMessages.required] for this field.
  final String? requiredMessage;
  final FormFieldValidator<String>? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  /// Enforced limit; also shows the "n/max" counter.
  final int? maxLength;

  /// Shows a plain character count when [maxLength] is null.
  final bool showCounter;
  final String? helperText;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLines;
  final int? minLines;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;

  FormFieldValidator<String>? get _validator {
    if (!isRequired) return validator;
    return AppValidators.compose([
      AppValidators.required(message: requiredMessage, fieldName: label),
      validator,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      maxLength: maxLength,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      autofillHints: enabled ? autofillHints : null,
      inputFormatters: inputFormatters,
      autovalidateMode: autovalidateMode,
      validator: _validator,
      style: textStyle,
      buildCounter: showCounter && maxLength == null
          ? (
              context, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => Semantics(
              liveRegion: isFocused,
              child: Text(
                '$currentLength',
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            )
          : null,
      decoration: appInputDecoration(
        context,
        label: label,
        isRequired: isRequired,
        hint: hint,
        helperText: helperText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        fillColor: fillColor,
        borderRadius: borderRadius,
        contentPadding: contentPadding,
        enabled: enabled,
      ),
    );
  }
}
