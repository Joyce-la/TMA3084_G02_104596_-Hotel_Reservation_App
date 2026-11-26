import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  // 1. Name validation: 4 tests
  group('validateName', () {
    test('rejects null', () {
      expect(
        validateName(null),
        'Please enter your name',
      );
    });

    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects a name with fewer than 3 characters', () {
      expect(
        validateName('Al'),
        'Name must have at least 3 characters',
      );
    });

    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  // 2. Email validation: 3 tests
  group('validateEmail', () {
    test('rejects an empty email', () {
      expect(
        validateEmail(''),
        'Please enter your email',
      );
    });

    test('rejects an invalid email', () {
      expect(
        validateEmail('ali@'),
        'Enter a valid email address',
      );
    });

    test('accepts a valid email', () {
      expect(validateEmail('ali@mail.com'), isNull);
    });
  });

  // 3. Phone validation: 4 tests
  group('validatePhone', () {
    test('rejects null', () {
      expect(
        validatePhone(null),
        'Please enter your phone number',
      );
    });

    test('rejects an empty phone number', () {
      expect(
        validatePhone(''),
        'Please enter your phone number',
      );
    });

    test('rejects a phone number with invalid length', () {
      expect(
        validatePhone('123456789'),
        'Use 10 or 11 digits, numbers only',
      );

      expect(
        validatePhone('123456789012'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('accepts 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  // 4. Check-in validation: 2 tests
  group('validateCheckIn', () {
    test('rejects a missing check-in date', () {
      expect(
        validateCheckIn(null),
        'Choose a check-in date',
      );
    });

    test('accepts a selected check-in date', () {
      expect(
        validateCheckIn(DateTime(2026, 11, 30)),
        isNull,
      );
    });
  });

  // 5. Agreement validation: 2 tests
  group('validateAgreement', () {
    test('rejects an unaccepted policy', () {
      expect(
        validateAgreement(false),
        'Please accept the hotel policy',
      );
    });

    test('accepts an accepted policy', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
