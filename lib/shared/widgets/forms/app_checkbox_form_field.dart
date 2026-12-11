import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_checkbox.dart';
import 'app_validators.dart';

/// [AppCheckbox] that participates in a [Form] and shows a validation error,
/// e.g. a mandatory "I accept the terms" box.
///
/// [isRequired] fails validation unless checked.
///
/// ```dart
/// AppCheckboxFormField(
///   label: 'I accept the terms and conditions',
///   value: accepted,
///   isRequired: true,
///   onChanged: (v) => setState(() => accepted = v),
/// )
/// ```
class AppCheckboxFormField extends StatelessWidget {
  const AppCheckboxFormField({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.subtitle,
    this.labelWidget,
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.enabled = true,
    this.autovalidateMode,
    this.activeColor,
    this.errorColor,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? subtitle;
  final Widget? labelWidget;
  final bool isRequired;

  /// Defaults to [AppValidationMessages.mustAccept].
  final String? requiredMessage;
  final FormFieldValidator<bool>? validator;
  final bool enabled;
  final AutovalidateMode? autovalidateMode;
  final Color? activeColor;
  final Color? errorColor;

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      autovalidateMode: autovalidateMode,
      validator: AppValidators.compose<bool>([
        if (isRequired) AppValidators.mustBeTrue(message: requiredMessage),
        validator,
      ]),
      builder: (state) {
        final error = state.errorText;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCheckbox(
              value: state.value ?? false,
              label: label == null ? null : '$label${isRequired ? ' *' : ''}',
              labelWidget: labelWidget,
              subtitle: subtitle,
              enabled: enabled,
              isError: error != null,
              activeColor: activeColor,
              onChanged: (v) {
                final next = v ?? false;
                state.didChange(next);
                onChanged?.call(next);
              },
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.lg,
                  bottom: AppSpacing.xs,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: errorColor ?? context.colors.error,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
