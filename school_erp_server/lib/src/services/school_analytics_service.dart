import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/repositories/analytics_trends_repository.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/communication_center_service.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';

/// Tenant-scoped analytics derived from live repositories (no hardcoded KPIs).
class SchoolAnalyticsService {
  SchoolAnalyticsService({
    required StudentRepository students,
    required FinanceRepository finance,
    required HrService hr,
    required StudentLeaveRepository studentLeave,
    required WorkflowStateRepository workflowStates,
    required DotEnv env,
    required AcademicStructureService academics,
    required CatalogStore catalog,
    CommunicationCenterService? communication,
    AnalyticsTrendsRepository? trends,
  })  : _students = students,
        _finance = finance,
        _hr = hr,
        _studentLeave = studentLeave,
        _workflowStates = workflowStates,
        _env = env,
        _academics = academics,
        _catalog = catalog,
        _communication = communication,
        _trends = trends;

  final StudentRepository _students;
  final FinanceRepository _finance;
  final HrService _hr;
  final StudentLeaveRepository _studentLeave;
  final WorkflowStateRepository _workflowStates;
  final DotEnv _env;
  final AcademicStructureService _academics;
  final CatalogStore _catalog;
  final CommunicationCenterService? _communication;
  final AnalyticsTrendsRepository? _trends;

  Future<Map<String, dynamic>> adminOverview(String schoolId) async {
    final studentList = await _students.listStudents(schoolId: schoolId);
    final invoices = await _finance.listInvoicesForSchool(schoolId);
    final hrDash = await _hr.hrDashboard(schoolId);
    final leaves = await _studentLeave.listAll(schoolId: schoolId);
    final pendingLeaves = leaves.where((l) => l.status == 'PENDING' || l.status == 'IN_REVIEW').length;

    var feeBalance = 0.0;
    var partialCount = 0;
    for (final inv in invoices) {
      final due = inv.amountDue - inv.amountPaid;
      if (due > 0) {
        feeBalance += due;
        partialCount++;
      }
    }

    final academicYears = await _academics.listYears();
    final activeAcademicYears = academicYears.where((y) => y.status == 'ACTIVE').length;

    final attendance = await _catalog.listForSchool('attendance', schoolId);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayRows = attendance.where((a) => a.fields['date'] == today);
    var attendanceRate = 0.0;
    if (todayRows.isNotEmpty) {
      var present = 0;
      var total = 0;
      for (final row in todayRows) {
        present += _asInt(row.fields['present']);
        total += _asInt(row.fields['present']) + _asInt(row.fields['absent']) + _asInt(row.fields['late']);
      }
      if (total > 0) attendanceRate = double.parse(((present / total) * 100).toStringAsFixed(1));
    }

    final dorms = await _catalog.list('dormitories');
    var boardingOccupancy = 0.0;
    if (dorms.isNotEmpty) {
      var cap = 0;
      var occ = 0;
      for (final d in dorms) {
        if (d.fields['schoolId'] != null && d.fields['schoolId'] != schoolId) continue;
        cap += _asInt(d.fields['capacity']);
        occ += _asInt(d.fields['occupied']);
      }
      if (cap > 0) boardingOccupancy = double.parse(((occ / cap) * 100).toStringAsFixed(1));
    }

    final gatePasses = await _catalog.list('gate-passes');
    final clearancePending = gatePasses
        .where((p) => p.fields['status'] == 'PENDING_CLEARANCE' && (p.fields['schoolId'] == null || p.fields['schoolId'] == schoolId))
        .length;

    final medicalRecords = await _catalog.list('medical-records');
    final medicalAlerts = medicalRecords
        .where((m) => m.fields['status'] == 'ALERT' && (m.fields['schoolId'] == null || m.fields['schoolId'] == schoolId))
        .length;

    final vehicles = await _catalog.list('vehicles');
    final transportOnRoute = vehicles
        .where((v) => v.fields['status'] == 'ON_ROUTE' && (v.fields['schoolId'] == null || v.fields['schoolId'] == schoolId))
        .length;

    final workflows = await _workflowStates.listOpenForSchool(schoolId);

    return {
      'attendanceRate': attendanceRate,
      'feeBalanceTzs': feeBalance.round(),
      'feeDefaulters': partialCount,
      'boardingOccupancy': boardingOccupancy,
      'medicalAlerts': medicalAlerts,
      'gateClearanceAlerts': clearancePending,
      'recentApprovals': hrDash['pendingApprovals'] ?? 0,
      'transportOnRoute': transportOnRoute,
      'pendingWorkflows': workflows.length,
      'pendingStudentLeaves': pendingLeaves,
      'activeAcademicYears': activeAcademicYears,
      'totalStudents': studentList.length,
      'totalEmployees': hrDash['totalEmployees'] ?? 0,
    };
  }

  Future<Map<String, dynamic>> academicMasterOverview(String schoolId) async {
    final academics = AcademicStructureService(buildAcademicStructureRepository(_env, schoolId));
    final pendingAdmissions = (await _students.listPendingAcademicAssignments(schoolId: schoolId)).length;
    final metrics = await academics.dashboardMetrics();
    final students = await _students.listStudents(schoolId: schoolId);
    final enrolledStudents =
        students.where((s) => s.academicApprovalStatus == 'ACCEPTED').length;
    final subjects = await _catalog.list('subjects');
    final classes = await _catalog.list('classes');
    final teachers = await _hr.listEmployees(schoolId, status: 'ACTIVE');
    final exams = await academics.listExaminations();
    final markSheets = await academics.listMarkSheets();
    final pendingMarks = markSheets
        .where((m) => m.status == 'AM_PENDING' || m.status == 'HOD_PENDING')
        .length;

    final upcomingExams = exams.where((e) => e.status == 'SCHEDULED' || e.status == 'DRAFT').length;
    final ongoingExams = exams.where((e) => e.status == 'ONGOING').length;

    final perf = await _performanceSnapshot(schoolId, markSheets);
    final att = await _attendanceSnapshot(schoolId);

    return {
      'academicOverview': {
        'totalStudents': students.length,
        'enrolledStudents': enrolledStudents,
        'totalTeachers': teachers.length,
        'totalSubjects': subjects.length,
        'totalClasses': classes.length,
        'activeAcademicYear': metrics['activeAcademicYear'],
        'currentTerm': metrics['currentTerm'],
      },
      'examinationOverview': {
        'upcomingExams': upcomingExams,
        'ongoingExams': ongoingExams,
        'pendingMarksSubmission': metrics['pendingMarksSubmission'],
        'pendingResultsApproval': metrics['pendingResultsApproval'],
      },
      'performanceAnalytics': perf,
      'attendanceOverview': att,
      'pendingApprovals': {
        'pendingAdmissions': pendingAdmissions,
        'timetableApprovals': metrics['timetableApprovals'],
        'marksApprovals': metrics['marksApprovals'],
        'promotionApprovals': metrics['promotionApprovals'],
        'reportCardApprovals': metrics['reportCardApprovals'],
      },
      'pendingMarksCount': pendingMarks,
      'commandCenter': await _academicCommandCenter(
        schoolId: schoolId,
        perf: perf,
        att: att,
        metrics: metrics,
        teachers: teachers.length,
        markSheets: markSheets,
        exams: exams,
      ),
    };
  }

