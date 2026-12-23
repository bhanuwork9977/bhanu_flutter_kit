import 'dart:async';

import 'package:intl/intl.dart';

/// Common formatting and utility helpers for Flutter applications.
class AppHelpers {
  AppHelpers._();

  /// Formats a [DateTime] with the given [pattern] (default: `dd MMM yyyy`).
  static String formatDate(
    DateTime date, {
    String pattern = 'dd MMM yyyy',
    String? locale,
  }) {
    return DateFormat(pattern, locale).format(date);
  }

  /// Formats a [DateTime] as a date + time string (default: `dd MMM yyyy, hh:mm a`).
  static String formatDateTime(
    DateTime date, {
    String pattern = 'dd MMM yyyy, hh:mm a',
    String? locale,
  }) {
    return DateFormat(pattern, locale).format(date);
  }

  /// Returns a human-readable relative time string (e.g. `5m ago`, `2d ago`).
  static String timeAgo(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  /// Formats a number as currency (defaults to Indian Rupee `en_IN`, `₹`).
  static String formatCurrency(
    num amount, {
    String symbol = '₹',
    String locale = 'en_IN',
    int decimalDigits = 0,
  }) {
    return NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    ).format(amount);
  }

  /// Formats a number with compact notation (e.g. `1200` -> `1.2K`).
  static String formatCompact(num value, {String locale = 'en_US'}) {
    return NumberFormat.compact(locale: locale).format(value);
  }

  /// Formats a number with grouping separators (e.g. `125000` -> `1,25,000`).
  static String formatNumber(num value, {String locale = 'en_IN'}) {
    return NumberFormat.decimalPattern(locale).format(value);
  }
}

/// Delays executing an action until [delay] has elapsed since the last call.
///
/// Ideal for search input fields and live filtering.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  Timer? _timer;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() => _timer?.cancel();

  void dispose() => _timer?.cancel();
}

/// Prevents an action from firing more than once within [interval].
///
/// Ideal for preventing accidental double-taps on submit buttons.
class Throttler {
  Throttler({this.interval = const Duration(milliseconds: 500)});

  final Duration interval;
  bool _isThrottled = false;
  Timer? _timer;

  void run(void Function() action) {
    if (_isThrottled) return;
    _isThrottled = true;
    action();
    _timer = Timer(interval, () {
      _isThrottled = false;
    });
  }

  void dispose() {
    _timer?.cancel();
    _isThrottled = false;
  }
}
