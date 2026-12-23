import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

class _MemoryLogOutput extends LogOutput {
  final List<String> lines = [];

  @override
  void output(OutputEvent event) {
    lines.addAll(event.lines);
  }

  void clear() => lines.clear();
}

void main() {
  late _MemoryLogOutput memoryOutput;

  setUp(() {
    memoryOutput = _MemoryLogOutput();
    AppLogger.configure(
      enabled: true,
      level: Level.debug,
      printer: SimplePrinter(colors: false, printTime: false),
      output: memoryOutput,
    );
  });

  test('logs debug, info, warning, error, and fatal messages', () {
    AppLogger.debug('debug msg');
    AppLogger.info('info msg');
    AppLogger.warning('warning msg');
    AppLogger.error('error msg');
    AppLogger.fatal('fatal msg');

    final joined = memoryOutput.lines.join('\n');
    expect(joined, contains('debug msg'));
    expect(joined, contains('info msg'));
    expect(joined, contains('warning msg'));
    expect(joined, contains('error msg'));
    expect(joined, contains('fatal msg'));
  });

  test('does not log when disabled', () {
    AppLogger.setEnabled(false);
    AppLogger.info('should not appear');
    expect(memoryOutput.lines, isEmpty);
  });

  test('logs API request and response details', () {
    AppLogger.apiRequest(
      method: 'get',
      url: 'https://api.example.com/users',
      queryParameters: {'page': 1},
    );
    AppLogger.apiResponse(
      method: 'get',
      url: 'https://api.example.com/users',
      statusCode: 200,
      durationMs: 120,
      data: {'ok': true},
    );

    final joined = memoryOutput.lines.join('\n');
    expect(joined, contains('API REQUEST'));
    expect(joined, contains('Method: GET'));
    expect(joined, contains('https://api.example.com/users'));
    expect(joined, contains('API RESPONSE'));
    expect(joined, contains('Status: 200'));
    expect(joined, contains('Duration: 120ms'));
  });
}