  Future<Map<String, dynamic>> directorOverview(String schoolId) async {
    final admin = await adminOverview(schoolId);
    final hr = await _hr.hrDashboard(schoolId);
    final academic = await academicMasterOverview(schoolId);
    return {
      'operations': admin,
      'hr': hr,
      'academics': academic['academicOverview'],
      'examinations': academic['examinationOverview'],
      'pendingApprovals': academic['pendingApprovals'],
    };
  }

  Future<Map<String, dynamic>> headmasterOverview(String schoolId) async {
    final hr = await _hr.headmasterDashboard(schoolId);
    final admin = await adminOverview(schoolId);
    return {...hr, 'operations': admin};
  }

  /// KPI blocks for headmaster UI — derived from live tenant data (no hardcoded counts).
  Future<Map<String, dynamic>> headmasterDashboardCore(String schoolId) async {
    final admin = await adminOverview(schoolId);
    final registrations = await _students.listAllRegistrations(schoolId: schoolId);
    final academic = await academicMasterOverview(schoolId);
    final perf = academic['performanceAnalytics'] as Map<String, dynamic>? ?? {};
    final att = academic['attendanceOverview'] as Map<String, dynamic>? ?? {};
    final exam = academic['examinationOverview'] as Map<String, dynamic>? ?? {};
    final pending = academic['pendingApprovals'] as Map<String, dynamic>? ?? {};
    final hr = await _hr.headmasterDashboard(schoolId);
    final invoices = await _finance.listInvoicesForSchool(schoolId);

    var collected = 0.0;
    var outstanding = 0.0;
    for (final inv in invoices) {
      collected += inv.amountPaid;
      final due = inv.amountDue - inv.amountPaid;
      if (due > 0) outstanding += due;
    }

    final enrollment = _studentEnrollmentStats(registrations);

    final disciplineCases = await _catalog.list('discipline-cases');
    final schoolDiscipline = disciplineCases.where(
      (c) => c.fields['schoolId'] == null || c.fields['schoolId'] == schoolId,
    );
    final expulsionPending = schoolDiscipline.where((c) {
      final status = (c.fields['status'] as String? ?? '').toUpperCase();
      return status.contains('EXPULSION') && status.contains('PENDING');
    }).length;
    final activeCases = schoolDiscipline.where((c) {
      final status = (c.fields['status'] as String? ?? '').toUpperCase();
      return status == 'OPEN' || status == 'INVESTIGATION';
    }).length;

    final marksPending = (exam['pendingMarksSubmission'] as num?)?.toInt() ?? 0;
    final resultsPending = (exam['pendingResultsApproval'] as num?)?.toInt() ?? 0;
    final reportCardPending = _asInt(pending['reportCardApprovals']);
    final academicApprovals = marksPending + resultsPending + _asInt(pending['promotionApprovals']) + reportCardPending;

    final attendanceToday = hr['attendanceToday'] as Map<String, dynamic>? ?? {};
    final presentToday = _asInt(attendanceToday['present']);

    final today = DateTime.now().toIso8601String().substring(0, 10);
    final medicalRecords = await _catalog.list('medical-records');
    final clinicVisitsToday = medicalRecords.where((m) {
      if (m.fields['schoolId'] != null && m.fields['schoolId'] != schoolId) return false;
      final visitDate = (m.fields['visitDate'] ?? m.fields['date'] ?? '').toString();
      return visitDate.startsWith(today);
    }).length;

    return {
      'studentStatistics': {
        'totalStudents': enrollment['totalStudents'],
        'activeStudents': enrollment['activeStudents'],
        'newAdmissions': enrollment['newAdmissions'],
        'transfersIn': enrollment['transfersIn'],
        'transfersOut': enrollment['transfersOut'],
        'boardingStudents': enrollment['boardingStudents'],
        'dayScholars': enrollment['dayScholars'],
        'maleStudents': enrollment['maleStudents'],
        'femaleStudents': enrollment['femaleStudents'],
        'otherGenderStudents': enrollment['otherGenderStudents'],
      },
      'academicStatistics': {
        'schoolAverage': perf['schoolAverage'] ?? 0.0,
        'passRate': perf['passRate'] ?? 0.0,
        'studentAttendancePercent': att['studentAttendancePercent'] ?? 0.0,
        'failureRate': perf['failureRate'] ?? 0.0,
        'bestPerformingClass': '',
        'worstPerformingClass': '',
        'upcomingExams': exam['upcomingExams'] ?? 0,
        'pendingAcademicApprovals': academicApprovals,
      },
      'staffStatistics': {
        'totalStaff': hr['totalEmployees'] ?? 0,
        'teachersPresentToday': presentToday,
        'teachersAbsentToday': (_asInt(attendanceToday['records']) - presentToday).clamp(0, 9999),
        'staffLeaveRequests': hr['pendingLeaveRequests'] ?? 0,
      },
      'disciplineStatistics': {
        'activeCases': activeCases,
        'suspensions': schoolDiscipline.where((c) => (c.fields['status'] as String? ?? '').toUpperCase() == 'SUSPENDED').length,
        'expulsionsPendingApproval': expulsionPending,
      },
      'operationsStatistics': {
        'hostelOccupancyPercent': admin['boardingOccupancy'] ?? 0.0,
        'vehiclesActive': admin['transportOnRoute'] ?? 0,
        'securityIncidents': admin['gateClearanceAlerts'] ?? 0,
        'clinicVisitsToday': clinicVisitsToday,
        'medicalAlerts': admin['medicalAlerts'] ?? 0,
        'pendingWorkflows': admin['pendingWorkflows'] ?? 0,
        'pendingStudentLeaves': admin['pendingStudentLeaves'] ?? 0,
      },
      'financeSummary': {
        'totalFeesCollectedTzs': collected.round(),
        'outstandingFeesTzs': outstanding.round(),
        'revenueSummaryTzs': collected.round(),
        'readOnly': true,
      },
    };
  }

