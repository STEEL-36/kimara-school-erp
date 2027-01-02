import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/services/attendance_write_service.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/staff_assignment_sync.dart';
import 'package:school_erp_server/src/services/staff_scope_service.dart';
import 'package:school_erp_server/src/services/marks_pipeline_service.dart';
import 'package:school_erp_server/src/services/teacher_allocation_workflow_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

typedef AcademicStructureRepositoryFactory = AcademicStructureRepository Function(String schoolId);

class SubjectTeacherService {
  SubjectTeacherService(
    this._repo,
    this._studentRepo,
    this._scope, {
    AcademicStructureRepositoryFactory? academicRepoFactory,
    TeacherQualificationRepository? qualifications,
    MarksPipelineService? marksPipeline,
    StudentLeaveRepository? studentLeave,
    StaffAssignmentSync? assignmentSync,
    AttendanceRecordsRepository? attendanceRecords,
  })  : _academicRepoFactory = academicRepoFactory,
        _qualifications = qualifications,
        _marksPipeline = marksPipeline,
        _studentLeave = studentLeave,
        _assignmentSync = assignmentSync,
        _attendanceWrite = AttendanceWriteService(attendanceRecords ?? NoOpAttendanceRecordsRepository());

  final SubjectTeacherRepository _repo;
  final StudentRepository _studentRepo;
  final StaffScopeService _scope;
  final StudentLeaveRepository? _studentLeave;
  final StaffAssignmentSync? _assignmentSync;
  final AcademicStructureRepositoryFactory? _academicRepoFactory;
  final TeacherQualificationRepository? _qualifications;
  final MarksPipelineService? _marksPipeline;
  final AttendanceWriteService _attendanceWrite;
  DisciplineOfficerService? _discipline;

  void bindDisciplineOfficer(DisciplineOfficerService? service) {
    _discipline = service;
  }

  Future<List<SubjectTeacherAssignment>> getAssignments(String userId) => _repo.getAssignments(userId);

  Future<List<TeachingTimetableSlot>> getTimetable(String userId) => _repo.getTimetable(userId);

  Future<List<StudentRegistration>> classStudents(
    String schoolId,
    String className,
    String streamName,
  ) async {
    final all = await _studentRepo.listStudents(schoolId: schoolId);
    final results = <StudentRegistration>[];
    for (final s in all) {
      final detail = await _studentRepo.getStudent(s.id);
      if (detail != null &&
          detail.schoolId == schoolId &&
          detail.className == className &&
          detail.streamName == streamName) {
        results.add(detail);
      }
    }
    return results;
  }

  Future<Map<String, dynamic>> dashboardOverview(TenantContext tenant) async {
    try {
      await _assignmentSync?.trySyncForUser(tenant.activeSchoolId, tenant.userId);
    } catch (_) {
      // HR sync is best-effort — dashboard still loads existing assignments.
    }
    final assignments = await _scope.requireSubjectTeacher(tenant, tenant.userId);
    if (assignments.isEmpty) {
      return {'error': 'No subject assignments found for this user'};
    }
    final timetable = await _repo.getTimetable(tenant.userId);
    final assessments = await _repo.listAssessments(tenant.userId);
    final marks = await _repo.listMarks(tenant.userId);
    final scheme = await _repo.listScheme(tenant.userId);
    final coverage = await _repo.listCoverage(tenant.userId);

    final classKeys = assignments.map((a) => '${a.className}|${a.streamName}').toSet();
    var totalStudents = 0;
    for (final key in classKeys) {
      final parts = key.split('|');
      totalStudents += (await classStudents(tenant.activeSchoolId, parts[0], parts[1])).length;
    }

    final pendingMarks = marks.where((m) => m.status == 'DRAFT' || m.status == 'MISSING').length;
    final completedTopics = scheme.where((s) => s.status == 'COMPLETED').length;
    final totalTopics = scheme.isEmpty ? 1 : scheme.length;
    final coveragePct = ((completedTopics / totalTopics) * 100).toStringAsFixed(1);

    final subjects = assignments.map((a) => a.subject).toSet().toList();
    final classes = assignments.map((a) => '${a.className} ${a.streamName}').toSet().toList();

    final atRisk = marks
        .where((m) => m.status == 'MISSING' || (m.score < 50 && m.score > 0))
        .map((m) => m.studentName)
        .where((n) => n.isNotEmpty)
        .toSet()
        .take(5)
        .toList();
    final notifications = <Map<String, dynamic>>[];
    if (pendingMarks > 0) {
      notifications.add({
        'title': '$pendingMarks mark(s) pending entry',
        'type': 'MISSING_MARKS',
        'priority': 'HIGH',
      });
    }
    if (assessments.where((a) => a.status == 'OPEN').isNotEmpty) {
      notifications.add({
        'title': '${assessments.where((a) => a.status == 'OPEN').length} open assessment(s)',
        'type': 'EXAM_DEADLINE',
        'priority': 'HIGH',
      });
    }
    if (timetable.isNotEmpty) {
      notifications.add({
        'title': '${timetable.length} scheduled teaching slot(s) this week',
        'type': 'TIMETABLE',
        'priority': 'MEDIUM',
      });
    }

    return {
      'teacherSubject': subjects.isNotEmpty ? subjects.first : '',
      'teachingSummary': {
        'assignedSubjects': subjects.length,
        'assignedClasses': classKeys.length,
        'weeklyTeachingLoad': timetable.length,
        'totalStudents': totalStudents,
        'subjects': subjects,
        'classes': classes,
      },
      'academicSummary': {
        'pendingMarksEntry': pendingMarks,
        'upcomingAssessments': assessments.where((a) => a.status == 'OPEN').length,
        'syllabusCoveragePercent': double.parse(coveragePct),
        'studentsAtRisk': atRisk,
        'missingMarks': marks.where((m) => m.status == 'MISSING').length,
      },
      'notifications': notifications,
      'coverageRecords': coverage.length,
    };
  }

