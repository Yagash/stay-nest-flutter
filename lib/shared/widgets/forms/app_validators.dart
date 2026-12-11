import 'package:flutter/widgets.dart';

/// Centralized validation messages used by [AppValidators] and the form
/// widgets. Every entry is a mutable static so apps can localize or override
/// them once at startup:
///
/// ```dart
/// AppValidationMessages.required = (field) => '${field ?? 'Champ'} requis';
/// AppValidationMessages.email = 'Adresse e-mail invalide';
/// ```
class AppValidationMessages {
  AppValidationMessages._();

  static String Function(String? fieldName) required = (fieldName) =>
      fieldName == null || fieldName.isEmpty
      ? 'This field is required'
      : '$fieldName is required';

  static String email = 'Enter a valid email address';

  static String Function(int min) minLength = (min) =>
      'Must be at least $min characters';

  static String Function(int max) maxLength = (max) =>
      'Must be at most $max characters';

  static String invalidFormat = 'Invalid format';

  static String numeric = 'Enter a valid number';

  static String phone = 'Enter a valid phone number';

  static String mismatch = 'Values do not match';

  static String mustAccept = 'You must accept to continue';

  /// Restores every message to its built-in English default.
  static void reset() {
    required = (fieldName) => fieldName == null || fieldName.isEmpty
        ? 'This field is required'
        : '$fieldName is required';
    email = 'Enter a valid email address';
    minLength = (min) => 'Must be at least $min characters';
    maxLength = (max) => 'Must be at most $max characters';
    invalidFormat = 'Invalid format';
    numeric = 'Enter a valid number';
    phone = 'Enter a valid phone number';
    mismatch = 'Values do not match';
    mustAccept = 'You must accept to continue';
  }
}

/// Reusable [FormFieldValidator]s. All validators except [required] /
/// [requiredValue] accept empty input (combine with [required] via [compose]).
///
/// ```dart
/// AppTextField(
///   label: 'Email',
///   validator: AppValidators.compose([
///     AppValidators.required(fieldName: 'Email'),
///     AppValidators.email(),
///   ]),
/// )
/// ```
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$",
  );

  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  static bool _isEmpty(String? v) => v == null || v.trim().isEmpty;

  /// Fails on null / blank strings.
  static FormFieldValidator<String> required({
    String? message,
    String? fieldName,
  }) {
    return (v) => _isEmpty(v)
        ? message ?? AppValidationMessages.required(fieldName)
        : null;
  }

  /// Fails when the value is null (dropdowns, dates, times...). Strings are
  /// treated like [required].
  static FormFieldValidator<T> requiredValue<T>({
    String? message,
    String? fieldName,
  }) {
    return (v) {
      final empty = v == null || (v is String && v.trim().isEmpty);
      return empty
          ? message ?? AppValidationMessages.required(fieldName)
          : null;
    };
  }

  /// Requires `true` (e.g. "accept terms").
  static FormFieldValidator<bool> mustBeTrue({String? message}) {
    return (v) =>
        v == true ? null : message ?? AppValidationMessages.mustAccept;
  }

  static FormFieldValidator<String> email({String? message}) {
    return (v) => _isEmpty(v) || _emailRegex.hasMatch(v!.trim())
        ? null
        : message ?? AppValidationMessages.email;
  }

  static FormFieldValidator<String> minLength(int min, {String? message}) {
    return (v) => _isEmpty(v) || v!.length >= min
        ? null
        : message ?? AppValidationMessages.minLength(min);
  }

  static FormFieldValidator<String> maxLength(int max, {String? message}) {
    return (v) => v == null || v.length <= max
        ? null
        : message ?? AppValidationMessages.maxLength(max);
  }

  static FormFieldValidator<String> pattern(RegExp regex, {String? message}) {
    return (v) => _isEmpty(v) || regex.hasMatch(v!)
        ? null
        : message ?? AppValidationMessages.invalidFormat;
  }

  /// Accepts integers and decimals (optionally negative).
  static FormFieldValidator<String> numeric({String? message}) {
    return (v) => _isEmpty(v) || num.tryParse(v!.trim()) != null
        ? null
        : message ?? AppValidationMessages.numeric;
  }

  /// 7-15 digits with optional leading `+`; spaces, dashes, dots and
  /// parentheses are ignored.
  static FormFieldValidator<String> phone({String? message}) {
    return (v) {
      if (_isEmpty(v)) return null;
      final cleaned = v!.replaceAll(RegExp(r'[\s\-().]'), '');
      return _phoneRegex.hasMatch(cleaned)
          ? null
          : message ?? AppValidationMessages.phone;
    };
  }

  /// Fails unless the value equals [other]() (e.g. confirm password).
  static FormFieldValidator<String> match(
    String? Function() other, {
    String? message,
  }) {
    return (v) => (v ?? '') == (other() ?? '')
        ? null
        : message ?? AppValidationMessages.mismatch;
  }

  /// Runs [validators] in order and returns the first error.
  static FormFieldValidator<T> compose<T>(
    List<FormFieldValidator<T>?> validators,
  ) {
    return (v) {
      for (final validator in validators) {
        final error = validator?.call(v);
        if (error != null) return error;
      }
      return null;
    };
  }
}
