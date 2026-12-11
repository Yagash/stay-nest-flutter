import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import 'app_text_field.dart';

/// Coarse password strength buckets used by [AppPasswordField].
enum PasswordStrength {
  empty('Empty'),
  weak('Weak'),
  medium('Medium'),
  strong('Strong');

  const PasswordStrength(this.label);
  final String label;
}

/// Default strength heuristic: length plus character variety.
PasswordStrength estimatePasswordStrength(String password) {
  if (password.isEmpty) return PasswordStrength.empty;
  var score = 0;
  if (password.length >= 8) score++;
  if (password.length >= 12) score++;
  if (RegExp('[a-z]').hasMatch(password) &&
      RegExp('[A-Z]').hasMatch(password)) {
    score++;
  }
  if (RegExp(r'\d').hasMatch(password)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
  if (score <= 2) return PasswordStrength.weak;
  if (score <= 3) return PasswordStrength.medium;
  return PasswordStrength.strong;
}

/// Password input with a show / hide toggle and an optional strength meter.
///
/// ```dart
/// AppPasswordField(
///   controller: password,
///   isRequired: true,
///   showStrengthIndicator: true,
///   validator: AppValidators.minLength(8),
/// )
/// ```
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    this.label = 'Password',
    this.hint,
    this.controller,
    this.isRequired = false,
    this.validator,
    this.enabled = true,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.helperText,
    this.focusNode,
    this.autofillHints = const [AutofillHints.password],
    this.showStrengthIndicator = false,
    this.strengthEstimator = estimatePasswordStrength,
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
    this.strengthLabelBuilder,
    this.autovalidateMode,
    this.fillColor,
    this.borderRadius,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final bool isRequired;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool showStrengthIndicator;
  final PasswordStrength Function(String password) strengthEstimator;
  final String showPasswordTooltip;
  final String hidePasswordTooltip;

  /// Text under the meter. Defaults to "Strength: <label>".
  final String Function(PasswordStrength strength)? strengthLabelBuilder;
  final AutovalidateMode? autovalidateMode;
  final Color? fillColor;
  final BorderRadius? borderRadius;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  TextEditingController? _internal;
  TextEditingController get _controller =>
      widget.controller ?? (_internal ??= TextEditingController());
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(AppPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internal)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _internal?.dispose();
    super.dispose();
  }

  void _onText() {
    if (widget.showStrengthIndicator && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final field = AppTextField(
      label: widget.label,
      hint: widget.hint,
      controller: _controller,
      isRequired: widget.isRequired,
      validator: widget.validator,
      enabled: widget.enabled,
      obscureText: _obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      helperText: widget.helperText,
      focusNode: widget.focusNode,
      autofillHints: widget.autofillHints,
      autovalidateMode: widget.autovalidateMode,
      fillColor: widget.fillColor,
      borderRadius: widget.borderRadius,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _obscured
            ? widget.showPasswordTooltip
            : widget.hidePasswordTooltip,
        onPressed: widget.enabled
            ? () => setState(() => _obscured = !_obscured)
            : null,
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    );
    if (!widget.showStrengthIndicator) return field;

    final strength = widget.strengthEstimator(_controller.text);
    final semantic = context.semantic;
    final (value, color) = switch (strength) {
      PasswordStrength.empty => (0.0, context.colors.outlineVariant),
      PasswordStrength.weak => (1 / 3, semantic.error),
      PasswordStrength.medium => (2 / 3, semantic.warning),
      PasswordStrength.strong => (1.0, semantic.success),
    };
    final text =
        widget.strengthLabelBuilder?.call(strength) ??
        'Strength: ${strength.label}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: text,
          liveRegion: true,
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: AppSpacing.xs,
                  color: color,
                  backgroundColor: context.colors.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                text,
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
