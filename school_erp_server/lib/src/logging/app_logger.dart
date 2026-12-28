import 'dart:convert';
import 'dart:io';

enum LogLevel { debug, info, warn, error }

class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  static bool get enabled => Platform.environment['STRUCTURED_LOGS'] != 'false';

  void debug(String event, {Map<String, Object?> fields = const {}}) =>
      _log(LogLevel.debug, event, fields);

  void info(String event, {Map<String, Object?> fields = const {}}) =>
      _log(LogLevel.info, event, fields);

  void warn(String event, {Map<String, Object?> fields = const {}}) =>
      _log(LogLevel.warn, event, fields);

  void error(String event, {Map<String, Object?> fields = const {}, Object? err}) {
    final merged = Map<String, Object?>.from(fields);
    if (err != null) merged['error'] = err.toString();
    _log(LogLevel.error, event, merged);
  }

  void _log(LogLevel level, String event, Map<String, Object?> fields) {
    if (!enabled) return;
    final line = jsonEncode({
      'ts': DateTime.now().toUtc().toIso8601String(),
      'level': level.name,
      'event': event,
      ...fields,
    });
    stdout.writeln(line);
  }
}
