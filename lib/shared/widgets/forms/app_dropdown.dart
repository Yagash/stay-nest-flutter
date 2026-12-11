import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_input_decoration.dart';
import 'app_validators.dart';

/// One option of an [AppDropdown].
@immutable
class AppDropdownItem<T> {
  const AppDropdownItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
}

/// Themed single-select dropdown built on [DropdownButtonFormField].
///
/// Controlled through [value] + [onChanged]; [isRequired] adds a " *" label
/// marker and a required validator.
///
/// ```dart
/// AppDropdown<String>(
///   label: 'Country',
///   isRequired: true,
///   value: country,
///   items: const [
///     AppDropdownItem(value: 'in', label: 'India'),
///     AppDropdownItem(value: 'us', label: 'United States'),
///   ],
///   onChanged: (v) => setState(() => country = v),
/// )
/// ```
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.items,
    this.label,
    this.value,
    this.onChanged,
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.enabled = true,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
    this.menuMaxHeight,
  });

  final List<AppDropdownItem<T>> items;
  final String? label;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool isRequired;
  final String? requiredMessage;
  final FormFieldValidator<T>? validator;
  final bool enabled;
  final String? hint;
  final String? helperText;
  final Widget? prefixIcon;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final BorderRadius? borderRadius;
  final double? menuMaxHeight;

  @override
  Widget build(BuildContext context) {
    final active = enabled && onChanged != null;
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      menuMaxHeight: menuMaxHeight,
      autovalidateMode: autovalidateMode,
      borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.md),
      validator: isRequired
          ? AppValidators.compose<T>([
              AppValidators.requiredValue<T>(
                message: requiredMessage,
                fieldName: label,
              ),
              validator,
            ])
          : validator,
      hint: hint == null ? null : Text(hint!),
      onChanged: active ? onChanged : null,
      items: [
        for (final item in items)
          DropdownMenuItem<T>(
            value: item.value,
            enabled: item.enabled,
            child: Row(
              children: [
                if (item.icon != null) ...[
                  Icon(item.icon, size: AppSpacing.xl),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Text(item.label, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
      decoration: appInputDecoration(
        context,
        label: label,
        isRequired: isRequired,
        helperText: helperText,
        prefixIcon: prefixIcon,
        fillColor: fillColor,
        borderRadius: borderRadius,
        enabled: active,
      ),
    );
  }
}
