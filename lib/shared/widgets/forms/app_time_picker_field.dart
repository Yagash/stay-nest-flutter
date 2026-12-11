import 'package:flutter/material.dart';

import 'app_input_decoration.dart';
import 'app_picker_field_shell.dart';
import 'app_validators.dart';

/// Read-only form field that opens [showTimePicker] and displays the chosen
/// time via `MaterialLocalizations.formatTimeOfDay` (respects 24h setting).
///
/// ```dart
/// AppTimePickerField(
///   label: 'Preferred call time',
///   value: time,
///   onChanged: (t) => setState(() => time = t),
/// )
/// ```
class AppTimePickerField extends StatelessWidget {
  const AppTimePickerField({
    super.key,
    this.label,
    this.value,
    this.onChanged,
    this.hint = 'Select time',
    this.isRequired = false,
    this.requiredMessage,
    this.validator,
    this.enabled = true,
    this.showClearButton = true,
    this.helperText,
    this.timeFormatter,
    this.initialEntryMode = TimePickerEntryMode.dial,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
  });

  final String? label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;
  final String? hint;
  final bool isRequired;
  final String? requiredMessage;
  final FormFieldValidator<TimeOfDay>? validator;
  final bool enabled;
  final bool showClearButton;
  final String? helperText;

  /// Defaults to `MaterialLocalizations.formatTimeOfDay`.
  final String Function(TimeOfDay time)? timeFormatter;
  final TimePickerEntryMode initialEntryMode;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return FormField<TimeOfDay>(
      key: ValueKey(value),
      initialValue: value,
      enabled: enabled,
      autovalidateMode: autovalidateMode,
      validator: AppValidators.compose<TimeOfDay>([
        if (isRequired)
          AppValidators.requiredValue<TimeOfDay>(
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
            : timeFormatter?.call(current) ??
                  loc.formatTimeOfDay(
                    current,
                    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                      context,
                    ),
                  );

        Future<void> pick() async {
          final picked = await showTimePicker(
            context: context,
            initialTime: current ?? TimeOfDay.now(),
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
          semanticsHint: 'Opens time picker',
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
            prefixIcon: const Icon(Icons.schedule),
            suffixIcon: showClearButton && current != null && enabled
                ? IconButton(
                    tooltip: 'Clear time',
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
