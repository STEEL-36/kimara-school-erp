import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:uuid/uuid.dart';

/// Persists daily attendance for analytics and parent portal.
abstract class AttendanceRecordsRepository {
  Future<void> upsertDailyRecords({
    required String className,
    required Map<String, String> marks,
    required String markedByUserId,
    String? date,
    String source = 'DAILY',
  });

  Future<double> attendancePercentForStudent(String studentId, {int lookbackDays = 90});

  Future<List<Map<String, dynamic>>> listForStudent(String studentId, {int limit = 90});

  Future<Map<String, String>> getMarksForClassDate({
    required String className,
    String? date,
  });

  Future<List<Map<String, dynamic>>> listClassHistory({
    required String className,
    String? studentId,
    int limit = 90,
  });

  Future<List<ErpRecord>> listDailyAggregates({int limit = 60});
}

class NoOpAttendanceRecordsRepository implements AttendanceRecordsRepository {
  @override
  Future<void> upsertDailyRecords({
    required String className,
    required Map<String, String> marks,
    required String markedByUserId,
    String? date,
    String source = 'DAILY',
  }) async {}

  @override
  Future<double> attendancePercentForStudent(String studentId, {int lookbackDays = 90}) async => 0;

  @override
  Future<List<Map<String, dynamic>>> listForStudent(String studentId, {int limit = 90}) async => [];

  @override
  Future<Map<String, String>> getMarksForClassDate({required String className, String? date}) async => {};

  @override
  Future<List<Map<String, dynamic>>> listClassHistory({
    required String className,
    String? studentId,
    int limit = 90,
  }) async =>
      [];

  @override
  Future<List<ErpRecord>> listDailyAggregates({int limit = 60}) async => [];
}

/// In-memory attendance store for dev / TEST_FIXTURES mode.
class InMemoryAttendanceRecordsRepository implements AttendanceRecordsRepository {
  InMemoryAttendanceRecordsRepository._();
  static final shared = InMemoryAttendanceRecordsRepository._();

  static final _records = <_AttendanceRow>[];

  @override
  Future<void> upsertDailyRecords({
    required String className,
    required Map<String, String> marks,
    required String markedByUserId,
    String? date,
    String source = 'DAILY',
  }) async {
    final schoolDate = date ?? DateTime.now().toIso8601String().substring(0, 10);
    for (final entry in marks.entries) {
      _records.removeWhere((r) => r.studentId == entry.key && r.date == schoolDate);
      _records.add(
        _AttendanceRow(
          studentId: entry.key,
          className: className,
          date: schoolDate,
          status: _normalizeStatus(entry.value),
          markedByUserId: markedByUserId,
          source: source,
        ),
      );
    }
  }

  @override
  Future<double> attendancePercentForStudent(String studentId, {int lookbackDays = 90}) async {
    final items = await listForStudent(studentId, limit: lookbackDays);
    if (items.isEmpty) return 0;
    var present = 0;
    for (final item in items) {
      final status = (item['status'] as String? ?? '').toUpperCase();
      if (status == 'PRESENT' || status == 'LATE') present++;
    }
    return double.parse(((present / items.length) * 100).toStringAsFixed(1));
  }

  @override
  Future<List<Map<String, dynamic>>> listForStudent(String studentId, {int limit = 90}) async {
    final cutoff = DateTime.now().subtract(Duration(days: limit)).toIso8601String().substring(0, 10);
    return _records
        .where((r) => r.studentId == studentId && r.date.compareTo(cutoff) >= 0)
        .map((r) => r.toJson())
        .toList()
      ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
  }

  @override
  Future<Map<String, String>> getMarksForClassDate({required String className, String? date}) async {
    final schoolDate = date ?? DateTime.now().toIso8601String().substring(0, 10);
    final map = <String, String>{};
    for (final row in _records.where((r) => r.className == className && r.date == schoolDate)) {
      map[row.studentId] = row.status;
    }
    return map;
  }

