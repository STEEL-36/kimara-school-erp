import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/mysql_catalog_repository.dart';

/// MySQL [CatalogStore] routing operational modules to dedicated indexed domain tables.
class DomainRelationalCatalogStore implements CatalogStore {
  DomainRelationalCatalogStore(this._db) : _fallback = MysqlCatalogRepository(_db);

  final MysqlDatabase _db;
  final MysqlCatalogRepository _fallback;
  int _seq = 0;

  static String tableForResource(String resource) {
    if (resource == 'vehicles' ||
        resource == 'routes' ||
        resource == 'vehicle-maintenance' ||
        resource == 'fuel-records' ||
        resource == 'student-transport' ||
        resource.startsWith('transport-') ||
        resource.startsWith('driver-')) {
      return 'transport_records';
    }
    if (resource.startsWith('kitchen-')) return 'kitchen_records';
    if (resource == 'medical-records' ||
        resource == 'clinic-visits' ||
        resource.startsWith('health-')) {
      return 'health_records';
    }
    if (resource.startsWith('discipline-')) return 'discipline_records';
    if (resource == 'gate-passes' ||
        resource == 'visitors' ||
        resource.startsWith('security-')) {
      return 'security_records';
    }
    if (resource.startsWith('guardian-')) return 'boarding_guardian_records';
    if (resource.startsWith('secretary-')) return 'secretary_records';
    if (resource.startsWith('print-')) return 'printing_records';
    if (resource.startsWith('headmaster-') || resource.startsWith('director-')) {
      return 'executive_records';
    }
    return 'erp_catalog_records';
  }

  static ({String? subjectId, String? status, String? recordDate}) extractIndexedColumns(
    Map<String, dynamic> fields,
  ) {
    final subjectId = _firstNonEmpty(fields, const [
      'studentId',
      'vehicleId',
      'driverId',
      'employeeId',
      'staffId',
      'userId',
      'hostelId',
      'schoolId',
    ]);
    final status = _firstNonEmpty(fields, const ['status', 'state', 'severity', 'level']);
    final rawDate = _firstNonEmpty(fields, const [
      'date',
      'visitDate',
      'recordedAt',
      'createdAt',
      'issuedAt',
      'dueDate',
      'scheduledAt',
    ]);
    final recordDate = rawDate != null && rawDate.length > 32 ? rawDate.substring(0, 32) : rawDate;
    return (subjectId: subjectId, status: status, recordDate: recordDate);
  }

  static String? _firstNonEmpty(Map<String, dynamic> fields, List<String> keys) {
    for (final k in keys) {
      final v = fields[k]?.toString().trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return null;
  }

  @override
  Future<List<ErpRecord>> list(String resource) async {
    final table = tableForResource(resource);
    if (table == 'erp_catalog_records') return _fallback.list(resource);
    final conn = await _db.connection();
    final res = await conn.execute(
      'SELECT id, data_json FROM $table WHERE resource_type = :resource ORDER BY created_at ASC',
      {'resource': resource},
    );
    return res.rows.map(_rowToRecord).toList();
  }

  @override
  Future<List<ErpRecord>> listForSchool(String resource, String schoolId) async {
    final table = tableForResource(resource);
    if (table == 'erp_catalog_records') return _fallback.listForSchool(resource, schoolId);
    final conn = await _db.connection();
    final res = await conn.execute(
      '''
      SELECT id, data_json FROM $table
      WHERE resource_type = :resource AND (school_id = :schoolId OR school_id IS NULL OR school_id = '')
      ORDER BY created_at ASC
      ''',
      {'resource': resource, 'schoolId': schoolId},
    );
    return res.rows.map(_rowToRecord).toList();
  }

  @override
  Future<ErpRecord> create(String resource, Map<String, dynamic> fields) async {
    final table = tableForResource(resource);
    if (table == 'erp_catalog_records') return _fallback.create(resource, fields);
    final id = fields['id']?.toString().trim().isNotEmpty == true
        ? fields['id'].toString().trim()
        : '$resource-${DateTime.now().microsecondsSinceEpoch}-${++_seq}';
    final schoolId = '${fields['schoolId'] ?? fields['school_id'] ?? 'sch-1'}';
    final payload = Map<String, dynamic>.from(fields)..putIfAbsent('schoolId', () => schoolId);
    final idx = extractIndexedColumns(payload);
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO $table (id, school_id, resource_type, subject_id, status, record_date, data_json, created_at, updated_at)
      VALUES (:id, :schoolId, :resource, :subjectId, :status, :recordDate, :data, NOW(), NOW())
      ON DUPLICATE KEY UPDATE
        school_id = VALUES(school_id),
        subject_id = VALUES(subject_id),
        status = VALUES(status),
        record_date = VALUES(record_date),
        data_json = VALUES(data_json),
        updated_at = NOW()
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'resource': resource,
        'subjectId': idx.subjectId,
        'status': idx.status,
        'recordDate': idx.recordDate,
        'data': jsonEncode(payload),
      },
    );
    return ErpRecord(id: id, fields: payload);
  }

  @override
  Future<ErpRecord?> update(String resource, String id, Map<String, dynamic> fields) async {
    final table = tableForResource(resource);
    if (table == 'erp_catalog_records') return _fallback.update(resource, id, fields);
    final existing = await _find(table, resource, id);
    if (existing == null) return null;
    final merged = Map<String, dynamic>.from(existing.fields)..addAll(fields);
    final schoolId = '${merged['schoolId'] ?? merged['school_id'] ?? 'sch-1'}';
    final idx = extractIndexedColumns(merged);
    final conn = await _db.connection();
    await conn.execute(
      '''
      UPDATE $table
      SET school_id = :schoolId, subject_id = :subjectId, status = :status, record_date = :recordDate,
          data_json = :data, updated_at = NOW()
      WHERE id = :id AND resource_type = :resource
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'resource': resource,
        'subjectId': idx.subjectId,
        'status': idx.status,
        'recordDate': idx.recordDate,
        'data': jsonEncode(merged),
      },
    );
    return ErpRecord(id: id, fields: merged);
  }

  @override
  Future<bool> delete(String resource, String id) async {
    final table = tableForResource(resource);
    if (table == 'erp_catalog_records') return _fallback.delete(resource, id);
    final conn = await _db.connection();
    final res = await conn.execute(
      'DELETE FROM $table WHERE id = :id AND resource_type = :resource',
      {'id': id, 'resource': resource},
    );
    return res.affectedRows.toInt() > 0;
  }

  @override
  Future<ErpRecord> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
  }) =>
      _fallback.markAttendance(className: className, date: date, present: present, absent: absent, late: late);

  @override
  Future<ModuleSummary> summary(String module) => _fallback.summary(module);

  Future<ErpRecord?> _find(String table, String resource, String id) async {
    final conn = await _db.connection();
    final res = await conn.execute(
      'SELECT id, data_json FROM $table WHERE id = :id AND resource_type = :resource LIMIT 1',
      {'id': id, 'resource': resource},
    );
    if (res.rows.isEmpty) return null;
    return _rowToRecord(res.rows.first);
  }

  ErpRecord _rowToRecord(dynamic row) {
    final assoc = row.assoc() as Map<String, dynamic>;
    final id = '${assoc['id'] ?? ''}';
    final raw = assoc['data_json'];
    final map = raw is String
        ? (jsonDecode(raw) as Map<String, dynamic>)
        : Map<String, dynamic>.from(raw as Map);
    return ErpRecord(id: id, fields: map);
  }
}
