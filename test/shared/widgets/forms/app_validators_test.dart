import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state/shared/widgets/forms/app_password_field.dart';
import 'package:state/shared/widgets/forms/app_validators.dart';

void main() {
  tearDown(AppValidationMessages.reset);

  test('required', () {
    final v = AppValidators.required();
    expect(v(null), 'This field is required');
    expect(v('  '), 'This field is required');
    expect(v('a'), isNull);
    expect(AppValidators.required(fieldName: 'Email')(''), 'Email is required');
    expect(AppValidators.required(message: 'X')(''), 'X');
  });

  test('requiredValue and mustBeTrue', () {
    expect(AppValidators.requiredValue<int>()(null), isNotNull);
    expect(AppValidators.requiredValue<int>()(0), isNull);
    expect(AppValidators.mustBeTrue()(false), AppValidationMessages.mustAccept);
    expect(AppValidators.mustBeTrue()(null), isNotNull);
    expect(AppValidators.mustBeTrue()(true), isNull);
  });

  test('email', () {
    final v = AppValidators.email();
    expect(v('a@b.co'), isNull);
    expect(v('first.last+tag@sub.example.org'), isNull);
    expect(v(''), isNull, reason: 'empty is allowed; combine with required');
    expect(v('nope'), AppValidationMessages.email);
    expect(v('a@b'), isNotNull);
    expect(v('a b@c.com'), isNotNull);
  });

  test('min / max length', () {
    expect(AppValidators.minLength(3)('ab'), 'Must be at least 3 characters');
    expect(AppValidators.minLength(3)('abc'), isNull);
    expect(AppValidators.minLength(3)(''), isNull);
    expect(AppValidators.maxLength(3)('abcd'), 'Must be at most 3 characters');
    expect(AppValidators.maxLength(3)('abc'), isNull);
  });

  test('pattern, numeric, phone', () {
    final p = AppValidators.pattern(RegExp(r'^\d{3}$'), message: 'Bad');
    expect(p('123'), isNull);
    expect(p('12a'), 'Bad');
    expect(AppValidators.pattern(RegExp('x'))('y'), 'Invalid format');

    final n = AppValidators.numeric();
    expect(n('42'), isNull);
    expect(n('-3.5'), isNull);
    expect(n('4x'), AppValidationMessages.numeric);

    final ph = AppValidators.phone();
    expect(ph('+91 98765 43210'), isNull);
    expect(ph('(555) 123-4567'), isNull);
    expect(ph('123'), AppValidationMessages.phone);
    expect(ph('abcdefghij'), isNotNull);
  });

  test('match', () {
    var other = 'secret';
    final v = AppValidators.match(() => other);
    expect(v('secret'), isNull);
    expect(v('other'), 'Values do not match');
    other = 'other';
    expect(v('other'), isNull);
  });

  test('compose returns first error and skips nulls', () {
    final v = AppValidators.compose<String>([
      AppValidators.required(),
      null,
      AppValidators.email(),
    ]);
    expect(v(''), 'This field is required');
    expect(v('bad'), AppValidationMessages.email);
    expect(v('a@b.co'), isNull);
  });

  test('messages can be overridden centrally', () {
    AppValidationMessages.email = 'Correo inválido';
    AppValidationMessages.required = (f) => 'Obligatorio';
    expect(AppValidators.email()('x'), 'Correo inválido');
    expect(AppValidators.required()(''), 'Obligatorio');
    AppValidationMessages.reset();
    expect(AppValidators.email()('x'), 'Enter a valid email address');
  });

  test('estimatePasswordStrength', () {
    expect(estimatePasswordStrength(''), PasswordStrength.empty);
    expect(estimatePasswordStrength('abc'), PasswordStrength.weak);
    expect(estimatePasswordStrength('abcdefgH1'), PasswordStrength.medium);
    expect(
      estimatePasswordStrength('Abcdefgh123!xyz'),
      PasswordStrength.strong,
    );
  });

  test('validators are FormFieldValidators', () {
    final FormFieldValidator<String> v = AppValidators.required();
    expect(v, isNotNull);
  });
}
