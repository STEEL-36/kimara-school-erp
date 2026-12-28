import 'package:school_erp_server/src/models/subject_teacher.dart';

abstract class SubjectTeacherRepository {
  Future<List<SubjectTeacherAssignment>> getAssignments(String userId);
  Future<List<TeachingTimetableSlot>> getTimetable(String userId);
  Future<List<SchemeOfWorkEntry>> listScheme(String userId);
  Future<SchemeOfWorkEntry> saveScheme(String userId, SchemeOfWorkEntry entry);
  Future<List<LessonPlan>> listLessonPlans(String userId);
  Future<LessonPlan> saveLessonPlan(String userId, LessonPlan plan);
  Future<List<SyllabusCoverageRecord>> listCoverage(String userId);
  Future<SyllabusCoverageRecord> saveCoverage(String userId, SyllabusCoverageRecord record);
  Future<Map<String, String>> getSubjectAttendance(String userId, String className, String streamName, String date);
  Future<void> saveSubjectAttendance(String userId, String className, String streamName, String date, Map<String, String> marks);
  Future<List<SubjectAssignmentTask>> listAssignments(String userId);
  Future<SubjectAssignmentTask> saveAssignment(String userId, SubjectAssignmentTask task);
  Future<List<SubjectAssessment>> listAssessments(String userId);
  Future<SubjectAssessment> saveAssessment(String userId, SubjectAssessment assessment);
  Future<List<SubjectMarkEntry>> listMarks(String userId, {String? assessmentId});
  Future<SubjectMarkEntry> saveMark(String userId, SubjectMarkEntry mark);
  Future<void> submitMarks(String userId, String assessmentId);
  Future<List<LearningMaterial>> listMaterials(String userId);
  Future<LearningMaterial> saveMaterial(String userId, LearningMaterial material);
  Future<List<SubjectRemark>> listRemarks(String userId);
  Future<SubjectRemark> saveRemark(String userId, SubjectRemark remark);
  Future<List<SubjectNotice>> listNotices(String userId);
  Future<SubjectNotice> saveNotice(String userId, SubjectNotice notice);
  Future<List<SubjectDisciplineReferral>> listDisciplineReferrals(String userId);
  Future<SubjectDisciplineReferral> saveDisciplineReferral(String userId, SubjectDisciplineReferral referral);
  Future<List<TeachingDiaryEntry>> listDiaryEntries(String userId);
  Future<TeachingDiaryEntry> saveDiaryEntry(String userId, TeachingDiaryEntry entry);
  Future<int> submitRemarksForApproval(String userId);
}

class InMemorySubjectTeacherRepository implements SubjectTeacherRepository {
  static final InMemorySubjectTeacherRepository shared = InMemorySubjectTeacherRepository._();

  factory InMemorySubjectTeacherRepository() => shared;

  InMemorySubjectTeacherRepository._();

  static final _assignments = <String, List<SubjectTeacherAssignment>>{};

  /// Test/E2E fixture helper.
  static void seedAssignment(String userId, SubjectTeacherAssignment assignment) {
    _assignments[userId] = [...(_assignments[userId] ?? []), assignment];
  }

  static final _timetable = <String, List<TeachingTimetableSlot>>{};

  static final _scheme = <SchemeOfWorkEntry>[];

  static final _lessonPlans = <LessonPlan>[];

  static final _coverage = <SyllabusCoverageRecord>[];

  static final _assignmentTasks = <SubjectAssignmentTask>[];

  static final _assessments = <SubjectAssessment>[];

  static final _marks = <SubjectMarkEntry>[];

  static final _materials = <LearningMaterial>[];

  static final _remarks = <SubjectRemark>[];

  static final _notices = <SubjectNotice>[];
  static final _disciplineReferrals = <SubjectDisciplineReferral>[];
  static final _diaryEntries = <TeachingDiaryEntry>[];
  static final _attendance = <String, Map<String, String>>{};

  @override
  Future<List<SubjectTeacherAssignment>> getAssignments(String userId) async =>
      List.from(_assignments[userId] ?? []);

  @override
  Future<List<TeachingTimetableSlot>> getTimetable(String userId) async =>
      List.from(_timetable[userId] ?? []);

  @override
  Future<List<SchemeOfWorkEntry>> listScheme(String userId) async => List.from(_scheme);

  @override
  Future<SchemeOfWorkEntry> saveScheme(String userId, SchemeOfWorkEntry entry) async {
    final i = _scheme.indexWhere((e) => e.id == entry.id);
    if (i >= 0) {
      _scheme[i] = entry;
    } else {
      _scheme.add(entry);
    }
    return entry;
  }

  @override
  Future<List<LessonPlan>> listLessonPlans(String userId) async => List.from(_lessonPlans);

  @override
  Future<LessonPlan> saveLessonPlan(String userId, LessonPlan plan) async {
    final i = _lessonPlans.indexWhere((e) => e.id == plan.id);
    if (i >= 0) {
      _lessonPlans[i] = plan;
    } else {
      _lessonPlans.add(plan);
    }
    return plan;
  }

  @override
  Future<List<SyllabusCoverageRecord>> listCoverage(String userId) async => List.from(_coverage);

  @override
  Future<SyllabusCoverageRecord> saveCoverage(String userId, SyllabusCoverageRecord record) async {
    final i = _coverage.indexWhere((e) => e.id == record.id);
    if (i >= 0) {
      _coverage[i] = record;
    } else {
      _coverage.add(record);
    }
    return record;
  }

