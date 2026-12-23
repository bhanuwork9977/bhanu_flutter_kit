import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppValidators', () {
    test('required validates empty and non-empty values', () {
      expect(AppValidators.required(null), isNotNull);
      expect(AppValidators.required('   '), isNotNull);
      expect(AppValidators.required('hello'), isNull);
    });

    test('email validates email addresses', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('', isRequired: false), isNull);
      expect(AppValidators.email('invalid-email'), isNotNull);
      expect(AppValidators.email('bhanu@example.com'), isNull);
    });

    test('phone validates digit count with optional formatting chars', () {
      expect(AppValidators.phone('12345'), isNotNull);
      expect(AppValidators.phone('98765 43210'), isNull);
      expect(AppValidators.phone('98765-43210'), isNull);
      expect(AppValidators.phone('9876543210'), isNull);
    });

    test('password validates strength rules', () {
      expect(AppValidators.password('short'), isNotNull);
      expect(AppValidators.password('lowercase1'), isNotNull);
      expect(AppValidators.password('UPPERCASE1'), isNotNull);
      expect(AppValidators.password('NoDigitsHere'), isNotNull);
      expect(AppValidators.password('ValidPass1'), isNull);
      expect(
        AppValidators.password('ValidPass1', requireSpecialChar: true),
        isNotNull,
      );
      expect(
        AppValidators.password('ValidPass1!', requireSpecialChar: true),
        isNull,
      );
    });

    test('url validates http and https URLs', () {
      expect(AppValidators.url('not-a-url'), isNotNull);
      expect(AppValidators.url('ftp://example.com'), isNotNull);
      expect(AppValidators.url('https://example.com'), isNull);
      expect(AppValidators.url('http://sub.example.com/path'), isNull);
    });

    test('combine runs validators sequentially', () {
      final validator = AppValidators.combine([
        AppValidators.required,
        AppValidators.minLength(4),
      ]);

      expect(validator(''), equals('This field is required.'));
      expect(validator('ab'), equals('Must be at least 4 characters.'));
      expect(validator('abcd'), isNull);
    });
  });
}
