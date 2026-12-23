import 'package:logger/logger.dart';

/// Centralized logging utility for Bhanu Flutter Kit.
///
/// Provides formatted console logs with timestamps, log levels,
/// and dedicated helpers for API request/response debugging.
class AppLogger {
  AppLogger._();

  static bool _enabled = true;

  static Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 1,
      errorMethodCount: 5,
      lineLength: 90,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
  );

  /// Configure logger behavior globally.
  ///
  /// Set [enabled] to `false` in production builds to silence logs.
  static void configure({
    bool enabled = true,
    Level level = Level.debug,
    LogPrinter? printer,
    LogOutput? output,
  }) {
    _enabled = enabled;
    _logger = Logger(
      level: level,
      printer:
          printer ??
          PrettyPrinter(
            methodCount: 1,
            errorMethodCount: 5,
            lineLength: 90,
            colors: true,
            printEmojis: true,
            dateTimeFormat: DateTimeFormat.dateAndTime,
          ),
      output: output,
    );
  }

  /// Enable or disable all log outputs.
  static void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Log a debug message (useful during development).
  static void debug(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.d(message, time: time, error: error, stackTrace: stackTrace);
  }

  /// Log an informational message.
  static void info(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.i(message, time: time, error: error, stackTrace: stackTrace);
  }

  /// Log a warning message.
  static void warning(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.w(message, time: time, error: error, stackTrace: stackTrace);
  }

  /// Log an error message with optional exception and stack trace.
  static void error(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.e(message, time: time, error: error, stackTrace: stackTrace);
  }

  /// Log a fatal / critical failure.
  static void fatal(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_enabled) return;
    _logger.f(message, time: time, error: error, stackTrace: stackTrace);
  }

  /// Log an outgoing API request.
  static void apiRequest({
    required String method,
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    dynamic body,
  }) {
    if (!_enabled) return;

    final buffer = StringBuffer()
      ..writeln('API REQUEST')
      ..writeln('Method: ${method.toUpperCase()}')
      ..writeln('URL: $url');

    if (queryParameters != null && queryParameters.isNotEmpty) {
      buffer.writeln('Query: $queryParameters');
    }
    if (headers != null && headers.isNotEmpty) {
      buffer.writeln('Headers: $headers');
    }
    if (body != null) {
      buffer.writeln('Body: $body');
    }

    _logger.i(buffer.toString().trim());
  }

  /// Log an incoming API response.
  static void apiResponse({
    required String method,
    required String url,
    int? statusCode,
    dynamic data,
    int? durationMs,
  }) {
    if (!_enabled) return;

    final buffer = StringBuffer()
      ..writeln('API RESPONSE')
      ..writeln('Method: ${method.toUpperCase()}')
      ..writeln('URL: $url');

    if (statusCode != null) {
      buffer.writeln('Status: $statusCode');
    }
    if (durationMs != null) {
      buffer.writeln('Duration: ${durationMs}ms');
    }
    if (data != null) {
      buffer.writeln('Data: $data');
    }

    final isErrorStatus = statusCode != null && statusCode >= 400;
    if (isErrorStatus) {
      _logger.w(buffer.toString().trim());
    } else {
      _logger.i(buffer.toString().trim());
    }
  }
}
