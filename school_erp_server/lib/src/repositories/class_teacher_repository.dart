import 'package:school_erp_server/src/models/class_teacher.dart';

abstract class ClassTeacherRepository {
  Future<ClassTeacherAssignment?> getAssignment(String userId);
  Future<List<ClassDisciplineRecord>> listDiscipline(String className, String streamName);
  Future<ClassDisciplineRecord> saveDiscipline(ClassDisciplineRecord record);
  Future<List<ReportCardRemark>> listRemarks(String className, String streamName);
  Future<ReportCardRemark> saveRemark(ReportCardRemark remark);
  Future<List<PromotionRecommendation>> listPromotions(String className, String streamName);
  Future<PromotionRecommendation> savePromotion(PromotionRecommendation rec);
  Future<List<ParentNotice>> listNotices(String className, String streamName);
  Future<ParentNotice> saveNotice(ParentNotice notice);
  Future<List<WelfareCase>> listWelfare(String className, String streamName);
  Future<WelfareCase> saveWelfare(WelfareCase case_);
  Future<Map<String, String>> getTodayAttendance(String className, String streamName);
  Future<void> saveTodayAttendance(String className, String streamName, Map<String, String> marks);
  Future<List<Map<String, dynamic>>> listAttendanceHistory({
    required String className,
    required String streamName,
    String? studentId,
    int limit = 90,
  });
}

class InMemoryClassTeacherRepository implements ClassTeacherRepository {
  static final _assignments = <String, ClassTeacherAssignment>{};

  static void seedAssignment({
    required String userId,
    required String teacherName,
    required String className,
    required String streamName,
  }) {
    _assignments[userId] = ClassTeacherAssignment(
      userId: userId,
      teacherName: teacherName,
      className: className,
      streamName: streamName,
    );
  }

  static final _discipline = <ClassDisciplineRecord>[];

  static final _remarks = <ReportCardRemark>[];

  static final _promotions = <PromotionRecommendation>[];
  static final _notices = <ParentNotice>[];
  static final _welfare = <WelfareCase>[];

  static final _attendanceToday = <String, Map<String, String>>{};
  static final _attendanceHistory = <Map<String, dynamic>>[];

  @override
  Future<ClassTeacherAssignment?> getAssignment(String userId) async => _assignments[userId];

  @override
  Future<List<ClassDisciplineRecord>> listDiscipline(String className, String streamName) async =>
      _discipline.where((d) => true).toList();

  @override
  Future<ClassDisciplineRecord> saveDiscipline(ClassDisciplineRecord record) async {
    final index = _discipline.indexWhere((d) => d.id == record.id);
    if (index >= 0) {
      _discipline[index] = record;
    } else {
      _discipline.add(record);
    }
    return record;
  }

  @override
  Future<List<ReportCardRemark>> listRemarks(String className, String streamName) async =>
      List.from(_remarks);

  @override
  Future<ReportCardRemark> saveRemark(ReportCardRemark remark) async {
    final index = _remarks.indexWhere((r) => r.id == remark.id);
    if (index >= 0) {
      _remarks[index] = remark;
    } else {
      _remarks.add(remark);
    }
    return remark;
  }

  @override
  Future<List<PromotionRecommendation>> listPromotions(String className, String streamName) async =>
      List.from(_promotions);

  @override
  Future<PromotionRecommendation> savePromotion(PromotionRecommendation rec) async {
    _promotions.add(rec);
    return rec;
  }

  @override
  Future<List<ParentNotice>> listNotices(String className, String streamName) async => List.from(_notices);

  @override
  Future<ParentNotice> saveNotice(ParentNotice notice) async {
    _notices.add(notice);
    return notice;
  }

  @override
  Future<List<WelfareCase>> listWelfare(String className, String streamName) async => List.from(_welfare);

  @override
  Future<WelfareCase> saveWelfare(WelfareCase case_) async {
    final index = _welfare.indexWhere((w) => w.id == case_.id);
    if (index >= 0) {
      _welfare[index] = case_;
    } else {
      _welfare.add(case_);
    }
    return case_;
  }

  String _attendanceKey(String className, String streamName) => '$className|$streamName';

  @override
  Future<Map<String, String>> getTodayAttendance(String className, String streamName) async {
    return Map.from(_attendanceToday[_attendanceKey(className, streamName)] ?? {});
  }

  @override
  Future<void> saveTodayAttendance(String className, String streamName, Map<String, String> marks) async {
    _attendanceToday[_attendanceKey(className, streamName)] = marks;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    for (final entry in marks.entries) {
      _attendanceHistory.insert(0, {
        'className': className,
        'streamName': streamName,
        'date': today,
        'studentId': entry.key,
        'status': entry.value,
        'mark': entry.value,
      });
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listAttendanceHistory({
    required String className,
    required String streamName,
    String? studentId,
    int limit = 90,
  }) async {
    return _attendanceHistory
        .where((r) {
          if (r['className'] != className || r['streamName'] != streamName) return false;
          if (studentId != null && studentId.isNotEmpty && r['studentId'] != studentId) return false;
          return true;
        })
        .take(limit)
        .map((r) => Map<String, dynamic>.from(r))
        .toList();
  }
}
