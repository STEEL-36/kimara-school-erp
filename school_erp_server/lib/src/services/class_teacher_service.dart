import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/class_teacher.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/attendance_write_service.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/staff_assignment_sync.dart';
import 'package:school_erp_server/src/services/staff_scope_service.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

class ClassTeacherService {
  ClassTeacherService(
    this._classTeacherRepo,
    this._studentRepo,
    this._scope, {
    AttendanceRecordsRepository? attendanceRecords,
    StaffAssignmentSync? assignmentSync,
    AcademicStructureRepository Function(String schoolId)? academicRepoFactory,
  })  : _attendanceRecords = attendanceRecords ?? NoOpAttendanceRecordsRepository(),
        _attendanceWrite = AttendanceWriteService(attendanceRecords ?? NoOpAttendanceRecordsRepository()),
        _attendanceRead = AttendanceReadService(attendanceRecords ?? NoOpAttendanceRecordsRepository()),
        _assignmentSync = assignmentSync,
        _academicRepoFactory = academicRepoFactory;

  final ClassTeacherRepository _classTeacherRepo;
  final StudentRepository _studentRepo;
  final StaffScopeService _scope;
  final AttendanceRecordsRepository _attendanceRecords;
  final AttendanceWriteService _attendanceWrite;
  final AttendanceReadService _attendanceRead;
  final StaffAssignmentSync? _assignmentSync;
  final AcademicStructureRepository Function(String schoolId)? _academicRepoFactory;
  DisciplineOfficerService? _discipline;

  void bindDisciplineOfficer(DisciplineOfficerService? service) {
    _discipline = service;
  }

  Future<ClassTeacherAssignment?> _resolveAssignment(TenantContext tenant) async {
    await _assignmentSync?.trySyncForUser(tenant.activeSchoolId, tenant.userId);
    final assignment = await _classTeacherRepo.getAssignment(tenant.userId);
    if (assignment == null) return null;
    final unit = listFilterAcademicUnit(tenant);
    if (unit != null && !classNameInAcademicUnit(assignment.className, unit)) return null;
    return assignment;
  }

  Map<String, dynamic> _emptyDashboard({bool needsAssignment = true}) => {
        'needsAssignment': needsAssignment,
        'assignment': null,
        'classSummary': {
          'totalStudents': 0,
          'maleStudents': 0,
          'femaleStudents': 0,
          'activeStudents': 0,
          'newAdmissions': 0,
        },
        'attendanceSummary': {
          'presentToday': 0,
          'absentToday': 0,
          'lateToday': 0,
          'attendancePercent': 0.0,
        },
        'academicSummary': {
          'classAverage': 0,
          'topPerformingStudents': <String>[],
          'studentsAtRisk': <String>[],
          'missingMarks': 0,
        },
        'notifications': <Map<String, String>>[],
        'welfareAlerts': 0,
      };

  Future<ClassTeacherAssignment?> getAssignmentForTenant(TenantContext tenant) =>
      _resolveAssignment(tenant);

  Future<ClassTeacherAssignment?> getAssignment(String userId) => _classTeacherRepo.getAssignment(userId);

  Future<List<StudentRegistration>> classStudents(
    String schoolId,
    String className,
    String streamName,
  ) async {
    final summaries = await _studentRepo.listStudents(schoolId: schoolId);
    final registrations = <StudentRegistration>[];
    for (final s in summaries) {
      final detail = await _studentRepo.getStudent(s.id);
      if (detail != null &&
          detail.schoolId == schoolId &&
          detail.className == className &&
          detail.streamName == streamName) {
        registrations.add(detail);
      }
    }
    return registrations;
  }

  Future<void> _assertStudentInClass(
    TenantContext tenant,
    String userId,
    String studentId,
  ) async {
    final assignment = await _scope.requireClassTeacher(tenant, userId);
    final student = await _studentRepo.getStudent(studentId);
    if (student == null || student.schoolId != tenant.activeSchoolId) {
      throw TenantAccessDenied('Student not found in active school');
    }
    _scope.assertStudentInClass(assignment, student);
  }

