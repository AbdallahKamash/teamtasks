import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

void main() {
  group('ValidationService', () {
    test('email and http url validators handle valid and invalid inputs', () {
      expect(ValidationService.isValidEmail('user@example.com'), isTrue);
      expect(ValidationService.isValidEmail('  user@example.com '), isTrue);
      expect(ValidationService.isValidEmail('bad-email'), isFalse);

      expect(
        ValidationService.isValidHttpUrl('https://example.com/a.png'),
        isTrue,
      );
      expect(
        ValidationService.isValidHttpUrl('http://localhost:8080/a'),
        isTrue,
      );
      expect(ValidationService.isValidHttpUrl('ftp://example.com/a'), isFalse);
      expect(ValidationService.isValidHttpUrl('not a url'), isFalse);
      expect(ValidationService.validateOptionalHttpUrl(''), isNull);
      expect(ValidationService.validateOptionalHttpUrl('abc'), isNotNull);
    });

    test('validateLogin and validateSignUp flag expected AuthFields', () {
      final emptyLogin = ValidationService.validateLogin(
        email: '',
        password: '',
      );
      expect(emptyLogin?.fields, {AuthField.email, AuthField.password});

      final mismatch = ValidationService.validateSignUp(
        displayName: 'عبدالله',
        email: 'a@b.com',
        password: 'password1',
        confirmPassword: 'password2',
      );
      expect(mismatch?.fields, {AuthField.confirmPassword});

      final ok = ValidationService.validateSignUp(
        displayName: 'عبدالله',
        email: 'a@b.com',
        password: 'password1',
        confirmPassword: 'password1',
      );
      expect(ok, isNull);
    });

    test('a sign-up name has to fit what the rules accept', () {
      AuthFailure? signUp(int length) => ValidationService.validateSignUp(
        displayName: ' ${'a' * length} ',
        email: 'a@b.com',
        password: 'password1',
        confirmPassword: 'password1',
      );
      expect(signUp(80), isNull);
      expect(signUp(81)?.fields, {AuthField.name});
    });

    test('passwords are used exactly as typed (not trimmed)', () {
      // Spaces are part of the password: these do not match.
      final spaced = ValidationService.validateSignUp(
        displayName: 'Sam',
        email: 'a@b.com',
        password: ' secret1 ',
        confirmPassword: 'secret1',
      );
      expect(spaced?.fields, {AuthField.confirmPassword});

      // Surrounding spaces count toward the minimum length.
      final padded = ValidationService.validateSignUp(
        displayName: 'Sam',
        email: 'a@b.com',
        password: ' abcd ',
        confirmPassword: ' abcd ',
      );
      expect(padded, isNull);

      // A password of only spaces still counts as missing.
      final blank = ValidationService.validateLogin(
        email: 'a@b.com',
        password: '   ',
      );
      expect(blank?.fields, {AuthField.password});
    });
  });

  group('ColorUtils', () {
    test('parseHexColor handles valid, short, malformed, and null values', () {
      expect(ColorUtils.parseHexColor('#FF0000'), const Color(0xFFFF0000));
      expect(ColorUtils.parseHexColor('00FF00'), const Color(0xFF00FF00));
      expect(ColorUtils.parseHexColor('#800000FF'), const Color(0x800000FF));
      expect(
        ColorUtils.parseHexColor('not-hex', fallback: Colors.teal),
        Colors.teal,
      );
      expect(
        ColorUtils.parseHexColor(null, fallback: Colors.orange),
        Colors.orange,
      );
    });

    test('colorToHex formats RGB hex consistently', () {
      expect(ColorUtils.colorToHex(const Color(0xFF9C27B0)), '#9c27b0');
    });
  });
}