  @override
  Future<List<Map<String, dynamic>>> listClassHistory({
    required String className,
    String? studentId,
    int limit = 90,
  }) async {
    final cutoff = DateTime.now().subtract(Duration(days: limit)).toIso8601String().substring(0, 10);
    return _records
        .where((r) {
          if (r.className != className || r.date.compareTo(cutoff) < 0) return false;
          if (studentId != null && studentId.isNotEmpty && r.studentId != studentId) return false;
          return true;
        })
        .map((r) => r.toJson())
        .toList()
      ..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
  }

  @override
  Future<List<ErpRecord>> listDailyAggregates({int limit = 60}) async {
    final grouped = <String, List<_AttendanceRow>>{};
    for (final row in _records) {
      final key = '${row.className}|${row.date}';
      grouped.putIfAbsent(key, () => []).add(row);
    }
    final keys = grouped.keys.toList()..sort((a, b) => b.split('|').last.compareTo(a.split('|').last));
    final slice = keys.length > limit ? keys.sublist(0, limit) : keys;
    return slice.map((key) {
      final parts = key.split('|');
      final className = parts.first;
      final date = parts.last;
      final rows = grouped[key] ?? [];
      var present = 0;
      var absent = 0;
      var late = 0;
      for (final row in rows) {
        switch (row.status) {
          case 'ABSENT':
            absent++;
            break;
          case 'LATE':
            late++;
            break;
          default:
            present++;
        }
      }
      return ErpRecord(
        id: 'att-$className-$date',
        fields: {
          'className': className,
          'date': date,
          'present': present,
          'absent': absent,
          'late': late,
          'source': 'attendance_records',
        },
      );
    }).toList();
  }

  static String _normalizeStatus(String mark) {
    switch (mark.toUpperCase()) {
      case 'ABSENT':
        return 'ABSENT';
      case 'LATE':
        return 'LATE';
      case 'SICK':
        return 'SICK';
      default:
        return 'PRESENT';
    }
  }
}

class _AttendanceRow {
  _AttendanceRow({
    required this.studentId,
    required this.className,
    required this.date,
    required this.status,
    required this.markedByUserId,
    this.source = 'DAILY',
  });

  final String studentId;
  final String className;
  final String date;
  final String status;
  final String markedByUserId;
  final String source;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'className': className,
        'date': date,
        'status': status,
        'markedByUserId': markedByUserId,
        'source': source,
      };
}

class MysqlAttendanceRecordsRepository implements AttendanceRecordsRepository {
  MysqlAttendanceRecordsRepository(this._db);

  final MysqlDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<void> upsertDailyRecords({
    required String className,
    required Map<String, String> marks,
    required String markedByUserId,
    String? date,
    String source = 'DAILY',
  }) async {
    if (marks.isEmpty) return;
    final conn = await _db.connection();
    final schoolDate = date ?? DateTime.now().toIso8601String().substring(0, 10);
    for (final entry in marks.entries) {
      final studentId = entry.key;
      if (studentId.isEmpty) continue;
      final status = _normalizeStatus(entry.value);
      await conn.execute(
        '''
        INSERT INTO attendance_records (id, student_id, class_name, school_date, status, source, marked_by_user_id, created_at)
        VALUES (:id, :studentId, :className, :schoolDate, :status, :source, :markerId, NOW())
        ON DUPLICATE KEY UPDATE
          status = VALUES(status),
          class_name = VALUES(class_name),
          source = VALUES(source),
          marked_by_user_id = VALUES(marked_by_user_id)
        ''',
        {
          'id': _uuid.v4(),
          'studentId': studentId,
          'className': className,
          'schoolDate': schoolDate,
          'status': status,
          'source': source,
          'markerId': markedByUserId,
        },
      );
    }
  }

  @override
  Future<double> attendancePercentForStudent(String studentId, {int lookbackDays = 90}) async {
    final conn = await _db.connection();
    final cutoff = DateTime.now().subtract(Duration(days: lookbackDays)).toIso8601String().substring(0, 10);
    final result = await conn.execute(
      '''
      SELECT
        COUNT(*) AS total,
        SUM(CASE WHEN status IN ('PRESENT', 'LATE') THEN 1 ELSE 0 END) AS present
      FROM attendance_records
      WHERE student_id = :studentId AND school_date >= :cutoff
      ''',
      {'studentId': studentId, 'cutoff': cutoff},
    );
    if (result.rows.isEmpty) return 0;
    final row = result.rows.first.assoc();
    final total = int.tryParse('${row['total']}') ?? 0;
    final present = int.tryParse('${row['present']}') ?? 0;
    if (total == 0) return 0;
    return double.parse(((present / total) * 100).toStringAsFixed(1));
  }