  Future<Map<String, dynamic>> dashboardOverview(TenantContext tenant) async {
    final assignment = await _resolveAssignment(tenant);
    if (assignment == null) return _emptyDashboard();
    final students = await classStudents(
      tenant.activeSchoolId,
      assignment.className,
      assignment.streamName,
    );
    final male = students.where((s) => s.gender.toUpperCase() == 'MALE').length;
    final female = students.where((s) => s.gender.toUpperCase() == 'FEMALE').length;
    final active = students.where((s) => s.studentStatus == 'ACTIVE').length;
    final newAdmissions = students.where((s) => s.academicApprovalStatus == 'PENDING').length;

    final attendance = await _attendanceRead.todayMarks(assignment.className);
    var present = 0, absent = 0, late = 0;
    for (final s in students) {
      final mark = attendance[s.id] ?? 'PRESENT';
      if (mark == 'ABSENT' || mark == 'SICK') {
        absent++;
      } else if (mark == 'LATE') {
        late++;
      } else {
        present++;
      }
    }
    final total = students.isEmpty ? 1 : students.length;
    final attendancePct = ((present / total) * 100).toStringAsFixed(1);

    final remarks = await _classTeacherRepo.listRemarks(assignment.className, assignment.streamName);
    final pendingRemarks = remarks.where((r) => r.status == 'PENDING' || r.remark.isEmpty).length;
    final discipline = await _classTeacherRepo.listDiscipline(assignment.className, assignment.streamName);
    final welfare = await _classTeacherRepo.listWelfare(assignment.className, assignment.streamName);

    final academicSummary = await _buildAcademicSummary(
      schoolId: tenant.activeSchoolId,
      className: assignment.className,
      streamName: assignment.streamName,
      students: students,
    );

    final notifications = <Map<String, String>>[];
    if (pendingRemarks > 0) {
      notifications.add({
        'title': '$pendingRemarks report card remarks pending',
        'type': 'REMARKS',
        'priority': 'HIGH',
      });
    }
    if (discipline.isNotEmpty) {
      notifications.add({
        'title': '${discipline.length} discipline case(s) this term',
        'type': 'DISCIPLINE',
        'priority': 'MEDIUM',
      });
    }

    return {
      'assignment': assignment.toJson(),
      'classSummary': {
        'totalStudents': students.length,
        'maleStudents': male,
        'femaleStudents': female,
        'activeStudents': active,
        'newAdmissions': newAdmissions,
      },
      'attendanceSummary': {
        'presentToday': present,
        'absentToday': absent,
        'lateToday': late,
        'attendancePercent': double.parse(attendancePct),
      },
      'academicSummary': academicSummary,
      'notifications': notifications,
      'welfareAlerts': welfare.where((w) => w.status == 'OPEN').length,
    };
  }

  Future<List<ClassDisciplineRecord>> listDiscipline(TenantContext tenant) async {
    final a = await _resolveAssignment(tenant);
    if (a == null) return [];
    return _classTeacherRepo.listDiscipline(a.className, a.streamName);
  }

  Future<ClassDisciplineRecord> createDiscipline(TenantContext tenant, Map<String, dynamic> body) async {
    final studentId = body['studentId'] as String?;
    if (studentId != null && studentId.isNotEmpty) {
      await _assertStudentInClass(tenant, tenant.userId, studentId);
    }
    final id = body['id'] as String? ?? 'disc-${DateTime.now().millisecondsSinceEpoch}';
    final saved = await _classTeacherRepo.saveDiscipline(ClassDisciplineRecord.fromJson({...body, 'id': id}));
    if (_discipline != null && body['forwardToDisciplineOffice'] != false) {
      await _discipline!.submitStaffReport(
        schoolId: tenant.activeSchoolId,
        reporterUserId: tenant.userId,
        reporterName: '${body['reporterName'] ?? 'Class Teacher'}',
        reporterRole: tenant.activeRole.name,
        body: {
          ...body,
          'studentId': saved.studentId,
          'studentName': saved.studentName,
          'incidentCategory': saved.incidentType,
          'incidentDescription': '${saved.description}${saved.actionTaken.isNotEmpty ? ' (Action: ${saved.actionTaken})' : ''}',
        },
      );
    }
    return saved;
  }

  Future<List<ReportCardRemark>> listRemarks(TenantContext tenant) async {
    final a = await _resolveAssignment(tenant);
    if (a == null) return [];
    return _classTeacherRepo.listRemarks(a.className, a.streamName);
  }

