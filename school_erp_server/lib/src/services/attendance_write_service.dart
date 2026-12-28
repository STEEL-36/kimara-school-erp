import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';

/// Single write funnel for daily student attendance across AM register, class teacher, and subject teacher.
class AttendanceWriteService {
  AttendanceWriteService(this._records);

  final AttendanceRecordsRepository _records;

  Future<void> recordDaily({
    required String className,
    required Map<String, String> marks,
    required String markedByUserId,
    String? date,
    String source = 'DAILY',
  }) async {
    if (marks.isEmpty) return;
    await _records.upsertDailyRecords(
      className: className,
      marks: marks,
      markedByUserId: markedByUserId,
      date: date,
      source: source,
    );
  }
}

/// Read-side helpers for unified attendance_records store.
class AttendanceReadService {
  AttendanceReadService(this._records);

  final AttendanceRecordsRepository _records;

  Future<Map<String, String>> todayMarks(String className) =>
      _records.getMarksForClassDate(className: className);

  Future<List<Map<String, dynamic>>> classHistory({
    required String className,
    String? studentId,
    int limit = 90,
  }) =>
      _records.listClassHistory(className: className, studentId: studentId, limit: limit);

  Future<List<ErpRecord>> dailyAggregates({int limit = 60}) =>
      _records.listDailyAggregates(limit: limit);
}
