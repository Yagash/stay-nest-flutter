import 'package:flutter/material.dart';

import 'app_input_decoration.dart';
import 'app_picker_field_shell.dart';
import 'app_validators.dart';

/// Read-only form field that opens [showDatePicker] and displays the chosen
/// date via `MaterialLocalizations.formatShortDate`.
///
/// Controlled through [value] + [onChanged]; works inside a [Form] with
/// [isRequired] / [validator]. [showClearButton] adds a clear action.
///
/// ```dart
/// AppDatePickerField(
///   label: 'Date of birth',
///   value: dob,
///   firstDate: DateTime(1900),
///   lastDate: DateTime.now(),
///   isRequired: true,
///   onChanged: (d) => setState(() => dob = d),
/// )
/// ```
class AppDatePickerField extends StatelessWidget {
  const AppDatePickerField({
    super.key,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.value,
    this.onChanged,
    this.hint = 'Select date',
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.enabled = true,
    this.showClearButton = true,
    this.helperText,
    this.dateFormatter,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final String? label;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final String? hint;
  final bool isRequired;
  final String? requiredMessage;
  final FormFieldValidator<DateTime>? validator;
  final bool enabled;
  final bool showClearButton;
  final String? helperText;

  /// Defaults to `MaterialLocalizations.formatShortDate`.
  final String Function(DateTime date)? dateFormatter;
  final DatePickerEntryMode initialEntryMode;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      autovalidateMode: autovalidateMode,
      validator: AppValidators.compose<DateTime>([
        if (isRequired)
          AppValidators.requiredValue<DateTime>(
            message: requiredMessage,
            fieldName: label,
          ),
        validator,
      ]),
      builder: (state) {
        final loc = MaterialLocalizations.of(context);
        final current = state.value;
        final text = current == null
            ? null
            : (dateFormatter ?? loc.formatShortDate)(current);

        Future<void> pick() async {
          final now = DateTime.now();
          final initial =
              current ??
              (now.isBefore(firstDate)
                  ? firstDate
                  : now.isAfter(lastDate)
                  ? lastDate
                  : now);
          final picked = await showDatePicker(
            context: context,
            initialDate: initial,
            firstDate: firstDate,
            lastDate: lastDate,
            initialEntryMode: initialEntryMode,
            helpText: label,
          );
          if (picked != null) {
            state.didChange(picked);
            onChanged?.call(picked);
          }
        }

        void clear() {
          state.didChange(null);
          onChanged?.call(null);
        }

        return AppPickerFieldShell(
          text: text,
          enabled: enabled,
          onTap: pick,
          semanticsHint: 'Opens date picker',
          decoration: appInputDecoration(
            context,
            label: label,
            isRequired: isRequired,
            hint: hint,
            helperText: helperText,
            errorText: state.errorText,
            fillColor: fillColor,
            borderRadius: borderRadius,
            enabled: enabled,
            prefixIcon: const Icon(Icons.calendar_today_outlined),
            suffixIcon: showClearButton && current != null && enabled
                ? IconButton(
                    tooltip: 'Clear date',
                    onPressed: clear,
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        );
      },
    );
  }
}
