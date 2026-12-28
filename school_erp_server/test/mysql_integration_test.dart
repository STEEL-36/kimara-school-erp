import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:test/test.dart';

/// Runs in CI when MySQL service is available (`CI_MYSQL=true`).
void main() {
  final runMysql = Platform.environment['CI_MYSQL'] == 'true';

  test('MySQL connection and ping', () async {
    if (!runMysql) return;

    final env = DotEnv()
      ..addAll({
        'DB_HOST': Platform.environment['DB_HOST'] ?? '127.0.0.1',
        'DB_PORT': Platform.environment['DB_PORT'] ?? '3306',
        'DB_USER': Platform.environment['DB_USER'] ?? 'root',
        'DB_PASS': Platform.environment['DB_PASS'] ?? 'test',
        'DB_NAME': Platform.environment['DB_NAME'] ?? 'school_erp',
      });

    final db = MysqlDatabase(env);
    final conn = await db.connection();
    final result = await conn.execute('SELECT 1 AS ok');
    expect(result.rows.first.assoc()['ok'], '1');
  }, skip: runMysql ? false : 'Set CI_MYSQL=true with a running MySQL instance');
}