  @override
  Future<List<Map<String, dynamic>>> listForStudent(String studentId, {int limit = 90}) async {
    final conn = await _db.connection();
    final cutoff = DateTime.now().subtract(Duration(days: limit)).toIso8601String().substring(0, 10);
    final result = await conn.execute(
      '''
      SELECT school_date AS date, status, class_name AS className, source
      FROM attendance_records
      WHERE student_id = :studentId AND school_date >= :cutoff
      ORDER BY school_date DESC
      LIMIT :limit
      ''',
      {'studentId': studentId, 'cutoff': cutoff, 'limit': limit},
    );
    return result.rows.map((r) => Map<String, dynamic>.from(r.assoc())).toList();
  }

  @override
  Future<Map<String, String>> getMarksForClassDate({required String className, String? date}) async {
    final conn = await _db.connection();
    final schoolDate = date ?? DateTime.now().toIso8601String().substring(0, 10);
    final result = await conn.execute(
      '''
      SELECT student_id AS studentId, status
      FROM attendance_records
      WHERE class_name = :className AND school_date = :schoolDate
      ''',
      {'className': className, 'schoolDate': schoolDate},
    );
    final map = <String, String>{};
    for (final row in result.rows) {
      final data = row.assoc();
      map[data['studentId'] ?? ''] = data['status'] ?? 'PRESENT';
    }
    return map;
  }

  @override
  Future<List<Map<String, dynamic>>> listClassHistory({
    required String className,
    String? studentId,
    int limit = 90,
  }) async {
    final conn = await _db.connection();
    final cutoff = DateTime.now().subtract(Duration(days: limit)).toIso8601String().substring(0, 10);
    final result = await conn.execute(
      studentId != null && studentId.isNotEmpty
          ? '''
      SELECT student_id AS studentId, school_date AS date, status, source
      FROM attendance_records
      WHERE class_name = :className AND school_date >= :cutoff AND student_id = :studentId
      ORDER BY school_date DESC
      LIMIT :limit
      '''
          : '''
      SELECT student_id AS studentId, school_date AS date, status, source
      FROM attendance_records
      WHERE class_name = :className AND school_date >= :cutoff
      ORDER BY school_date DESC
      LIMIT :limit
      ''',
      {
        'className': className,
        'cutoff': cutoff,
        'limit': limit,
        if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
      },
    );
    return result.rows.map((r) => Map<String, dynamic>.from(r.assoc())).toList();
  }

  @override
  Future<List<ErpRecord>> listDailyAggregates({int limit = 60}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT class_name AS className, school_date AS date,
             SUM(CASE WHEN status IN ('PRESENT', 'SICK') THEN 1 ELSE 0 END) AS present,
             SUM(CASE WHEN status = 'ABSENT' THEN 1 ELSE 0 END) AS absent,
             SUM(CASE WHEN status = 'LATE' THEN 1 ELSE 0 END) AS late
      FROM attendance_records
      GROUP BY class_name, school_date
      ORDER BY school_date DESC
      LIMIT :limit
      ''',
      {'limit': limit},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      final className = data['className'] ?? '';
      final date = data['date']?.toString() ?? '';
      return ErpRecord(
        id: 'att-$className-$date',
        fields: {
          'className': className,
          'date': date,
          'present': int.tryParse('${data['present']}') ?? 0,
          'absent': int.tryParse('${data['absent']}') ?? 0,
          'late': int.tryParse('${data['late']}') ?? 0,
          'source': 'attendance_records',
        },
      );
    }).toList();
  }

  static String _normalizeStatus(String mark) {
    switch (mark.toUpperCase()) {
      case 'ABSENT':
        return 'ABSENT';
      case 'LATE':
        return 'LATE';
      case 'SICK':
        return 'SICK';
      default:
        return 'PRESENT';
    }
  }
}
