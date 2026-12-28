// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';

/// Audits MySQL schema indexes and flags missing school_id on tenant tables.
Future<void> main(List<String> args) async {
  final env = DotEnv(includePlatformEnvironment: true)..load();
  final db = MysqlDatabase.shared(env);
  final conn = await db.connection();

  final tables = await conn.execute('SHOW TABLES');
  final tableNames = tables.rows.map((r) => r.values.first.toString()).toList();

  final missingIndexes = <Map<String, String>>[];
  final tenantTables = ['students', 'audit_events', 'erp_catalog_records', 'workflow_states'];
  final missingSchoolId = <String>[];

  for (final table in tableNames) {
    final indexes = await conn.execute('SHOW INDEX FROM `$table`');
    final indexNames = indexes.rows.map((r) => r.assoc()['Key_name']?.toString() ?? '').toSet();
    if (!indexNames.any((n) => n != 'PRIMARY')) {
      missingIndexes.add({'table': table, 'issue': 'only PRIMARY index'});
    }
    if (tenantTables.contains(table)) {
      final cols = await conn.execute('SHOW COLUMNS FROM `$table`');
      final colNames = cols.rows.map((r) => r.assoc()['Field']?.toString() ?? '').toSet();
      if (!colNames.contains('school_id')) {
        missingSchoolId.add(table);
      }
    }
  }

  dynamic slow;
  try {
    slow = await conn.execute('''
      SELECT DIGEST_TEXT, COUNT_STAR, AVG_TIMER_WAIT
      FROM performance_schema.events_statements_summary_by_digest
      ORDER BY AVG_TIMER_WAIT DESC
      LIMIT 5
    ''');
  } catch (_) {
    slow = null;
  }

  final report = {
    'tables': tableNames.length,
    'missingIndexes': missingIndexes,
    'missingSchoolIdColumn': missingSchoolId,
    'recommendations': [
      if (missingSchoolId.isNotEmpty) 'Add school_id + index on: ${missingSchoolId.join(', ')}',
      if (missingIndexes.isNotEmpty) 'Review tables with only PRIMARY key for query patterns',
      'Run EXPLAIN on student search and audit list queries before production cutover',
    ],
    'slowQueryDigestSample': slow?.rows.map((r) => r.assoc()).toList() ?? [],
    'timestamp': DateTime.now().toUtc().toIso8601String(),
  };

  print(jsonEncode(report));
}