  String _attKey(String className, String streamName, String date) => '$className|$streamName|$date';

  @override
  Future<Map<String, String>> getSubjectAttendance(String userId, String className, String streamName, String date) async =>
      Map.from(_attendance[_attKey(className, streamName, date)] ?? {});

  @override
  Future<void> saveSubjectAttendance(String userId, String className, String streamName, String date, Map<String, String> marks) async {
    _attendance[_attKey(className, streamName, date)] = marks;
  }

  @override
  Future<List<SubjectAssignmentTask>> listAssignments(String userId) async => List.from(_assignmentTasks);

  @override
  Future<SubjectAssignmentTask> saveAssignment(String userId, SubjectAssignmentTask task) async {
    final i = _assignmentTasks.indexWhere((e) => e.id == task.id);
    if (i >= 0) {
      _assignmentTasks[i] = task;
    } else {
      _assignmentTasks.add(task);
    }
    return task;
  }

  @override
  Future<List<SubjectAssessment>> listAssessments(String userId) async => List.from(_assessments);

  @override
  Future<SubjectAssessment> saveAssessment(String userId, SubjectAssessment assessment) async {
    final i = _assessments.indexWhere((e) => e.id == assessment.id);
    if (i >= 0) {
      _assessments[i] = assessment;
    } else {
      _assessments.add(assessment);
    }
    return assessment;
  }

  @override
  Future<List<SubjectMarkEntry>> listMarks(String userId, {String? assessmentId}) async {
    if (assessmentId == null) return List.from(_marks);
    return _marks.where((m) => m.assessmentId == assessmentId).toList();
  }

  @override
  Future<SubjectMarkEntry> saveMark(String userId, SubjectMarkEntry mark) async {
    if (mark.score < 0) throw StateError('Score cannot be negative');
    if (mark.score > mark.maxMarks) throw StateError('Score exceeds maximum marks');
    final i = _marks.indexWhere((e) => e.id == mark.id);
    if (i >= 0) {
      if (_marks[i].status == 'SUBMITTED') throw StateError('Marks are read-only after submission');
      _marks[i] = mark;
    } else {
      _marks.add(mark);
    }
    return mark;
  }

  @override
  Future<void> submitMarks(String userId, String assessmentId) async {
    for (var i = 0; i < _marks.length; i++) {
      if (_marks[i].assessmentId == assessmentId) {
        _marks[i] = _marks[i].copyWith(status: 'SUBMITTED');
      }
    }
    final ai = _assessments.indexWhere((a) => a.id == assessmentId);
    if (ai >= 0) {
      final a = _assessments[ai];
      _assessments[ai] = SubjectAssessment(
        id: a.id,
        name: a.name,
        className: a.className,
        streamName: a.streamName,
        type: a.type,
        maxMarks: a.maxMarks,
        weightPercent: a.weightPercent,
        status: 'SUBMITTED',
        examinationId: a.examinationId,
        subject: a.subject,
      );
    }
  }

  @override
  Future<List<LearningMaterial>> listMaterials(String userId) async => List.from(_materials);

  @override
  Future<LearningMaterial> saveMaterial(String userId, LearningMaterial material) async {
    _materials.add(material);
    return material;
  }

  @override
  Future<List<SubjectRemark>> listRemarks(String userId) async => List.from(_remarks);

  @override
  Future<SubjectRemark> saveRemark(String userId, SubjectRemark remark) async {
    final i = _remarks.indexWhere((e) => e.id == remark.id);
    if (i >= 0) {
      _remarks[i] = remark;
    } else {
      _remarks.add(remark);
    }
    return remark;
  }

  @override
  Future<List<SubjectNotice>> listNotices(String userId) async => List.from(_notices);

  @override
  Future<SubjectNotice> saveNotice(String userId, SubjectNotice notice) async {
    _notices.add(notice);
    return notice;
  }

  @override
  Future<List<SubjectDisciplineReferral>> listDisciplineReferrals(String userId) async =>
      List.from(_disciplineReferrals);

  @override
  Future<SubjectDisciplineReferral> saveDisciplineReferral(String userId, SubjectDisciplineReferral referral) async {
    final i = _disciplineReferrals.indexWhere((e) => e.id == referral.id);
    if (i >= 0) {
      _disciplineReferrals[i] = referral;
    } else {
      _disciplineReferrals.add(referral);
    }
    return referral;
  }

  @override
  Future<List<TeachingDiaryEntry>> listDiaryEntries(String userId) async => List.from(_diaryEntries);

  @override
  Future<TeachingDiaryEntry> saveDiaryEntry(String userId, TeachingDiaryEntry entry) async {
    final i = _diaryEntries.indexWhere((e) => e.id == entry.id);
    if (i >= 0) {
      _diaryEntries[i] = entry;
    } else {
      _diaryEntries.add(entry);
    }
    return entry;
  }

  @override
  Future<int> submitRemarksForApproval(String userId) async {
    var count = 0;
    for (var i = 0; i < _remarks.length; i++) {
      if (_remarks[i].status == 'DRAFT') {
        final r = _remarks[i];
        _remarks[i] = SubjectRemark(
          id: r.id,
          studentId: r.studentId,
          studentName: r.studentName,
          remark: r.remark,
          term: r.term,
          status: 'PENDING_APPROVAL',
        );
        count++;
      }
    }
    return count;
  }
}
