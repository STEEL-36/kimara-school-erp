import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:test/test.dart';

/// Runs in CI when MySQL service is available (`CI_MYSQL=true`).
void main() {
  final runMysql = Platform.environment['CI_MYSQL'] == 'true';

  test('MySQL connection, migrations (055), fiscal period lock & statements roundtrip', () async {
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
    final ping = await conn.execute('SELECT 1 AS ok');
    expect(ping.rows.first.assoc()['ok'], '1');

    // Verify 055 schema tables exist and fiscal period locking roundtrips in MySQL.
    final complete = EnterpriseCompleteService(db: db);
    await complete.closeFiscalPeriod(
      'sch-mysql-ci',
      'ci-chief',
      periodKey: '2026-01',
      startDate: '2026-01-01',
      endDate: '2026-01-31',
      notes: 'CI verify',
    );
    await expectLater(
      () => complete.assertDateInOpenPeriod('sch-mysql-ci', '2026-01-15'),
      throwsStateError,
    );
    await complete.reopenFiscalPeriod('sch-mysql-ci', 'ci-chief', periodKey: '2026-01');
    await complete.assertDateInOpenPeriod('sch-mysql-ci', '2026-01-15');

    final statements = await complete.computeFinancialStatements('sch-mysql-ci');
    expect(statements['cashFlowStatement'], isA<Map<String, dynamic>>());
  }, skip: runMysql ? false : 'Set CI_MYSQL=true with a running MySQL instance');
}
