import 'dart:async';

import 'package:dotenv/dotenv.dart';
import 'package:mysql_client/mysql_client.dart';

/// Shared MySQL access via a connection pool (required for concurrent API load).
class MysqlDatabase {
  MysqlDatabase(this._env);

  final DotEnv _env;
  MySQLConnectionPool? _pool;

  static final Map<String, MysqlDatabase> _shared = {};

  /// One pool entry per DB endpoint (avoids dozens of stale single connections).
  factory MysqlDatabase.shared(DotEnv env) {
    final key =
        '${env['DB_HOST'] ?? 'localhost'}:${env['DB_PORT'] ?? '3306'}:${env['DB_NAME'] ?? 'school_erp'}';
    return _shared.putIfAbsent(key, () => MysqlDatabase(env));
  }

  int get _maxConnections {
    final raw = _env['DB_POOL_SIZE']?.trim();
    final parsed = int.tryParse(raw ?? '');
    if (parsed != null && parsed > 0) return parsed.clamp(4, 500);
    return 100;
  }

  int get _connectTimeoutMs {
    final raw = _env['DB_CONNECT_TIMEOUT_MS']?.trim();
    final parsed = int.tryParse(raw ?? '');
    if (parsed != null && parsed >= 1000) return parsed.clamp(1000, 120000);
    return 30000;
  }

  bool get _useSsl => (_env['DB_SSL'] ?? 'true').trim().toLowerCase() != 'false';

  MySQLConnectionPool _ensurePool() {
    return _pool ??= MySQLConnectionPool(
      host: _env['DB_HOST'] ?? 'localhost',
      port: int.tryParse(_env['DB_PORT'] ?? '3306') ?? 3306,
      userName: _env['DB_USER'] ?? 'school_erp_user',
      password: _env['DB_PASS'] ?? 'school_erp_pass',
      databaseName: _env['DB_NAME'] ?? 'school_erp',
      maxConnections: _maxConnections,
      secure: _useSsl,
      timeoutMs: _connectTimeoutMs,
    );
  }

  /// Pre-warms pooled MySQL connections so initial concurrent API bursts do not contend on cold TLS handshakes.
  Future<void> warmUp([int count = 6]) async {
    final target = count.clamp(1, _maxConnections);
    await Future.wait(
      List.generate(
        target,
        (_) => execute('SELECT 1').then<void>((_) {}).catchError((_) {}),
      ),
    );
  }

  /// Returns the pooled executor (`.execute` / `.transactional` / `.withConnection`).
  /// Named [connection] for repository compatibility with the previous single-conn API.
  Future<MySQLConnectionPool> connection() async => _ensurePool();

  Future<IResultSet> execute(String query, [Map<String, dynamic>? params]) async {
    try {
      return await _ensurePool().execute(query, params);
    } on TimeoutException {
      return _ensurePool().execute(query, params);
    }
  }

  Future<void> close() async {
    final pool = _pool;
    _pool = null;
    if (pool != null) await pool.close();
  }
}