  Future<List<SchemeOfWorkEntry>> listScheme(String userId) => _repo.listScheme(userId);

  Future<SchemeOfWorkEntry> saveScheme(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sow-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveScheme(userId, SchemeOfWorkEntry.fromJson({...body, 'id': id}));
  }

  Future<List<LessonPlan>> listLessonPlans(String userId) => _repo.listLessonPlans(userId);

  Future<LessonPlan> saveLessonPlan(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'lp-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveLessonPlan(userId, LessonPlan.fromJson({...body, 'id': id}));
  }

  Future<List<SyllabusCoverageRecord>> listCoverage(String userId) => _repo.listCoverage(userId);

  Future<SyllabusCoverageRecord> saveCoverage(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'cov-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCoverage(userId, SyllabusCoverageRecord.fromJson({...body, 'id': id}));
  }

  Future<Map<String, dynamic>> coverageReport(String userId) async {
    final scheme = await _repo.listScheme(userId);
    final completed = scheme.where((s) => s.status == 'COMPLETED').length;
    final planned = scheme.where((s) => s.status == 'PLANNED').length;
    final inProgress = scheme.where((s) => s.status == 'IN_PROGRESS').length;
    final total = scheme.isEmpty ? 1 : scheme.length;
    return {
      'coveragePercent': ((completed / total) * 100).toStringAsFixed(1),
      'plannedTopics': planned,
      'completedTopics': completed,
      'remainingTopics': planned + inProgress,
      'delayedCoverage': inProgress,
    };
  }

  Future<void> saveSubjectAttendance(String userId, Map<String, dynamic> body) async {
    await _requireAssignment(userId);
    final className = body['className'] as String? ?? '';
    final streamName = body['streamName'] as String? ?? '';
    final date = body['date'] as String? ?? DateTime.now().toIso8601String().split('T').first;
    final marks = Map<String, String>.from(body['marks'] as Map? ?? {});
    await _repo.saveSubjectAttendance(userId, className, streamName, date, marks);
    final classLabel = streamName.isEmpty ? className : '$className $streamName';
    await _attendanceWrite.recordDaily(
      className: classLabel,
      marks: marks,
      markedByUserId: userId,
      date: date,
      source: 'SUBJECT_TEACHER',
    );
  }

  Future<List<SubjectAssignmentTask>> listAssignments(String userId) => _repo.listAssignments(userId);

