import 'package:school_erp_server/src/database/mysql_database.dart';

class LoginAttemptStatus {
  const LoginAttemptStatus({
    required this.failureCount,
    required this.isLocked,
    required this.retryAfterSeconds,
  });

  final int failureCount;
  final bool isLocked;
  final int retryAfterSeconds;
}

abstract class LoginAttemptRepository {
  Future<LoginAttemptStatus> status(String key);
  Future<LoginAttemptStatus> registerFailure(String key);
  Future<void> clear(String key);
}

class InMemoryLoginAttemptRepository implements LoginAttemptRepository {
  static const _threshold = 5;
  static const _window = Duration(minutes: 15);
  static const _lockDuration = Duration(minutes: 15);
  final Map<String, _InMemoryEntry> _entries = {};

  @override
  Future<void> clear(String key) async {
    _entries.remove(key);
  }

  @override
  Future<LoginAttemptStatus> registerFailure(String key) async {
    final now = DateTime.now();
    final entry = _entries.putIfAbsent(key, () => _InMemoryEntry(<DateTime>[]));
    entry.failures.removeWhere((t) => now.difference(t) > _window);
    entry.failures.add(now);
    if (entry.failures.length >= _threshold) {
      entry.lockUntil = now.add(_lockDuration);
    }
    return _statusForEntry(entry, now);
  }

  @override
  Future<LoginAttemptStatus> status(String key) async {
    final now = DateTime.now();
    final entry = _entries[key];
    if (entry == null) {
      return const LoginAttemptStatus(failureCount: 0, isLocked: false, retryAfterSeconds: 0);
    }
    entry.failures.removeWhere((t) => now.difference(t) > _window);
    return _statusForEntry(entry, now);
  }

  LoginAttemptStatus _statusForEntry(_InMemoryEntry entry, DateTime now) {
    final lockUntil = entry.lockUntil;
    final locked = lockUntil != null && lockUntil.isAfter(now);
    final retry = locked ? lockUntil.difference(now).inSeconds : 0;
    return LoginAttemptStatus(
      failureCount: entry.failures.length,
      isLocked: locked,
      retryAfterSeconds: retry,
    );
  }
}

class _InMemoryEntry {
  _InMemoryEntry(this.failures);
  final List<DateTime> failures;
  DateTime? lockUntil;
}

class MysqlLoginAttemptRepository implements LoginAttemptRepository {
  MysqlLoginAttemptRepository(this._db);
  final MysqlDatabase _db;
  static const _threshold = 5;
  static const _windowMinutes = 15;
  static const _lockMinutes = 15;

  @override
  Future<void> clear(String key) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM login_attempts WHERE lock_key = :k', {'k': key});
  }

  @override
  Future<LoginAttemptStatus> registerFailure(String key) async {
    final conn = await _db.connection();
    final current = await _fetch(key);
    final now = DateTime.now();
    int failures = 1;
    DateTime? first = now;
    DateTime? lockUntil;

    if (current != null) {
      final firstFailure = current['firstFailureAt'] as DateTime?;
      final currentFailures = current['failureCount'] as int? ?? 0;
      final sameWindow = firstFailure != null && now.difference(firstFailure).inMinutes < _windowMinutes;
      if (sameWindow) {
        failures = currentFailures + 1;
        first = firstFailure;
      }
    }
    if (failures >= _threshold) {
      lockUntil = now.add(const Duration(minutes: _lockMinutes));
    }
    await conn.execute(
      '''
      INSERT INTO login_attempts (lock_key, failure_count, first_failure_at, last_failure_at, lock_until, updated_at)
      VALUES (:k, :f, :firstAt, NOW(), :lockUntil, NOW())
      ON DUPLICATE KEY UPDATE
        failure_count = VALUES(failure_count),
        first_failure_at = VALUES(first_failure_at),
        last_failure_at = VALUES(last_failure_at),
        lock_until = VALUES(lock_until),
        updated_at = NOW()
      ''',
      {
        'k': key,
        'f': failures,
        'firstAt': _fmt(first),
        'lockUntil': _fmt(lockUntil),
      },
    );
    return status(key);
  }

  @override
  Future<LoginAttemptStatus> status(String key) async {
    final row = await _fetch(key);
    if (row == null) {
      return const LoginAttemptStatus(failureCount: 0, isLocked: false, retryAfterSeconds: 0);
    }
    final now = DateTime.now();
    final lockUntil = row['lockUntil'] as DateTime?;
    final firstFailure = row['firstFailureAt'] as DateTime?;
    final failures = row['failureCount'] as int? ?? 0;
    if (firstFailure != null && now.difference(firstFailure).inMinutes >= _windowMinutes) {
      await clear(key);
      return const LoginAttemptStatus(failureCount: 0, isLocked: false, retryAfterSeconds: 0);
    }
    final locked = lockUntil != null && lockUntil.isAfter(now);
    return LoginAttemptStatus(
      failureCount: failures,
      isLocked: locked,
      retryAfterSeconds: locked ? lockUntil.difference(now).inSeconds : 0,
    );
  }

  Future<Map<String, Object?>?> _fetch(String key) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT failure_count, first_failure_at, lock_until
      FROM login_attempts
      WHERE lock_key = :k
      LIMIT 1
      ''',
      {'k': key},
    );
    if (result.rows.isEmpty) return null;
    final a = result.rows.first.assoc();
    return {
      'failureCount': int.tryParse(a['failure_count'] ?? '0') ?? 0,
      'firstFailureAt': _parse(a['first_failure_at']),
      'lockUntil': _parse(a['lock_until']),
    };
  }

  DateTime? _parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }

  String? _fmt(DateTime? dateTime) {
    if (dateTime == null) return null;
    return dateTime.toIso8601String().substring(0, 19).replaceFirst('T', ' ');
  }
}
