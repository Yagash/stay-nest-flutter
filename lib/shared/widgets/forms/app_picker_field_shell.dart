import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';

/// Tappable, read-only [InputDecorator] used by the date / time picker
/// fields. Shows [text] (or the decoration's hint when null).
///
/// ```dart
/// AppPickerFieldShell(
///   text: 'Jan 1, 2026',
///   decoration: appInputDecoration(context, label: 'Date'),
///   onTap: openPicker,
/// )
/// ```
class AppPickerFieldShell extends StatelessWidget {
  const AppPickerFieldShell({
    super.key,
    required this.text,
    required this.decoration,
    required this.onTap,
    this.enabled = true,
    this.semanticsHint,
  });

  final String? text;
  final InputDecoration decoration;
  final VoidCallback onTap;
  final bool enabled;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.bodyLarge?.copyWith(
      color: enabled
          ? context.colors.onSurface
          : context.colors.onSurface.withValues(alpha: 0.38),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      hint: semanticsHint,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InputDecorator(
          decoration: decoration,
          isEmpty: text == null,
          child: Text(text ?? '', style: style),
        ),
      ),
    );
  }
}
