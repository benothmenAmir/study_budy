import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/auth/domain/validation/auth_validator.dart';

void main() {
  group('AuthValidator', () {
    group('validateName', () {
      test('accepts a name between 2 and 40 characters', () {
        expect(AuthValidator.validateName('Maya Lin'), isNull);
        expect(AuthValidator.validateName('  Ma  '), isNull);
      });

      test('rejects a name shorter than 2 characters', () {
        expect(AuthValidator.validateName(' M '), isNotNull);
      });

      test('rejects a name longer than 40 characters', () {
        expect(AuthValidator.validateName('a' * 41), isNotNull);
      });
    });

    group('validateEmail', () {
      test('accepts a well-formed email', () {
        expect(AuthValidator.validateEmail('maya.lin@university.edu'), isNull);
      });

      test('rejects a malformed email', () {
        expect(AuthValidator.validateEmail('maya.lin'), isNotNull);
        expect(AuthValidator.validateEmail('maya@'), isNotNull);
      });

      test('normalizes emails by trimming and lowercasing', () {
        expect(
          AuthValidator.normalizeEmail('  MAYA.LIN@University.EDU  '),
          'maya.lin@university.edu',
        );
      });
    });

    group('validatePassword', () {
      test('accepts a password of at least 8 characters', () {
        expect(AuthValidator.validatePassword('12345678'), isNull);
      });

      test('rejects a password shorter than 8 characters', () {
        expect(AuthValidator.validatePassword('1234567'), isNotNull);
      });
    });

    group('validateConfirmPassword', () {
      test('accepts a matching confirmation', () {
        expect(
          AuthValidator.validateConfirmPassword(
            'studybuddy2026',
            'studybuddy2026',
          ),
          isNull,
        );
      });

      test('rejects a mismatched confirmation', () {
        expect(
          AuthValidator.validateConfirmPassword('studybuddy2026', 'otherpass1'),
          isNotNull,
        );
      });
    });

    group('validateNotEmpty', () {
      test('rejects a blank required field', () {
        expect(AuthValidator.validateNotEmpty('   ', 'password'), isNotNull);
      });
    });
  });
}
