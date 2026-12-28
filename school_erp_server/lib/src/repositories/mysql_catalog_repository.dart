import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/catalog_summary.dart';

/// MySQL-backed catalog — persists all module list/CRUD data in `erp_catalog_records`.
class MysqlCatalogRepository implements CatalogStore {
  MysqlCatalogRepository(this._db);
  final MysqlDatabase _db;
  int _seq = 0;

  @override
  Future<List<ErpRecord>> list(String resource) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, data_json
      FROM erp_catalog_records
      WHERE resource_type = :resource
      ORDER BY created_at ASC
      ''',
      {'resource': resource},
    );
    return result.rows.map(_rowToRecord).toList();
  }

  @override
  Future<List<ErpRecord>> listForSchool(String resource, String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, data_json
      FROM erp_catalog_records
      WHERE resource_type = :resource
        AND (school_id = :schoolId OR school_id IS NULL OR school_id = '')
      ORDER BY created_at ASC
      ''',
      {'resource': resource, 'schoolId': schoolId},
    );
    return result.rows.map(_rowToRecord).toList();
  }

  @override
  Future<ErpRecord> create(String resource, Map<String, dynamic> fields) async {
    final id = _newId(resource);
    final now = DateTime.now().toUtc();
    final schoolId = '${fields['schoolId'] ?? fields['school_id'] ?? 'sch-1'}';
    final payload = Map<String, dynamic>.from(fields)
      ..putIfAbsent('schoolId', () => schoolId);
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO erp_catalog_records (id, resource_type, school_id, data_json, created_at, updated_at)
      VALUES (:id, :resource, :schoolId, :data, :created, :updated)
      ''',
      {
        'id': id,
        'resource': resource,
        'schoolId': schoolId,
        'data': jsonEncode(payload),
        'created': _formatDateTime(now),
        'updated': _formatDateTime(now),
      },
    );
    return ErpRecord(id: id, fields: payload);
  }

  @override
  Future<ErpRecord?> update(String resource, String id, Map<String, dynamic> fields) async {
    final existing = await _find(resource, id);
    if (existing == null) return null;
    final merged = Map<String, dynamic>.from(existing.fields)..addAll(fields);
    final schoolId = '${merged['schoolId'] ?? merged['school_id'] ?? 'sch-1'}';
    final conn = await _db.connection();
    await conn.execute(
      '''
      UPDATE erp_catalog_records
      SET school_id = :schoolId, data_json = :data, updated_at = :updated
      WHERE id = :id AND resource_type = :resource
      ''',
      {
        'id': id,
        'resource': resource,
        'schoolId': schoolId,
        'data': jsonEncode(merged),
        'updated': _formatDateTime(DateTime.now().toUtc()),
      },
    );
    return ErpRecord(id: id, fields: merged);
  }

  @override
  Future<bool> delete(String resource, String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'DELETE FROM erp_catalog_records WHERE id = :id AND resource_type = :resource',
      {'id': id, 'resource': resource},
    );
    return result.affectedRows.toInt() > 0;
  }

  @override
  Future<ErpRecord> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
  }) async {
    final rows = await list('attendance');
    for (final row in rows) {
      if (row.fields['className'] == className && row.fields['date'] == date) {
        return (await update('attendance', row.id, {
              'className': className,
              'date': date,
              'present': present,
              'absent': absent,
              'late': late,
            }))!;
      }
    }
    return create('attendance', {
      'className': className,
      'date': date,
      'present': present,
      'absent': absent,
      'late': late,
    });
  }

  @override
  Future<ModuleSummary> summary(String module) => CatalogSummary.build(module, this);

  Future<ErpRecord?> _find(String resource, String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, data_json FROM erp_catalog_records
      WHERE resource_type = :resource AND id = :id
      LIMIT 1
      ''',
      {'resource': resource, 'id': id},
    );
    if (result.rows.isEmpty) return null;
    return _rowToRecord(result.rows.first);
  }

  ErpRecord _rowToRecord(dynamic row) {
    final data = row.assoc();
    final id = data['id'] ?? '';
    final jsonStr = data['data_json'] ?? '{}';
    final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
    return ErpRecord(id: id, fields: decoded);
  }

  String _newId(String prefix) {
    _seq++;
    return '$prefix-mysql-$_seq-${DateTime.now().millisecondsSinceEpoch}';
  }

  String _formatDateTime(DateTime dt) {
    return dt.toIso8601String().substring(0, 19).replaceFirst('T', ' ');
  }
}