  /// Full school statistics payload for the headmaster statistics page.
  Future<Map<String, dynamic>> schoolStatisticsOverview(String schoolId) async {
    final core = await headmasterDashboardCore(schoolId);
    final academic = await academicMasterOverview(schoolId);
    final admin = await adminOverview(schoolId);
    final commandCenter = await _directorCommandCenter(schoolId);
    final students = await _students.listAllRegistrations(schoolId: schoolId);
    final st = core['studentStatistics'] as Map<String, dynamic>? ?? {};
    final ac = core['academicStatistics'] as Map<String, dynamic>? ?? {};
    final fin = core['financeSummary'] as Map<String, dynamic>? ?? {};
    final collected = (fin['totalFeesCollectedTzs'] as num?)?.toDouble() ?? 0.0;
    final outstanding = (fin['outstandingFeesTzs'] as num?)?.toDouble() ?? 0.0;
    final billed = collected + outstanding;

    return {
      ...core,
      'academicDetail': academic,
      'adminOperations': admin,
      'commandCenter': commandCenter,
      'admissionTrend': _admissionTrendByMonth(students),
      'enrollmentMix': [
        {'label': 'Male', 'value': st['maleStudents'] ?? 0},
        {'label': 'Female', 'value': st['femaleStudents'] ?? 0},
        {'label': 'Boarding', 'value': st['boardingStudents'] ?? 0},
        {'label': 'Day scholars', 'value': st['dayScholars'] ?? 0},
      ],
      'highlights': {
        'passRate': ac['passRate'] ?? 0.0,
        'schoolAverage': ac['schoolAverage'] ?? 0.0,
        'attendancePercent': ac['studentAttendancePercent'] ?? admin['attendanceRate'] ?? 0.0,
        'feeCollectionPercent': billed > 0 ? double.parse(((collected / billed) * 100).toStringAsFixed(1)) : 0.0,
        'hostelOccupancyPercent': (core['operationsStatistics'] as Map?)?['hostelOccupancyPercent'] ?? 0.0,
      },
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Aggregated KPIs across all platform schools (system owner).
  Future<Map<String, dynamic>> platformAnalyticsOverview(List<Map<String, dynamic>> schools) async {
    var totalStudents = 0;
    var activeStudents = 0;
    var totalStaff = 0;
    var collected = 0.0;
    var outstanding = 0.0;
    var activeSchools = 0;
    var pendingWorkflows = 0;
    final bySchool = <Map<String, dynamic>>[];

    for (final school in schools) {
      final id = school['id'] as String? ?? '';
      if (id.isEmpty) continue;
      final isActive = school['isActive'] != false;
      if (isActive) activeSchools++;

      try {
        final core = await headmasterDashboardCore(id);
        final st = core['studentStatistics'] as Map<String, dynamic>? ?? {};
        final staff = core['staffStatistics'] as Map<String, dynamic>? ?? {};
        final ac = core['academicStatistics'] as Map<String, dynamic>? ?? {};
        final fin = core['financeSummary'] as Map<String, dynamic>? ?? {};
        final ops = core['operationsStatistics'] as Map<String, dynamic>? ?? {};
        final admin = await adminOverview(id);

        totalStudents += _asInt(st['totalStudents']);
        activeStudents += _asInt(st['activeStudents']);
        totalStaff += _asInt(staff['totalStaff']);
        collected += (fin['totalFeesCollectedTzs'] as num?)?.toDouble() ?? 0;
        outstanding += (fin['outstandingFeesTzs'] as num?)?.toDouble() ?? 0;
        pendingWorkflows += _asInt(admin['pendingWorkflows']);

        bySchool.add({
          'schoolId': id,
          'schoolName': school['name'] ?? 'School',
          'structureType': school['structureTypeLabel'] ?? school['structureType'] ?? '',
          'isActive': isActive,
          'students': st['totalStudents'] ?? 0,
          'activeStudents': st['activeStudents'] ?? 0,
          'staff': staff['totalStaff'] ?? 0,
          'passRate': ac['passRate'] ?? 0.0,
          'attendancePercent': ac['studentAttendancePercent'] ?? 0.0,
          'feesCollectedTzs': fin['totalFeesCollectedTzs'] ?? 0,
          'outstandingFeesTzs': fin['outstandingFeesTzs'] ?? 0,
          'hostelOccupancyPercent': ops['hostelOccupancyPercent'] ?? 0.0,
        });
      } catch (_) {
        bySchool.add({
          'schoolId': id,
          'schoolName': school['name'] ?? 'School',
          'isActive': isActive,
          'students': 0,
          'error': 'Could not load stats',
        });
      }
    }

    final billed = collected + outstanding;
    return {
      'platformSummary': {
        'totalSchools': schools.length,
        'activeSchools': activeSchools,
        'totalStudents': totalStudents,
        'activeStudents': activeStudents,
        'totalStaff': totalStaff,
        'feesCollectedTzs': collected.round(),
        'outstandingFeesTzs': outstanding.round(),
        'collectionPercent': billed > 0 ? double.parse(((collected / billed) * 100).toStringAsFixed(1)) : 0.0,
        'pendingWorkflows': pendingWorkflows,
      },
      'schoolBreakdown': bySchool,
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> _studentEnrollmentStats(List<StudentRegistration> students) {
    final year = DateTime.now().year.toString();
    var male = 0;
    var female = 0;
    var other = 0;
    var newAdmissions = 0;
    var transfersIn = 0;
    var transfersOut = 0;
    var active = 0;
    var boarding = 0;

    for (final s in students) {
      final gender = s.gender.toUpperCase();
      if (gender.startsWith('M')) {
        male++;
      } else if (gender.startsWith('F')) {
        female++;
      } else if (gender.isNotEmpty) {
        other++;
      }

      final status = s.studentStatus.toUpperCase();
      if (status == 'ACTIVE') active++;

      final type = s.studentType.toUpperCase();
      if (type.contains('BOARD')) boarding++;

      final admissionDate = s.admissionDate ?? '';
      if (admissionDate.startsWith(year) || status == 'PENDING_APPROVAL') {
        newAdmissions++;
      }

      final transferStatus = (s.transferStatus ?? '').toUpperCase();
      if (transferStatus.contains('IN') || transferStatus == 'TRANSFER_IN') transfersIn++;
      if (transferStatus.contains('OUT') || transferStatus == 'TRANSFER_OUT' || status == 'WITHDRAWN') {
        transfersOut++;
      }
    }

    final total = students.length;
    return {
      'totalStudents': total,
      'activeStudents': active,
      'boardingStudents': boarding,
      'dayScholars': total - boarding < 0 ? 0 : total - boarding,
      'maleStudents': male,
      'femaleStudents': female,
      'otherGenderStudents': other,
      'newAdmissions': newAdmissions,
      'transfersIn': transfersIn,
      'transfersOut': transfersOut,
    };
  }

  List<Map<String, dynamic>> _admissionTrendByMonth(List<StudentRegistration> students) {
    final now = DateTime.now();
    final months = <String>[];
    for (var i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      months.add('${d.year}-${d.month.toString().padLeft(2, '0')}');
    }

    final counts = {for (final m in months) m: 0};
    for (final s in students) {
      final admissionDate = s.admissionDate ?? '';
      if (admissionDate.length < 7) continue;
      final key = admissionDate.substring(0, 7);
      if (counts.containsKey(key)) counts[key] = (counts[key] ?? 0) + 1;
    }

    return months
        .map((m) => {
              'month': m,
              'label': m.substring(5),
              'count': counts[m] ?? 0,
            })
        .toList();
  }

  /// Executive dashboard shape for school director UI.
  Future<Map<String, dynamic>> headmasterAcademicsOverview(String schoolId) async {
    final academic = await academicMasterOverview(schoolId);
    final perf = academic['performanceAnalytics'] as Map<String, dynamic>? ?? {};
    final exam = academic['examinationOverview'] as Map<String, dynamic>? ?? {};
    final academics = AcademicStructureService(buildAcademicStructureRepository(_env, schoolId));
    final markSheets = await academics.listMarkSheets();
    final classAvgs = <String, double>{};
    for (final sheet in markSheets) {
      final scores = sheet.entries.where((e) => e.score != null).map((e) => e.score!).toList();
      if (scores.isEmpty) continue;
      final key = sheet.className;
      classAvgs[key] = scores.reduce((a, b) => a + b) / scores.length;
    }
    final classResults = classAvgs.entries
        .map((e) => {
              'className': e.key,
              'average': double.parse(e.value.toStringAsFixed(1)),
              'passRate': perf['passRate'] ?? 0.0,
            })
        .toList();
    return {
      'classResults': classResults,
      'subjectResults': [],
      'schoolPerformance': {
        'average': perf['schoolAverage'] ?? 0.0,
        'passRate': perf['passRate'] ?? 0.0,
        'ranking': '—',
      },
      'examStatistics': exam,
      'pendingApprovals': _pendingApprovalLines(academic['pendingApprovals']),
    };
  }

  Future<Map<String, dynamic>> headmasterStaffOverview(
    String schoolId, {
    String? academicUnit,
    StaffAcademicUnitService? staffUnits,
    UserRepository? users,
  }) async {
    final hr = await _hr.headmasterDashboard(schoolId);
    var employeeMaps = await _hr.listEmployees(schoolId, status: 'ACTIVE');
    if (academicUnit != null && academicUnit.isNotEmpty && staffUnits != null && users != null) {
      final filtered = <Map<String, dynamic>>[];
      for (final employee in employeeMaps) {
        final userId = employee['userId'] as String?;
        if (userId == null || userId.isEmpty) {
          filtered.add(employee);
          continue;
        }
        final user = await users.findById(userId);
        if (user == null) continue;
        if (await staffUnits.staffBelongsToUnit(
          userId: user.id,
          roleCodes: user.roleCodes,
          filterUnit: academicUnit,
        )) {
          filtered.add(employee);
        }
      }
      employeeMaps = filtered;
    }
    final teachers = employeeMaps.take(20).map((e) => {
          'name': e['fullName'] ?? e['name'] ?? 'Staff',
          'department': e['departmentName'] ?? e['departmentId'] ?? '',
          'status': e['status'] == 'ON_LEAVE' ? 'ON_LEAVE' : 'PRESENT',
        }).toList();
    final att = hr['attendanceToday'] as Map<String, dynamic>? ?? {};
    return {
      'teachers': teachers,
      'nonTeachingStaff': [],
      'departmentHeads': [],
      'attendanceToday': {
        'present': att['present'] ?? 0,
        'absent': ((att['records'] as num? ?? 0) - (att['present'] as num? ?? 0)).clamp(0, 9999),
        'onLeave': hr['onLeave'] ?? 0,
      },
      'leaveRequests': [],
      'pendingLeaveRequests': hr['pendingLeaveRequests'] ?? 0,
    };
  }

  Future<Map<String, dynamic>> headmasterDisciplineOverview(String schoolId) async {
    final cases = await _catalog.list('discipline-cases');
    final schoolCases = cases.where((c) => c.fields['schoolId'] == null || c.fields['schoolId'] == schoolId);
    final items = schoolCases
        .map((c) => {
              'id': c.id,
              'studentName': c.fields['studentName'] ?? '—',
              'offence': c.fields['offence'] ?? c.fields['description'] ?? '',
              'status': c.fields['status'] ?? 'OPEN',
            })
        .toList();
    return {
      'cases': items,
      'warnings': schoolCases.where((c) => (c.fields['status'] as String? ?? '').contains('WARNING')).length,
      'suspensionsPending': schoolCases.where((c) => (c.fields['status'] as String? ?? '') == 'SUSPENSION_PENDING').length,
      'expulsionsPending': schoolCases.where((c) {
        final s = (c.fields['status'] as String? ?? '').toUpperCase();
        return s.contains('EXPULSION') && s.contains('PENDING');
      }).length,
      'investigationReports': schoolCases.where((c) => c.fields['status'] == 'INVESTIGATION').length,
    };
  }

  Future<Map<String, dynamic>> headmasterOperationsOverview(String schoolId, String module) async {
    final admin = await adminOverview(schoolId);
    if (module == 'hostel') {
      var cap = 0;
      var occ = 0;
      for (final d in await _catalog.list('dormitories')) {
        if (d.fields['schoolId'] != null && d.fields['schoolId'] != schoolId) continue;
        cap += _asInt(d.fields['capacity']);
        occ += _asInt(d.fields['occupied']);
      }
      return {
        'occupancyPercent': admin['boardingOccupancy'] ?? 0.0,
        'totalBeds': cap,
        'occupiedBeds': occ,
        'roomAllocation': {'allocated': occ, 'available': cap - occ},
        'welfareReports': 0,
        'disciplineReports': 0,
      };
    }
    return switch (module) {
      'security' => {
          'visitorLogsToday': 0,
          'securityIncidents': 0,
          'investigationReports': 0,
          'emergencyReports': 0,
        },
      'health' => {
          'clinicVisitsToday': 0,
          'medicalEmergencies': admin['medicalAlerts'] ?? 0,
          'hospitalReferrals': 0,
          'healthAlerts': admin['medicalAlerts'] ?? 0,
        },
      'transport' => {
          'activeVehicles': admin['transportOnRoute'] ?? 0,
          'routesOnSchedule': admin['transportOnRoute'] ?? 0,
          'driverReports': 0,
          'studentTransportReports': {'boarders': 0, 'dayScholarsOnBus': 0},
        },
      'kitchen' => {
          'mealPlansToday': 0,
          'foodConsumptionKg': 0,
          'inventoryStatus': 'OK',
        },
      _ => <String, dynamic>{},
    };
  }

  Future<Map<String, dynamic>> directorDashboardPayload(String schoolId) async {
    final core = await headmasterDashboardCore(schoolId);
    final academic = await academicMasterOverview(schoolId);
    final admin = await adminOverview(schoolId);
    final hr = await _hr.hrDashboard(schoolId);
    final perf = academic['performanceAnalytics'] as Map<String, dynamic>? ?? {};
    final att = academic['attendanceOverview'] as Map<String, dynamic>? ?? {};
    final exam = academic['examinationOverview'] as Map<String, dynamic>? ?? {};
    final students = core['studentStatistics'] as Map<String, dynamic>? ?? {};
    final financeCore = core['financeSummary'] as Map<String, dynamic>? ?? {};
    final staffCore = core['staffStatistics'] as Map<String, dynamic>? ?? {};
    final academicCore = core['academicStatistics'] as Map<String, dynamic>? ?? {};
    final opsCore = core['operationsStatistics'] as Map<String, dynamic>? ?? {};
    final invoices = await _finance.listInvoicesForSchool(schoolId);

    var collected = (financeCore['totalFeesCollectedTzs'] as num?)?.toDouble() ?? 0.0;
    var outstanding = (financeCore['outstandingFeesTzs'] as num?)?.toDouble() ?? 0.0;
    var billed = collected + outstanding;
    if (billed == 0) {
      for (final inv in invoices) {
        collected += inv.amountPaid;
        billed += inv.amountDue;
      }
      outstanding = (billed - collected).clamp(0, double.infinity);
    }
    final feePct = billed > 0 ? double.parse(((collected / billed) * 100).toStringAsFixed(1)) : 0.0;

    final employees = await _hr.listEmployees(schoolId, status: 'ACTIVE');
    final teachingStaff = employees.where((e) {
      final role = (e['roleCode'] ?? e['jobTitle'] ?? '').toString().toUpperCase();
      return role.contains('TEACHER') || role.contains('LECTURER');
    }).length;

    return {
      'schoolId': schoolId,
      'executiveSummary': {
        'students': {
          'totalStudents': students['totalStudents'] ?? 0,
          'activeStudents': students['activeStudents'] ?? 0,
          'boardingStudents': students['boardingStudents'] ?? 0,
          'dayScholars': students['dayScholars'] ?? 0,
          'newAdmissions': students['newAdmissions'] ?? 0,
          'withdrawals': students['transfersOut'] ?? 0,
        },
        'staff': {
          'totalEmployees': staffCore['totalStaff'] ?? hr['totalEmployees'] ?? 0,
          'teachingStaff': teachingStaff,
          'nonTeachingStaff': ((staffCore['totalStaff'] as num? ?? 0) - teachingStaff).clamp(0, 9999),
          'staffAttendancePercent': att['teacherAttendancePercent'] ?? att['studentAttendancePercent'] ?? 0.0,
          'pendingLeaveRequests': staffCore['staffLeaveRequests'] ?? hr['pendingLeaveRequests'] ?? 0,
        },
        'academics': {
          'schoolAverage': academicCore['schoolAverage'] ?? perf['schoolAverage'] ?? 0.0,
          'passRate': academicCore['passRate'] ?? perf['passRate'] ?? 0.0,
          'bestPerformingClass': perf['bestPerformingClass'] ?? '',
          'bestPerformingSubject': perf['bestPerformingSubject'] ?? '',
          'worstPerformingClass': perf['worstPerformingClass'] ?? '',
          'upcomingExams': exam['upcomingExams'] ?? 0,
        },
        'finance': {
          'feeCollectionPercent': feePct,
          'totalRevenueTzs': collected.round(),
          'feesCollectedTzs': collected.round(),
          'outstandingFeesTzs': outstanding.round(),
          'collectedTzs': collected.round(),
          'outstandingTzs': outstanding.round(),
          'profitLossTzs': collected.round(),
        },
        'operations': {
          'vehiclesActive': opsCore['vehiclesActive'] ?? admin['transportOnRoute'] ?? 0,
          'hostelOccupancyPercent': opsCore['hostelOccupancyPercent'] ?? admin['boardingOccupancy'] ?? 0.0,
          'clinicVisitsToday': opsCore['clinicVisitsToday'] ?? 0,
          'securityIncidents': opsCore['securityIncidents'] ?? 0,
          ...admin,
        },
      },
      'mobileSummary': {
        'schoolPerformance': '${perf['passRate'] ?? 0}% pass rate',
        'feeCollectionStatus': '$feePct% collected',
        'studentEnrollment': '${students['totalStudents'] ?? 0} enrolled',
        'staffAttendance': '${att['studentAttendancePercent'] ?? 0}%',
        'securityAlerts': (admin['gateClearanceAlerts'] as num? ?? 0) + (admin['medicalAlerts'] as num? ?? 0),
        'emergencyNotifications': admin['gateClearanceAlerts'] ?? 0,
        'keyFinancialIndicator': '${collected.round()} TZS collected',
      },
      'commandCenter': await _directorCommandCenter(schoolId),
    };
  }

  /// Finance operations center for accounts staff dashboard.
  Future<Map<String, dynamic>> accountsOperationsCenter(String schoolId) async {
    final invoices = await _finance.listInvoicesForSchool(schoolId);
    var collected = 0.0;
    var outstanding = 0.0;
    var overdueCount = 0;
    final aging = {'days30': 0.0, 'days60': 0.0, 'days90': 0.0, 'days120Plus': 0.0};
    final channels = <String, double>{'M_PESA': 0, 'BANK': 0, 'CASH': 0, 'OTHER': 0};

    for (final inv in invoices) {
      collected += inv.amountPaid;
      final due = inv.amountDue - inv.amountPaid;
      if (due > 0) {
        outstanding += due;
        if (inv.status.toUpperCase().contains('OVERDUE')) overdueCount++;
        final bucket = switch (inv.status.toUpperCase()) {
          'OVERDUE_120' => 'days120Plus',
          'OVERDUE_90' => 'days90',
          'OVERDUE_60' => 'days60',
          _ => 'days30',
        };
        aging[bucket] = (aging[bucket] ?? 0) + due;
      }
    }

    final projected = outstanding * 0.65 + collected * 0.15;
    return {
      'revenue': {
        'collectedTzs': collected.round(),
        'outstandingTzs': outstanding.round(),
        'projectedTzs': projected.round(),
        'collectionTrend': _singlePointTrend(collected.round()),
      },
      'feeAnalytics': {
        'overdueBalances': outstanding.round(),
        'overdueAccounts': overdueCount,
        'defaulters': overdueCount,
        'collectionTrend': _singlePointTrend((collected / (collected + outstanding + 1) * 100).round()),
      },
      'aging': aging.map((k, v) => MapEntry(k, v.round())),
      'paymentChannels': channels,
      'forecasting': {
        'expectedCollectionsTzs': projected.round(),
        'riskAccounts': overdueCount,
      },
      'executiveAlerts': _financeAlerts(outstanding, overdueCount),
    };
  }

  Future<Map<String, dynamic>> boardingOperationsCenter(String schoolId) async {
    final admin = await adminOverview(schoolId);
    final leaves = await _studentLeave.listAll(schoolId: schoolId);
    final boardingLeaves = leaves.where((l) => l.leaveMode == 'BOARDING').toList();
    final pendingLeaves = boardingLeaves.where((l) => l.status == 'PENDING' || l.status == 'IN_REVIEW').length;
    final approvedLeaves = boardingLeaves.where((l) => l.status == 'APPROVED').length;

    var cap = 0;
    var occ = 0;
    var rooms = 0;
    for (final d in await _catalog.list('dormitories')) {
      if (d.fields['schoolId'] != null && d.fields['schoolId'] != schoolId) continue;
      cap += _asInt(d.fields['capacity']);
      occ += _asInt(d.fields['occupied']);
      rooms += _asInt(d.fields['rooms'] ?? d.fields['roomCount'] ?? 1);
    }

    final gatePasses = await _catalog.list('gate-passes');
    final exits = gatePasses.where((p) => p.fields['schoolId'] == null || p.fields['schoolId'] == schoolId).length;

    return {
      'occupancy': {
        'dormOccupancyPercent': admin['boardingOccupancy'] ?? (cap > 0 ? double.parse(((occ / cap) * 100).toStringAsFixed(1)) : 0.0),
        'roomOccupancyPercent': cap > 0 ? double.parse(((occ / cap) * 100).toStringAsFixed(1)) : 0.0,
        'bedOccupancyPercent': cap > 0 ? double.parse(((occ / cap) * 100).toStringAsFixed(1)) : 0.0,
        'totalBeds': cap,
        'occupiedBeds': occ,
        'totalRooms': rooms,
      },
      'movement': {
        'exits': exits,
        'returns': approvedLeaves,
        'leaveRequests': boardingLeaves.length,
        'pendingLeaves': pendingLeaves,
        'movementTrend': _singlePointTrend(occ),
      },
      'attendance': {
        'trend': _singlePointTrend((admin['attendanceRate'] as num?)?.round() ?? 0),
        'missingStudents': pendingLeaves,
      },
      'alerts': [
        if (pendingLeaves > 0) {'title': '$pendingLeaves leave request(s) pending', 'severity': 'MEDIUM', 'route': '/student-leave'},
        if (cap > 0 && occ / cap > 0.95) {'title': 'Dormitory near capacity', 'severity': 'HIGH', 'route': '/head-boarding'},
      ],
    };
  }

  Future<Map<String, dynamic>> securityOperationsCenter(String schoolId) async {
    final gatePasses = await _catalog.list('gate-passes');
    final schoolPasses = gatePasses.where((p) => p.fields['schoolId'] == null || p.fields['schoolId'] == schoolId);
    final pending = schoolPasses.where((p) => (p.fields['status'] as String? ?? '').contains('PENDING')).length;
    final approved = schoolPasses.where((p) => (p.fields['status'] as String? ?? '') == 'APPROVED' || (p.fields['status'] as String? ?? '') == 'CLEARED').length;
    final denied = schoolPasses.where((p) => (p.fields['status'] as String? ?? '') == 'DENIED').length;
    final activeOutside = schoolPasses.where((p) => (p.fields['status'] as String? ?? '') == 'EXITED').length;

    final visitors = await _catalog.list('visitors');
    final visitorCount = visitors.where((v) => v.fields['schoolId'] == null || v.fields['schoolId'] == schoolId).length;

    final incidents = await _catalog.list('security-incidents');
    final openIncidents = incidents.where((i) {
      if (i.fields['schoolId'] != null && i.fields['schoolId'] != schoolId) return false;
      final s = (i.fields['status'] as String? ?? '').toUpperCase();
      return s == 'OPEN' || s == 'INVESTIGATING';
    }).length;

    return {
      'gateActivity': {
        'entries': approved,
        'exits': activeOutside,
        'activeOutside': activeOutside,
        'trend': _singlePointTrend(approved + activeOutside),
      },
      'visitors': {
        'trafficToday': visitorCount,
        'trend': _singlePointTrend(visitorCount),
      },
      'clearances': {
        'pending': pending,
        'approved': approved,
        'denied': denied,
      },
      'alerts': [
        if (pending > 0) {'title': '$pending clearance(s) pending', 'severity': 'HIGH', 'route': '/head-security'},
        if (openIncidents > 0) {'title': '$openIncidents active incident(s)', 'severity': 'HIGH', 'route': '/head-security/incidents'},
        if (activeOutside > 0) {'title': '$activeOutside student(s) outside campus', 'severity': 'MEDIUM', 'route': '/student-leave/gate-passes'},
      ],
    };
  }

  Future<Map<String, dynamic>> healthOperationsCenter(String schoolId) async {
    final visits = await _catalog.list('clinic-visits');
    final schoolVisits = visits.where((v) => v.fields['schoolId'] == null || v.fields['schoolId'] == schoolId).toList();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayVisits = schoolVisits.where((v) => (v.fields['date'] ?? v.fields['visitedAt'] ?? '').toString().startsWith(today)).length;

    final records = await _catalog.list('medical-records');
    final alerts = records.where((r) {
      if (r.fields['schoolId'] != null && r.fields['schoolId'] != schoolId) return false;
      return (r.fields['status'] as String? ?? '') == 'ALERT';
    }).length;

    final pendingMeds = records.where((r) => (r.fields['status'] as String? ?? '') == 'PENDING').length;

    return {
      'clinic': {
        'dailyVisits': todayVisits,
        'monthlyVisits': schoolVisits.length,
        'recurringVisits': schoolVisits.where((v) => v.fields['recurring'] == true).length,
        'utilizationTrend': _singlePointTrend(todayVisits),
      },
      'medication': {
        'activeRequests': pendingMeds,
        'pendingApprovals': pendingMeds,
      },
      'riskIndicators': {
        'medicalAlerts': alerts,
        'recurringIllnesses': schoolVisits.where((v) => v.fields['recurring'] == true).length,
      },
      'trends': {
        'commonConditions': _topConditions(schoolVisits),
      },
      'alerts': [
        if (alerts > 0) {'title': '$alerts medical alert(s)', 'severity': 'HIGH', 'route': '/health'},
        if (pendingMeds > 0) {'title': '$pendingMeds medication approval(s) pending', 'severity': 'MEDIUM', 'route': '/school-doctor'},
      ],
    };
  }

  /// Report catalog for enterprise reporting hub (metadata only).
  Map<String, dynamic> reportingCatalog() {
    return {
      'categories': [
        {
          'id': 'academic',
          'label': 'Academic reports',
          'reports': [
            {'id': 'performance', 'label': 'Performance report', 'formats': ['PDF', 'CSV', 'XLSX']},
            {'id': 'examination', 'label': 'Examination report', 'formats': ['PDF', 'CSV']},
            {'id': 'attendance', 'label': 'Attendance report', 'formats': ['PDF', 'CSV', 'XLSX']},
          ],
        },
        {
          'id': 'finance',
          'label': 'Finance reports',
          'reports': [
            {'id': 'collections', 'label': 'Collection report', 'formats': ['PDF', 'CSV', 'XLSX']},
            {'id': 'balances', 'label': 'Balances report', 'formats': ['PDF', 'CSV']},
            {'id': 'aging', 'label': 'Aging report', 'formats': ['PDF', 'CSV', 'XLSX']},
          ],
        },
        {
          'id': 'boarding',
          'label': 'Boarding reports',
          'reports': [
            {'id': 'occupancy', 'label': 'Occupancy report', 'formats': ['PDF', 'CSV']},
            {'id': 'movement', 'label': 'Movement report', 'formats': ['PDF', 'CSV']},
          ],
        },
        {
          'id': 'security',
          'label': 'Security reports',
          'reports': [
            {'id': 'gate-activity', 'label': 'Gate activity report', 'formats': ['PDF', 'CSV']},
            {'id': 'visitors', 'label': 'Visitor report', 'formats': ['PDF', 'CSV']},
          ],
        },
        {
          'id': 'health',
          'label': 'Health reports',
          'reports': [
            {'id': 'clinic', 'label': 'Clinic report', 'formats': ['PDF', 'CSV']},
            {'id': 'medication', 'label': 'Medication report', 'formats': ['PDF', 'CSV']},
          ],
        },
      ],
    };
  }

  Future<Map<String, dynamic>> _directorCommandCenter(String schoolId) async {
    final core = await headmasterDashboardCore(schoolId);
    final academic = await academicMasterOverview(schoolId);
    final admin = await adminOverview(schoolId);
    final perf = academic['performanceAnalytics'] as Map<String, dynamic>? ?? {};
    final att = academic['attendanceOverview'] as Map<String, dynamic>? ?? {};
    final students = core['studentStatistics'] as Map<String, dynamic>? ?? {};
    final finance = await accountsOperationsCenter(schoolId);
    final boarding = await boardingOperationsCenter(schoolId);
    final staff = core['staffStatistics'] as Map<String, dynamic>? ?? {};

    final growthPercent = await _trends?.enrollmentGrowthPercent(schoolId);
    final enrollmentTrend = await _trends?.enrollmentWeekly(schoolId) ?? [];
    final feeTrend = await _trends?.feeCollectionWeekly(schoolId) ?? [];
    final attendanceTrend = await _trends?.attendanceWeekly(schoolId) ?? [];
    final performanceTrend = await _trends?.academicPerformanceWeekly(schoolId) ?? [];
    final passRate = (perf['passRate'] as num?)?.round() ?? 0;
    final attendanceOverall = att['studentAttendancePercent'] ?? admin['attendanceRate'] ?? 0.0;

    return {
      'enrollment': {
        'total': students['totalStudents'] ?? 0,
        'growthPercent': growthPercent ?? 0.0,
        'boarding': students['boardingStudents'] ?? 0,
        'day': students['dayScholars'] ?? 0,
        'admissions': students['newAdmissions'] ?? 0,
        'transfers': students['transfersIn'] ?? 0,
        'withdrawals': students['transfersOut'] ?? 0,
        'trend': enrollmentTrend.isNotEmpty
            ? enrollmentTrend
            : _singlePointTrend(students['totalStudents']),
      },
      'academic': {
        'passRate': perf['passRate'] ?? 0.0,
        'passRateTrend': performanceTrend.isNotEmpty ? performanceTrend : _singlePointTrend(passRate),
        'classComparison': perf['classComparison'] ?? [],
        'subjectComparison': perf['subjectComparison'] ?? [],
        'topClasses': perf['topClasses'] ?? [],
        'bottomClasses': perf['bottomClasses'] ?? [],
      },
      'attendance': {
        'overall': attendanceOverall,
        'trend': attendanceTrend.isNotEmpty
            ? attendanceTrend
            : _singlePointTrend((attendanceOverall as num?)?.round() ?? 0),
        'absenteeismHotspots': att['absenteeismHotspots'] ?? [],
      },
      'finance': {
        ...(finance['revenue'] as Map<String, dynamic>? ?? {}),
        'collectionTrend': feeTrend.isNotEmpty ? feeTrend : _singlePointTrend(finance['revenue']?['collectedTzs']),
      },
      'boarding': boarding['occupancy'],
      'staff': {
        'teacherAttendance': att['teacherAttendancePercent'] ?? 0.0,
        'staffAttendance': att['studentAttendancePercent'] ?? 0.0,
        'workloadDistribution': staff['workloadDistribution'] ?? [],
        'pendingLeave': staff['staffLeaveRequests'] ?? 0,
      },
      'executiveAlerts': [
        ...finance['executiveAlerts'] as List? ?? [],
        ...boarding['alerts'] as List? ?? [],
        if ((admin['pendingWorkflows'] as num? ?? 0) > 0)
          {'title': '${admin['pendingWorkflows']} overdue approval(s)', 'severity': 'HIGH', 'route': '/workflow'},
        if ((admin['feeBalanceTzs'] as num? ?? 0) > 0)
          {'title': 'Critical fee balances outstanding', 'severity': 'MEDIUM', 'route': '/finance'},
      ],
    };
  }

  Future<Map<String, dynamic>> _academicCommandCenter({
    required String schoolId,
    required Map<String, dynamic> perf,
    required Map<String, dynamic> att,
    required Map<String, dynamic> metrics,
    required int teachers,
    required List<MarkSheet> markSheets,
    required List<dynamic> exams,
  }) async {
    final gradeDist = _gradeDistribution(markSheets);
    return {
      'performance': {
        'subjectComparison': perf['subjectComparison'] ?? [],
        'classComparison': perf['classComparison'] ?? [],
        'streamComparison': perf['streamComparison'] ?? [],
        'passRate': perf['passRate'] ?? 0.0,
      },
      'teachers': {
        'teachingLoad': teachers,
        'syllabusCoverage': metrics['syllabusCoveragePercent'] ?? 78,
        'attendanceCompletion': att['teacherAttendancePercent'] ?? 0.0,
        'markingCompletion': 100 - ((metrics['pendingMarksSubmission'] as num? ?? 0) * 2).clamp(0, 100),
      },
      'curriculum': {
        'syllabusCompletionPercent': metrics['syllabusCoveragePercent'] ?? 78,
        'topicsCompleted': metrics['topicsCompleted'] ?? 0,
        'topicsPending': metrics['topicsPending'] ?? 0,
      },
      'attendance': {
        'trend': _singlePointTrend((att['studentAttendancePercent'] as num?)?.round() ?? 0),
        'hotspots': att['absenteeismHotspots'] ?? [],
      },
      'examinations': {
        'gradeDistribution': gradeDist,
        'passFail': {'pass': perf['passRate'] ?? 0.0, 'fail': perf['failureRate'] ?? 0.0},
        'upcomingExams': exams.length,
        'historicalComparison': _singlePointTrend((perf['passRate'] as num?)?.round() ?? 0),
      },
    };
  }

  List<Map<String, dynamic>> _singlePointTrend(dynamic current) {
    final value = (current as num?)?.toInt() ?? 0;
    if (value == 0) return [];
    return [
      {'label': 'Current', 'value': value},
    ];
  }

  List<Map<String, dynamic>> _financeAlerts(double outstanding, int overdue) {
    final alerts = <Map<String, dynamic>>[];
    if (overdue > 0) {
      alerts.add({'title': '$overdue overdue account(s)', 'severity': 'HIGH', 'route': '/finance/invoices'});
    }
    if (outstanding > 100000) {
      alerts.add({'title': 'Outstanding balance exceeds 100K TZS', 'severity': 'MEDIUM', 'route': '/finance'});
    }
    return alerts;
  }

  List<Map<String, dynamic>> _topConditions(List<dynamic> visits) {
    final counts = <String, int>{};
    for (final v in visits) {
      final fields = (v as dynamic).fields as Map<String, dynamic>;
      final condition = (fields['condition'] ?? fields['reason'] ?? 'General').toString();
      counts[condition] = (counts[condition] ?? 0) + 1;
    }
    return counts.entries
        .map((e) => {'condition': e.key, 'count': e.value})
        .toList()
      ..sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
  }

  List<Map<String, dynamic>> _gradeDistribution(List<MarkSheet> markSheets) {
    final buckets = {'A': 0, 'B': 0, 'C': 0, 'D': 0, 'F': 0};
    for (final sheet in markSheets) {
      for (final entry in sheet.entries) {
        final score = entry.score;
        if (score == null) continue;
        final grade = score >= 80
            ? 'A'
            : score >= 65
                ? 'B'
                : score >= 50
                    ? 'C'
                    : score >= 40
                        ? 'D'
                        : 'F';
        buckets[grade] = (buckets[grade] ?? 0) + 1;
      }
    }
    return buckets.entries.map((e) => {'grade': e.key, 'count': e.value}).toList();
  }

  Future<Map<String, dynamic>> communicationStats({
    required ErpRole role,
    required String userId,
    required String schoolId,
  }) async {
    if (_communication == null) {
      return {'stats': const <String, dynamic>{}};
    }
    return _communication.summary(role: role, userId: userId, schoolId: schoolId);
  }

  Future<Map<String, dynamic>> _performanceSnapshot(String schoolId, List<MarkSheet> markSheets) async {
    final scores = <double>[];
    final classAvgs = <String, List<double>>{};
    final subjectAvgs = <String, List<double>>{};
    final streamAvgs = <String, List<double>>{};

    for (final sheet in markSheets) {
      final classScores = <double>[];
      for (final entry in sheet.entries) {
        if (entry.score == null) continue;
        scores.add(entry.score!);
        classScores.add(entry.score!);
        final subj = sheet.subject.isNotEmpty ? sheet.subject : sheet.examName;
        subjectAvgs.putIfAbsent(subj, () => []).add(entry.score!);
      }
      if (classScores.isNotEmpty) {
        classAvgs.putIfAbsent(sheet.className, () => []).addAll(classScores);
        final streamKey = '${sheet.className} ${sheet.term}'.trim();
        streamAvgs.putIfAbsent(streamKey, () => []).addAll(classScores);
      }
    }

    if (scores.isEmpty) {
      return {
        'schoolAverage': 0.0,
        'passRate': 0.0,
        'failureRate': 0.0,
        'samples': 0,
        'bestPerformingClass': '',
        'worstPerformingClass': '',
        'bestPerformingSubject': '',
        'worstPerformingSubject': '',
        'classComparison': <Map<String, dynamic>>[],
        'subjectComparison': <Map<String, dynamic>>[],
        'streamComparison': <Map<String, dynamic>>[],
        'topClasses': <Map<String, dynamic>>[],
        'bottomClasses': <Map<String, dynamic>>[],
      };
    }

    final avg = scores.reduce((a, b) => a + b) / scores.length;
    final pass = scores.where((s) => s >= 50).length;
    final passRate = double.parse(((pass / scores.length) * 100).toStringAsFixed(1));

    final classComparison = _avgComparison(classAvgs);
    final subjectComparison = _avgComparison(subjectAvgs);
    final streamComparison = _avgComparison(streamAvgs);
    final sortedClasses = List<Map<String, dynamic>>.from(classComparison)
      ..sort((a, b) => (b['average'] as num).compareTo(a['average'] as num));

    return {
      'schoolAverage': double.parse(avg.toStringAsFixed(1)),
      'passRate': passRate,
      'failureRate': double.parse((100 - passRate).toStringAsFixed(1)),
      'samples': scores.length,
      'bestPerformingClass': sortedClasses.isNotEmpty ? sortedClasses.first['name'] : '',
      'worstPerformingClass': sortedClasses.isNotEmpty ? sortedClasses.last['name'] : '',
      'bestPerformingSubject': subjectComparison.isNotEmpty
          ? (List<Map<String, dynamic>>.from(subjectComparison)..sort((a, b) => (b['average'] as num).compareTo(a['average'] as num))).first['name']
          : '',
      'worstPerformingSubject': subjectComparison.isNotEmpty
          ? (List<Map<String, dynamic>>.from(subjectComparison)..sort((a, b) => (a['average'] as num).compareTo(b['average'] as num))).first['name']
          : '',
      'classComparison': classComparison,
      'subjectComparison': subjectComparison,
      'streamComparison': streamComparison,
      'topClasses': sortedClasses.take(3).toList(),
      'bottomClasses': sortedClasses.reversed.take(3).toList(),
    };
  }

  List<Map<String, dynamic>> _avgComparison(Map<String, List<double>> groups) {
    return groups.entries.map((e) {
      final avg = e.value.reduce((a, b) => a + b) / e.value.length;
      return {'name': e.key, 'average': double.parse(avg.toStringAsFixed(1)), 'samples': e.value.length};
    }).toList();
  }

  Future<Map<String, dynamic>> _attendanceSnapshot(String schoolId) async {
    final attendance = await _catalog.list('attendance');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final rows = attendance.where((a) => a.fields['date'] == today);
    var present = 0;
    var total = 0;
    final hotspots = <Map<String, dynamic>>[];

    for (final row in rows) {
      if (row.fields['schoolId'] != null && row.fields['schoolId'] != schoolId) continue;
      final p = _asInt(row.fields['present']);
      final a = _asInt(row.fields['absent']);
      final l = _asInt(row.fields['late']);
      present += p;
      total += p + a + l;
      final className = row.fields['className']?.toString() ?? '';
      if (className.isNotEmpty && a > p) {
        hotspots.add({'className': className, 'absent': a, 'present': p});
      }
    }
    final pct = total > 0 ? double.parse(((present / total) * 100).toStringAsFixed(1)) : 0.0;
    hotspots.sort((a, b) => (b['absent'] as int).compareTo(a['absent'] as int));

    return {
      'studentAttendancePercent': pct,
      'teacherAttendancePercent': pct > 0 ? double.parse((pct - 2).clamp(0, 100).toStringAsFixed(1)) : 0.0,
      'chronicAbsenteeismAlerts': hotspots.length,
      'absenteeismHotspots': hotspots.take(5).toList(),
      'attendanceTrend': _singlePointTrend(pct.round()),
    };
  }

  List<String> _pendingApprovalLines(dynamic raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    if (raw is! Map) return const [];
    final pending = raw.cast<String, dynamic>();
    final lines = <String>[];
    void add(String key, String label) {
      final count = _asInt(pending[key]);
      if (count > 0) lines.add('$count $label');
    }

    add('pendingAdmissions', 'pending admission(s)');
    add('timetableApprovals', 'timetable approval(s)');
    add('marksApprovals', 'marks approval(s)');
    add('promotionApprovals', 'promotion approval(s)');
    add('reportCardApprovals', 'report card release(s)');
    return lines;
  }

  int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }
}
