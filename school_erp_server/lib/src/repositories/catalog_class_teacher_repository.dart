import 'package:school_erp_server/src/models/class_teacher.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';

/// Class teacher records persisted in catalog storage (works with MySQL or in-memory catalog).
class CatalogClassTeacherRepository implements ClassTeacherRepository {
  CatalogClassTeacherRepository(this._catalog, {required Future<ClassTeacherAssignment?> Function(String userId) lookupAssignment})
      : _lookupAssignment = lookupAssignment;

  final CatalogStore _catalog;
  final Future<ClassTeacherAssignment?> Function(String userId) _lookupAssignment;

  static const _discipline = 'class-teacher-discipline';
  static const _remarks = 'class-teacher-remarks';
  static const _promotions = 'class-teacher-promotions';
  static const _notices = 'class-teacher-notices';
  static const _welfare = 'class-teacher-welfare';
  static const _attendance = 'class-teacher-attendance';

  @override
  Future<ClassTeacherAssignment?> getAssignment(String userId) => _lookupAssignment(userId);

  @override
  Future<List<ClassDisciplineRecord>> listDiscipline(String className, String streamName) async {
    final rows = await _catalog.list(_discipline);
    return rows
        .where((r) => r.fields['className'] == className && r.fields['streamName'] == streamName)
        .map((r) => ClassDisciplineRecord.fromJson({...r.fields, 'id': r.id}))
        .toList();
  }

  @override
  Future<ClassDisciplineRecord> saveDiscipline(ClassDisciplineRecord record) async {
    final fields = record.toJson();
    if (record.id.isNotEmpty) {
      await _catalog.update(_discipline, record.id, fields);
      return record;
    }
    final created = await _catalog.create(_discipline, fields);
    return ClassDisciplineRecord.fromJson({...created.fields, 'id': created.id});
  }

  @override
  Future<List<ReportCardRemark>> listRemarks(String className, String streamName) async {
    final rows = await _catalog.list(_remarks);
    return rows
        .where((r) => r.fields['className'] == className && r.fields['streamName'] == streamName)
        .map((r) => ReportCardRemark.fromJson({...r.fields, 'id': r.id}))
        .toList();
  }

  @override
  Future<ReportCardRemark> saveRemark(ReportCardRemark remark) async {
    final fields = remark.toJson();
    if (remark.id.isNotEmpty) {
      await _catalog.update(_remarks, remark.id, fields);
      return remark;
    }
    final created = await _catalog.create(_remarks, fields);
    return ReportCardRemark.fromJson({...created.fields, 'id': created.id});
  }

  @override
  Future<List<PromotionRecommendation>> listPromotions(String className, String streamName) async {
    final rows = await _catalog.list(_promotions);
    return rows
        .where((r) => r.fields['className'] == className && r.fields['streamName'] == streamName)
        .map((r) => PromotionRecommendation.fromJson({...r.fields, 'id': r.id}))
        .toList();
  }

  @override
  Future<PromotionRecommendation> savePromotion(PromotionRecommendation rec) async {
    final fields = rec.toJson();
    if (rec.id.isNotEmpty) {
      await _catalog.update(_promotions, rec.id, fields);
      return rec;
    }
    final created = await _catalog.create(_promotions, fields);
    return PromotionRecommendation.fromJson({...created.fields, 'id': created.id});
  }

  @override
  Future<List<ParentNotice>> listNotices(String className, String streamName) async {
    final rows = await _catalog.list(_notices);
    return rows
        .where((r) => r.fields['className'] == className && r.fields['streamName'] == streamName)
        .map((r) => ParentNotice.fromJson({...r.fields, 'id': r.id}))
        .toList();
  }

  @override
  Future<ParentNotice> saveNotice(ParentNotice notice) async {
    final fields = notice.toJson();
    if (notice.id.isNotEmpty) {
      await _catalog.update(_notices, notice.id, fields);
      return notice;
    }
    final created = await _catalog.create(_notices, fields);
    return ParentNotice.fromJson({...created.fields, 'id': created.id});
  }

  @override
  Future<List<WelfareCase>> listWelfare(String className, String streamName) async {
    final rows = await _catalog.list(_welfare);
    return rows
        .where((r) => r.fields['className'] == className && r.fields['streamName'] == streamName)
        .map((r) => WelfareCase.fromJson({...r.fields, 'id': r.id}))
        .toList();
  }

  @override
  Future<WelfareCase> saveWelfare(WelfareCase case_) async {
    final fields = case_.toJson();
    if (case_.id.isNotEmpty) {
      await _catalog.update(_welfare, case_.id, fields);
      return case_;
    }
    final created = await _catalog.create(_welfare, fields);
    return WelfareCase.fromJson({...created.fields, 'id': created.id});
  }

  @override
  Future<Map<String, String>> getTodayAttendance(String className, String streamName) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rows = await _catalog.list(_attendance);
    final map = <String, String>{};
    for (final r in rows) {
      if (r.fields['className'] == className &&
          r.fields['streamName'] == streamName &&
          r.fields['date'] == today) {
        map[r.fields['studentId'] as String? ?? ''] = r.fields['mark'] as String? ?? 'PRESENT';
      }
    }
    return map;
  }

  @override
  Future<void> saveTodayAttendance(String className, String streamName, Map<String, String> marks) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final existing = await _catalog.list(_attendance);
    for (final entry in marks.entries) {
      final match = existing.where(
        (r) =>
            r.fields['className'] == className &&
            r.fields['streamName'] == streamName &&
            r.fields['date'] == today &&
            r.fields['studentId'] == entry.key,
      );
      if (match.isNotEmpty) {
        await _catalog.update(_attendance, match.first.id, {'mark': entry.value});
      } else {
        await _catalog.create(_attendance, {
          'className': className,
          'streamName': streamName,
          'date': today,
          'studentId': entry.key,
          'mark': entry.value,
        });
      }
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listAttendanceHistory({
    required String className,
    required String streamName,
    String? studentId,
    int limit = 90,
  }) async {
    final rows = await _catalog.list(_attendance);
    return rows
        .where((r) {
          if (r.fields['className'] != className || r.fields['streamName'] != streamName) return false;
          if (studentId != null && studentId.isNotEmpty && r.fields['studentId'] != studentId) return false;
          return true;
        })
        .map((r) => {
              'id': r.id,
              'className': r.fields['className'],
              'streamName': r.fields['streamName'],
              'date': r.fields['date'],
              'studentId': r.fields['studentId'],
              'status': r.fields['mark'],
              'mark': r.fields['mark'],
            })
        .take(limit)
        .toList();
  }
}
