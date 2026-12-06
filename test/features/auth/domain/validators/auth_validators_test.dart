import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('normalizeEmail trims spaces and converts to lowercase', () {
      expect(
        AuthValidators.normalizeEmail('  Student@Uni.EDU  '),
        'student@uni.edu',
      );
    });

    group('validateDisplayName', () {
      test('returns error when empty or shorter than 2 chars', () {
        expect(AuthValidators.validateDisplayName(null), isNotNull);
        expect(AuthValidators.validateDisplayName(' '), isNotNull);
        expect(AuthValidators.validateDisplayName('A '), isNotNull);
      });

      test('returns error when trimmed length exceeds 40', () {
        expect(AuthValidators.validateDisplayName('a' * 41), isNotNull);
      });

      test('returns null for valid name between 2 and 40 chars', () {
        expect(AuthValidators.validateDisplayName('  Amira  '), isNull);
        expect(AuthValidators.validateDisplayName('a' * 40), isNull);
      });
    });

    group('validateEmail', () {
      test('returns error for empty or malformed email', () {
        expect(AuthValidators.validateEmail(null), isNotNull);
        expect(AuthValidators.validateEmail(''), isNotNull);
        expect(AuthValidators.validateEmail('not-an-email'), isNotNull);
        expect(AuthValidators.validateEmail('user@domain'), isNotNull);
      });

      test('returns null for valid email even with surrounding whitespace', () {
        expect(AuthValidators.validateEmail('  jalel@study.edu  '), isNull);
      });
    });

    group('validatePassword', () {
      test('returns error when empty or shorter than 8 characters', () {
        expect(AuthValidators.validatePassword(null), isNotNull);
        expect(AuthValidators.validatePassword(''), isNotNull);
        expect(AuthValidators.validatePassword('1234567'), isNotNull);
      });

      test('returns null when at least 8 characters', () {
        expect(AuthValidators.validatePassword('12345678'), isNull);
      });
    });

    group('validateLoginPassword', () {
      test('returns error when empty or null', () {
        expect(AuthValidators.validateLoginPassword(null), isNotNull);
        expect(AuthValidators.validateLoginPassword(''), isNotNull);
      });

      test('returns null when non-empty', () {
        expect(AuthValidators.validateLoginPassword('secret'), isNull);
      });
    });

    group('validateConfirmPassword', () {
      test('returns error when empty or passwords do not match', () {
        expect(
          AuthValidators.validateConfirmPassword('', 'password1'),
          isNotNull,
        );
        expect(
          AuthValidators.validateConfirmPassword('password2', 'password1'),
          isNotNull,
        );
      });

      test('returns null when passwords match', () {
        expect(
          AuthValidators.validateConfirmPassword('password1', 'password1'),
          isNull,
        );
      });
    });
  });
}
