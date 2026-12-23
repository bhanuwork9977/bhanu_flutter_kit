import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StringExtensions', () {
    test('capitalize and titleCase format text correctly', () {
      expect('bhanu'.capitalize, equals('Bhanu'));
      expect('hello world flutter'.titleCase, equals('Hello World Flutter'));
    });

    test('initials extracts uppercase initials', () {
      expect('Bhanu Singh'.initials(), equals('BS'));
      expect('Polystox'.initials(), equals('P'));
      expect('   '.initials(), equals(''));
    });

    test('truncate shortens long strings with suffix', () {
      expect('Hello Flutter World'.truncate(10), equals('Hello F...'));
      expect('Short'.truncate(10), equals('Short'));
    });

    test('nullable string helpers work properly', () {
      String? nullStr;
      expect(nullStr.isNullOrBlank, isTrue);
      expect('   '.isNullOrBlank, isTrue);
      expect('ok'.isNotNullOrBlank, isTrue);
      expect(nullStr.orDefault('Fallback'), equals('Fallback'));
    });
  });

  group('AppHelpers', () {
    test('formatDate formats date using pattern', () {
      final date = DateTime(2026, 12, 23);
      expect(AppHelpers.formatDate(date), equals('23 Dec 2026'));
    });

    test('timeAgo returns human-readable relative durations', () {
      final now = DateTime(2026, 12, 23, 12, 0);
      expect(
        AppHelpers.timeAgo(now.subtract(const Duration(seconds: 20)), now: now),
        equals('Just now'),
      );
      expect(
        AppHelpers.timeAgo(now.subtract(const Duration(minutes: 5)), now: now),
        equals('5m ago'),
      );
      expect(
        AppHelpers.timeAgo(now.subtract(const Duration(hours: 3)), now: now),
        equals('3h ago'),
      );
      expect(
        AppHelpers.timeAgo(now.subtract(const Duration(days: 2)), now: now),
        equals('2d ago'),
      );
    });

    test('formatCurrency and formatCompact format numbers', () {
      expect(AppHelpers.formatCurrency(125000), contains('1,25,000'));
      expect(AppHelpers.formatCompact(1200), equals('1.2K'));
    });
  });

  group('Debouncer and Throttler', () {
    test('Debouncer executes only the latest action after delay', () async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 50));
      var count = 0;

      debouncer.run(() => count += 1);
      debouncer.run(() => count += 10);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(count, equals(10));
      debouncer.dispose();
    });

    test('Throttler ignores rapid repeated calls', () async {
      final throttler = Throttler(interval: const Duration(milliseconds: 100));
      var count = 0;

      throttler.run(() => count++);
      throttler.run(() => count++);
      expect(count, equals(1));

      await Future<void>.delayed(const Duration(milliseconds: 130));
      throttler.run(() => count++);
      expect(count, equals(2));
      throttler.dispose();
    });
  });
}