  Future<ReportCardRemark> saveRemark(TenantContext tenant, Map<String, dynamic> body) async {
    final studentId = body['studentId'] as String?;
    if (studentId != null && studentId.isNotEmpty) {
      await _assertStudentInClass(tenant, tenant.userId, studentId);
    }
    final id = body['id'] as String? ?? 'rmk-${DateTime.now().millisecondsSinceEpoch}';
    final remark = ReportCardRemark.fromJson({...body, 'id': id, 'status': body['status'] ?? 'DRAFT'});
    return _classTeacherRepo.saveRemark(remark);
  }

  Future<ReportCardRemark> submitRemarksForApproval(TenantContext tenant) async {
    final remarks = await listRemarks(tenant);
    ReportCardRemark? last;
    for (final r in remarks) {
      if (r.remark.isNotEmpty) {
        last = await _classTeacherRepo.saveRemark(r.copyWith(status: 'SUBMITTED'));
      }
    }
    if (last == null) throw StateError('Add remarks before submitting');
    return last;
  }

  Future<ClassTeacherAssignment> classAssignment(TenantContext tenant) =>
      _scope.requireClassTeacher(tenant, tenant.userId);

  Future<List<PromotionRecommendation>> listPromotionRecommendations(TenantContext tenant) async {
    final a = await _resolveAssignment(tenant);
    if (a == null) return [];
    return _classTeacherRepo.listPromotions(a.className, a.streamName);
  }

  Future<PromotionRecommendation> createPromotionRecommendation(
    TenantContext tenant,
    Map<String, dynamic> body,
  ) async {
    final studentId = body['studentId'] as String?;
    if (studentId != null && studentId.isNotEmpty) {
      await _assertStudentInClass(tenant, tenant.userId, studentId);
    }
    final id = body['id'] as String? ?? 'pr-${DateTime.now().millisecondsSinceEpoch}';
    return _classTeacherRepo.savePromotion(PromotionRecommendation.fromJson({
      ...body,
      'id': id,
      'status': 'SUBMITTED',
    }));
  }

  Future<List<ParentNotice>> listNotices(TenantContext tenant) async {
    final a = await _resolveAssignment(tenant);
    if (a == null) return [];
    return _classTeacherRepo.listNotices(a.className, a.streamName);
  }

  Future<ParentNotice> sendNotice(TenantContext tenant, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'pn-${DateTime.now().millisecondsSinceEpoch}';
    return _classTeacherRepo.saveNotice(ParentNotice.fromJson({
      ...body,
      'id': id,
      'status': 'SENT',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    }));
  }

  Future<List<WelfareCase>> listWelfare(TenantContext tenant) async {
    final a = await _resolveAssignment(tenant);
    if (a == null) return [];
    return _classTeacherRepo.listWelfare(a.className, a.streamName);
  }

  Future<WelfareCase> createWelfareCase(TenantContext tenant, Map<String, dynamic> body) async {
    final studentId = body['studentId'] as String?;
    if (studentId != null && studentId.isNotEmpty) {
      await _assertStudentInClass(tenant, tenant.userId, studentId);
    }
    final id = body['id'] as String? ?? 'wlf-${DateTime.now().millisecondsSinceEpoch}';
    return _classTeacherRepo.saveWelfare(WelfareCase.fromJson({...body, 'id': id, 'status': 'OPEN'}));
  }

  Future<Map<String, String>> todayAttendance(TenantContext tenant) async {
    final a = await _scope.requireClassTeacher(tenant, tenant.userId);
    return _classTeacherRepo.getTodayAttendance(a.className, a.streamName);
  }

  Future<void> saveAttendance(TenantContext tenant, Map<String, dynamic> body) async {
    final a = await _scope.requireClassTeacher(tenant, tenant.userId);
    final marks = Map<String, String>.from(body['marks'] as Map? ?? {});
    final allowedIds = (await classStudents(tenant.activeSchoolId, a.className, a.streamName))
        .map((s) => s.id)
        .toSet();
    for (final id in marks.keys) {
      if (!allowedIds.contains(id)) {
        throw TenantAccessDenied('Cannot mark attendance for student outside assigned class');
      }
    }
    await _attendanceWrite.recordDaily(
      className: a.className,
      marks: marks,
      markedByUserId: tenant.userId,
      source: 'CLASS_TEACHER',
    );
  }