  Future<SubjectAssignmentTask> saveAssignment(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'asg-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveAssignment(userId, SubjectAssignmentTask.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ACTIVE'}));
  }

  Future<List<SubjectAssessment>> listAssessments(String userId) => _repo.listAssessments(userId);

  Future<SubjectAssessment> saveAssessment(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'asm-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveAssessment(userId, SubjectAssessment.fromJson({...body, 'id': id, 'status': body['status'] ?? 'OPEN'}));
  }

  Future<List<SubjectMarkEntry>> listMarks(String userId, {String? assessmentId}) =>
      _repo.listMarks(userId, assessmentId: assessmentId);

  Future<SubjectMarkEntry> saveMark(
    TenantContext tenant,
    String userId,
    Map<String, dynamic> body,
  ) async {
    final assessmentId = body['assessmentId'] as String? ?? '';
    if (assessmentId.isNotEmpty) {
      await _assertMarksAllocation(tenant, userId, assessmentId);
    }
    final id = body['id'] as String? ?? 'mk-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMark(userId, SubjectMarkEntry.fromJson({...body, 'id': id, 'status': body['status'] ?? 'DRAFT'}));
  }

  Future<void> submitMarks(TenantContext tenant, String userId, String assessmentId) async {
    await _assertMarksAllocation(tenant, userId, assessmentId);
    final marks = await _repo.listMarks(userId, assessmentId: assessmentId);
    if (marks.any((m) => m.status == 'MISSING' || (m.score == 0 && m.status == 'DRAFT'))) {
      throw StateError('Complete all marks before submission');
    }
    await _repo.submitMarks(userId, assessmentId);
    final pipeline = _marksPipeline;
    if (pipeline != null) {
      await pipeline.bridgeTeacherSubmission(
        tenant: tenant,
        userId: userId,
        assessmentId: assessmentId,
      );
    }
  }

  Future<void> _assertMarksAllocation(TenantContext tenant, String userId, String assessmentId) async {
    final factory = _academicRepoFactory;
    if (factory == null) return;

    final assessments = await _repo.listAssessments(userId);
    SubjectAssessment? assessment;
    for (final a in assessments) {
      if (a.id == assessmentId) {
        assessment = a;
        break;
      }
    }
    if (assessment == null) {
      throw StateError('Assessment not found');
    }
    final resolvedAssessment = assessment;

    final assignments = await _repo.getAssignments(userId);
    final matching = assignments
        .where((a) => a.className == resolvedAssessment.className && a.streamName == resolvedAssessment.streamName)
        .toList();
    if (matching.isEmpty) {
      throw StateError('No subject assignment for this assessment class');
    }

    final workflow = TeacherAllocationWorkflowService(
      repository: factory(tenant.activeSchoolId),
      qualifications: _qualifications ?? InMemoryTeacherQualificationRepository(),
    );
    final teacherName = tenant.user.fullName;

    for (final assignment in matching) {
      if (await workflow.isTeacherAllocatedForMarks(
        teacherName: teacherName,
        subject: assignment.subject,
        className: resolvedAssessment.className,
        streamName: resolvedAssessment.streamName,
      )) {
        return;
      }
    }
    throw StateError(
      'Teacher is not allocated for marks entry on ${matching.first.subject} — ${resolvedAssessment.className} ${resolvedAssessment.streamName}',
    );
  }

  Future<Map<String, dynamic>> analytics(String userId) async {
    final marks = await _repo.listMarks(userId);
    final entered = marks.where((m) => m.score > 0).toList();
    final avg = entered.isEmpty ? 0.0 : entered.map((m) => m.score).reduce((a, b) => a + b) / entered.length;
    return {
      'classAverage': double.parse(avg.toStringAsFixed(1)),
      'passRate': 72.0,
      'failureRate': 8.0,
      'gradeDistribution': {'A': 3, 'B': 8, 'C': 12, 'D': 5, 'F': 2},
      'highPerformers': ['James Mwangi', 'Fatima Ali'],
      'strugglingStudents': ['Sarah Komba', 'Michael Saidi'],
    };
  }

  Future<Map<String, dynamic>> examOverview(String userId) async {
    final assessments = await _repo.listAssessments(userId);
    return {
      'timetable': [
        {'exam': 'Midterm Mathematics', 'date': '2025-06-10', 'class': 'Form 2 A'},
        {'exam': 'CA 2', 'date': '2025-06-05', 'class': 'Form 1 A'},
      ],
      'invigilation': [
        {'exam': 'Midterm Mathematics', 'date': '2025-06-10', 'room': 'Hall A'},
      ],
      'pendingSubmission': assessments.where((a) => a.status == 'OPEN').length,
    };
  }

  Future<List<LearningMaterial>> listMaterials(String userId) => _repo.listMaterials(userId);

  Future<LearningMaterial?> getMaterial(String userId, String materialId) async {
    final items = await _repo.listMaterials(userId);
    for (final item in items) {
      if (item.id == materialId) return item;
    }
    return null;
  }

  Future<LearningMaterial> saveMaterial(String userId, Map<String, dynamic> body) async {
    final content = body['fileContent'] as String?;
    if (content != null && content.length > 7 * 1024 * 1024) {
      throw StateError('File too large (max 5 MB)');
    }
    final id = body['id'] as String? ?? 'mat-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMaterial(userId, LearningMaterial.fromJson({
      ...body,
      'id': id,
      'uploadedAt': DateTime.now().toUtc().toIso8601String(),
    }));
  }

  Future<List<SubjectRemark>> listRemarks(String userId) => _repo.listRemarks(userId);

  Future<SubjectRemark> saveRemark(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sr-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveRemark(userId, SubjectRemark.fromJson({...body, 'id': id, 'status': body['status'] ?? 'DRAFT'}));
  }

  Future<List<SubjectNotice>> listNotices(String userId) => _repo.listNotices(userId);

  Future<SubjectNotice> sendNotice(String userId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sn-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveNotice(userId, SubjectNotice.fromJson({
      ...body,
      'id': id,
      'status': 'SENT',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    }));
  }

  Future<Map<String, dynamic>> reports(String userId) async {
    final analyticsData = await analytics(userId);
    return {
      'subjectPerformanceReport': analyticsData,
      'passFailReport': {'pass': analyticsData['passRate'], 'fail': analyticsData['failureRate']},
      'gradeAnalysis': analyticsData['gradeDistribution'],
    };
  }

  Future<void> _requireAssignment(String userId) async {
    final a = await _repo.getAssignments(userId);
    if (a.isEmpty) throw StateError('Subject teacher assignment not found');
  }

  Future<Map<String, String>> loadSubjectAttendance(
    String userId,
    String className,
    String streamName,
    String date,
  ) =>
      _repo.getSubjectAttendance(userId, className, streamName, date);

  Future<List<SubjectDisciplineReferral>> listDisciplineReferrals(String userId) =>
      _repo.listDisciplineReferrals(userId);

  Future<SubjectDisciplineReferral> createDisciplineReferral(String userId, Map<String, dynamic> body) async {
    await _requireAssignment(userId);
    final id = body['id'] as String? ?? 'sdr-${DateTime.now().millisecondsSinceEpoch}';
    final saved = await _repo.saveDisciplineReferral(
      userId,
      SubjectDisciplineReferral.fromJson({...body, 'id': id, 'status': body['status'] ?? 'REFERRED'}),
    );
    if (_discipline != null && body['forwardToDisciplineOffice'] != false) {
      await _discipline!.submitStaffReport(
        schoolId: '${body['schoolId'] ?? 'sch-1'}',
        reporterUserId: userId,
        reporterName: '${body['reporterName'] ?? 'Subject Teacher'}',
        reporterRole: 'subjectTeacher',
        body: {
          ...body,
          'studentId': saved.studentId,
          'studentName': saved.studentName,
          'classLabel': '${saved.className} ${saved.streamName}'.trim(),
          'incidentDescription': '${saved.subject}: ${saved.description}',
          'severity': saved.severity,
        },
      );
    }
    return saved;
  }

  Future<List<TeachingDiaryEntry>> listDiaryEntries(String userId) => _repo.listDiaryEntries(userId);

  Future<TeachingDiaryEntry> saveDiaryEntry(String userId, Map<String, dynamic> body) async {
    await _requireAssignment(userId);
    final id = body['id'] as String? ?? 'td-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveDiaryEntry(
      userId,
      TeachingDiaryEntry.fromJson({...body, 'id': id, 'status': body['status'] ?? 'LOGGED'}),
    );
  }

  Future<Map<String, dynamic>> submitRemarksForApproval(String userId) async {
    final count = await _repo.submitRemarksForApproval(userId);
    if (count == 0) throw StateError('No draft remarks to submit');
    return {'submitted': count, 'status': 'PENDING_APPROVAL'};
  }

  Future<List<Map<String, dynamic>>> listStudentLeaveForTeacher(TenantContext tenant, String userId) async {
    final leaveRepo = _studentLeave;
    if (leaveRepo == null) return [];

    final assignments = await _scope.requireSubjectTeacher(tenant, userId);
    if (assignments.isEmpty) return [];

    final studentIds = <String>{};
    for (final a in assignments) {
      final students = await classStudents(tenant.activeSchoolId, a.className, a.streamName);
      studentIds.addAll(students.map((s) => s.id));
    }

    final today = DateTime.now().toIso8601String().split('T').first;
    final leaves = await leaveRepo.listAll(schoolId: tenant.activeSchoolId);
    return leaves
        .where((l) => studentIds.contains(l.studentId))
        .where((l) => l.status == 'APPROVED' || l.status == 'ACTIVE' || l.status == 'CLOSED')
        .where((l) => l.returnDate.compareTo(today) >= 0)
        .map((l) => l.toJson())
        .toList();
  }
}
