import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';

/// Tracks and applies versioned SQL migrations from `sql/migrations/*.sql` on startup.
class SqlMigrationRunner {
  SqlMigrationRunner(this._db, {String? migrationsDir})
      : _migrationsDir = migrationsDir ?? _defaultMigrationsDir();

  final MysqlDatabase _db;
  final String _migrationsDir;

  static String _defaultMigrationsDir() {
    final direct = Directory('sql${Platform.pathSeparator}migrations');
    if (direct.existsSync()) return direct.path;
    return 'school_erp_server${Platform.pathSeparator}sql${Platform.pathSeparator}migrations';
  }

  Future<List<String>> runPending() async {
    final dir = Directory(_migrationsDir);
    if (!dir.existsSync()) return const [];

    await _db.execute('''
      CREATE TABLE IF NOT EXISTS schema_migrations (
        filename VARCHAR(255) PRIMARY KEY,
        checksum VARCHAR(64) NOT NULL,
        applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    final appliedRows = await _db.execute('SELECT filename FROM schema_migrations');
    final applied = appliedRows.rows
        .map((r) => r.assoc()['filename'] ?? '')
        .where((f) => f.isNotEmpty)
        .toSet();

    final files = dir
        .listSync(followLinks: false)
        .whereType<File>()
        .where((f) => f.path.toLowerCase().endsWith('.sql'))
        .toList()
      ..sort((a, b) => _baseName(a.path).compareTo(_baseName(b.path)));

    final newlyApplied = <String>[];
    for (final file in files) {
      final name = _baseName(file.path);
      if (applied.contains(name)) continue;

      final sql = await file.readAsString();
      final checksum = sha256.convert(utf8.encode(sql)).toString();
      for (final rawStmt in splitSqlStatements(sql)) {
        final stmt = normalizeMysql8Ddl(rawStmt);
        try {
          await _db.execute(stmt);
        } catch (e) {
          if (!_isIdempotentDdlError(e)) rethrow;
        }
      }
      await _db.execute(
        '''
        INSERT INTO schema_migrations (filename, checksum, applied_at)
        VALUES (:filename, :checksum, NOW())
        ON DUPLICATE KEY UPDATE checksum = VALUES(checksum)
        ''',
        {'filename': name, 'checksum': checksum},
      );
      newlyApplied.add(name);
    }
    return newlyApplied;
  }

  /// Splits SQL script into top-level statements while respecting quotes and `--` comments.
  static List<String> splitSqlStatements(String sql) {
    final statements = <String>[];
    final buf = StringBuffer();
    var inSingle = false;
    var inDouble = false;
    var inLineComment = false;
    var inBlockComment = false;

    for (var i = 0; i < sql.length; i++) {
      final ch = sql[i];
      final next = i + 1 < sql.length ? sql[i + 1] : '';

      if (inLineComment) {
        if (ch == '\n') inLineComment = false;
        continue;
      }
      if (inBlockComment) {
        if (ch == '*' && next == '/') {
          inBlockComment = false;
          i++;
        }
        continue;
      }
      if (!inSingle && !inDouble) {
        if (ch == '-' && next == '-') {
          inLineComment = true;
          i++;
          continue;
        }
        if (ch == '/' && next == '*') {
          inBlockComment = true;
          i++;
          continue;
        }
      }
      if (ch == "'" && !inDouble) {
        final escaped = i > 0 && sql[i - 1] == r'\';
        if (!escaped) inSingle = !inSingle;
      } else if (ch == '"' && !inSingle) {
        final escaped = i > 0 && sql[i - 1] == r'\';
        if (!escaped) inDouble = !inDouble;
      }

      if (ch == ';' && !inSingle && !inDouble) {
        final trimmed = buf.toString().trim();
        if (trimmed.isNotEmpty) statements.add(trimmed);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    final tail = buf.toString().trim();
    if (tail.isNotEmpty) statements.add(tail);
    return statements;
  }

  /// Rewrites MariaDB-only `IF NOT EXISTS` clauses in `ADD INDEX` / `ADD COLUMN` / `CREATE INDEX`
  /// so statements run cleanly on MySQL 8.x alongside idempotent error handling.
  static String normalizeMysql8Ddl(String sql) {
    return sql
        .replaceAllMapped(
          RegExp(r'\b(ADD\s+(?:UNIQUE\s+)?(?:INDEX|KEY)|ADD\s+COLUMN|CREATE\s+(?:UNIQUE\s+)?INDEX)\s+IF\s+NOT\s+EXISTS\b', caseSensitive: false),
          (m) => m.group(1)!,
        );
  }

  static bool _isIdempotentDdlError(Object error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('duplicate column') ||
        msg.contains('duplicate key') ||
        msg.contains('already exists') ||
        msg.contains('duplicate entry');
  }

  static String _baseName(String path) => path.split(Platform.pathSeparator).last;
}