  Future<Map<String, dynamic>> classAnalytics(TenantContext tenant) async {
    final assignment = await _resolveAssignment(tenant);
    if (assignment == null) {
      return {
        'needsAssignment': true,
        'classLabel': '',
        'classAverage': 0,
        'subjectPerformance': <Map<String, dynamic>>[],
        'attendanceTrend': <int>[],
        'disciplineCases': 0,
        'studentCount': 0,
      };
    }
    final students = await classStudents(
      tenant.activeSchoolId,
      assignment.className,
      assignment.streamName,
    );
    final academicSummary = await _buildAcademicSummary(
      schoolId: tenant.activeSchoolId,
      className: assignment.className,
      streamName: assignment.streamName,
      students: students,
    );
    final trend = await _attendanceTrend(assignment.className, assignment.streamName);
    return {
      'classLabel': '${assignment.className} ${assignment.streamName}',
      'classAverage': academicSummary['classAverage'] ?? 0,
      'subjectPerformance': academicSummary['subjectPerformance'] ?? <Map<String, dynamic>>[],
      'attendanceTrend': trend,
      'disciplineCases': (await listDiscipline(tenant)).length,
      'studentCount': students.length,
    };
  }

  Future<Map<String, dynamic>> _buildAcademicSummary({
    required String schoolId,
    required String className,
    required String streamName,
    required List<StudentRegistration> students,
  }) async {
    final factory = _academicRepoFactory;
    if (factory == null || students.isEmpty) {
      return {
        'classAverage': 0,
        'topPerformingStudents': <String>[],
        'studentsAtRisk': <String>[],
        'missingMarks': 0,
        'subjectPerformance': <Map<String, dynamic>>[],
      };
    }
    final repo = factory(schoolId);
    final bundles = await repo.listResultBundles(className: className);
    final classResults = bundles
        .where((b) => b.streamName.isEmpty || b.streamName == streamName)
        .expand((b) => b.results)
        .toList();
    final classAverage = classResults.isEmpty
        ? 0.0
        : classResults.map((r) => r.average).reduce((a, b) => a + b) / classResults.length;
    final sorted = List.from(classResults)..sort((a, b) => b.average.compareTo(a.average));
    final top = sorted.take(3).map((r) => r.studentName).toList();
    final atRisk = sorted.where((r) => r.average < 50).take(5).map((r) => r.studentName).toList();

    final sheets = await repo.listMarkSheets();
    final pending = sheets
        .where((s) => s.className == className && s.streamName == streamName && s.status == MarkSheetStatus.draft)
        .length;

    final subjectStats = <String, ({double total, int count})>{};
    for (final sheet in sheets.where((s) => s.className == className && s.streamName == streamName)) {
      for (final entry in sheet.entries) {
        if (entry.score == null) continue;
        final current = subjectStats[sheet.subject];
        if (current == null) {
          subjectStats[sheet.subject] = (total: entry.score!, count: 1);
        } else {
          subjectStats[sheet.subject] = (total: current.total + entry.score!, count: current.count + 1);
        }
      }
    }
    final subjectPerformance = subjectStats.entries
        .map((e) => {
              'subject': e.key,
              'average': double.parse((e.value.total / e.value.count).toStringAsFixed(1)),
            })
        .toList();

    return {
      'classAverage': double.parse(classAverage.toStringAsFixed(1)),
      'topPerformingStudents': top,
      'studentsAtRisk': atRisk,
      'missingMarks': pending,
      'subjectPerformance': subjectPerformance,
    };
  }

  Future<List<int>> _attendanceTrend(String className, String streamName) async {
    final history = await _attendanceRecords.listClassHistory(
      className: className,
      limit: 30,
    );
    if (history.isEmpty) return [];
    final byDate = <String, List<String>>{};
    for (final row in history) {
      final date = row['date'] as String? ?? '';
      if (date.isEmpty) continue;
      byDate.putIfAbsent(date, () => []).add((row['status'] as String? ?? row['mark'] as String? ?? 'PRESENT').toUpperCase());
    }
    final dates = byDate.keys.toList()..sort();
    final last7 = dates.length > 7 ? dates.sublist(dates.length - 7) : dates;
    return last7.map((date) {
      final marks = byDate[date] ?? [];
      if (marks.isEmpty) return 0;
      final present = marks.where((m) => m == 'PRESENT' || m == 'LATE').length;
      return ((present / marks.length) * 100).round();
    }).toList();
  }
}
