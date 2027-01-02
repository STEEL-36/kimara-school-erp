import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/employee_profile.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/utils/tanzanian_driving_license.dart';
import 'package:school_erp_server/src/utils/tanzanian_nida.dart';
import 'package:school_erp_server/src/models/leave_balance_utils.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/models/teacher_qualification.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/hr_employee_enrollment_export.dart';
import 'package:school_erp_server/src/services/hr_employee_export.dart';
import 'package:school_erp_server/src/services/hr_export_service.dart';
import 'package:school_erp_server/src/services/hr_payroll_engine.dart';
import 'package:school_erp_server/src/services/hr_permissions.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';

class HrService {
  HrService(
    this._repo,
    WorkflowActionService workflow,
    RbacService rbac, {
    FinanceService? finance,
    HrPermissions? permissions,
    HrExportService? export,
    HrEmployeeExport? employeeExport,
    HrEmployeeEnrollmentExport? enrollmentExport,
    HrPayrollEngine? payrollEngine,
    TeacherQualificationRepository? qualifications,
    SchoolBrandingService? brandingService,
    Future<void> Function(Employee employee)? onEmployeeSaved,
  })  : _permissions = permissions ?? HrPermissions(rbac),
        _export = export ?? HrExportService(),
        _employeeExport = employeeExport ?? HrEmployeeExport(),
        _enrollmentExport = enrollmentExport ?? HrEmployeeEnrollmentExport(),
        _payrollEngine = payrollEngine ?? HrPayrollEngine(),
        _qualifications = qualifications ?? InMemoryTeacherQualificationRepository(),
        _finance = finance,
        _brandingService = brandingService,
        _onEmployeeSaved = onEmployeeSaved;

  final HrRepository _repo;
  final Future<void> Function(Employee employee)? _onEmployeeSaved;
  final TeacherQualificationRepository _qualifications;
  final HrPermissions _permissions;
  final HrExportService _export;
  final HrEmployeeExport _employeeExport;
  final HrEmployeeEnrollmentExport _enrollmentExport;
  final HrPayrollEngine _payrollEngine;
  final FinanceService? _finance;
  final SchoolBrandingService? _brandingService;

  Map<String, dynamic> permissionsFor(ErpRole role) => _permissions.forRole(role);

  Future<Map<String, dynamic>> hrDashboard(String schoolId) async {
    await _ensureDefaultDepartments(schoolId);
    final employees = await _repo.listEmployees(schoolId);
    final active = employees.where((e) => e.status == EmployeeStatus.active).length;
    final onLeave = employees.where((e) => e.status == EmployeeStatus.onLeave).length;
    final leaveRequests = await _repo.listLeaveRequests(schoolId, status: 'PENDING');
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final attendance = await _repo.listAttendance(schoolId, date: today);
    final present = attendance.where((a) => a.status == 'PRESENT').length;
    final payrollRuns = await _repo.listPayrollRuns(schoolId);
    final latestPayroll = payrollRuns.isNotEmpty ? payrollRuns.first : null;
    final now = DateTime.now();
    final horizon = now.add(const Duration(days: 90));
    final contractsExpiring = employees.where((e) {
      final end = e.profile.contractEndDate;
      if (end == null || end.isEmpty) return false;
      final d = DateTime.tryParse(end);
      if (d == null) return false;
      return !d.isBefore(now) && d.isBefore(horizon);
    }).length;

    return {
      'totalEmployees': employees.length,
      'activeEmployees': active,
      'onLeave': onLeave,
      'pendingLeaveRequests': leaveRequests.length,
      'pendingApprovals': leaveRequests.length,
      'attendanceToday': {'records': attendance.length, 'present': present},
      'contractsExpiring': contractsExpiring,
      if (latestPayroll != null)
        'latestPayroll': {
          'periodLabel': latestPayroll.periodLabel,
          'employeeCount': latestPayroll.employeeCount,
          'status': latestPayroll.status,
        },
    };
  }

  Future<Map<String, dynamic>> headmasterDashboard(String schoolId) async {
    final dash = await hrDashboard(schoolId);
    return {
      ...dash,
      'staffOnPayroll': dash['activeEmployees'],
    };
  }

  Future<List<Map<String, dynamic>>> listEmployees(
    String schoolId, {
    String? status,
    String? departmentId,
  }) async {
    await _ensureDefaultDepartments(schoolId);
    final depts = {for (final d in await _repo.listDepartments(schoolId)) d.id: d.name};
    final employees = await _repo.listEmployees(schoolId, status: status, departmentId: departmentId);
    final passportPhotos = await _repo.mapPassportPhotoDocumentIds(schoolId);
    return employees
        .map((e) => {
              ..._employeeMap(e, depts[e.departmentId]),
              if (passportPhotos.containsKey(e.id)) 'passportPhotoDocumentId': passportPhotos[e.id],
            })
        .toList();
  }

  Future<Map<String, dynamic>> getEmployee(String id) async {
    final e = await _repo.getEmployee(id);
    if (e == null) throw StateError('Employee not found');
    final depts = {for (final d in await _repo.listDepartments(e.schoolId)) d.id: d.name};
    final docs = await _repo.listDocuments(id);
    final loans = await _repo.listLoans(e.schoolId, employeeId: id);
    final promotions = await _repo.listPromotions(e.schoolId, employeeId: id);
    StaffDocument? passportDoc;
    for (final d in docs) {
      if (d.documentType == 'PASSPORT_PHOTO') {
        passportDoc = d;
        break;
      }
    }
    return {
      ..._employeeMap(e, depts[e.departmentId]),
      if (passportDoc != null) 'passportPhotoDocumentId': passportDoc.id,
      'documents': docs.map((d) {
        final json = d.toJson();
        json.remove('fileContent');
        return json;
      }).toList(),
      'loans': loans.map((l) => l.toJson()).toList(),
      'promotionHistory': promotions.map((p) => p.toJson()).toList(),
      'leaveBalances': _leaveBalances(e.id, profile: e.profile),
    };
  }

  Future<String> nextEmployeeNumber(String schoolId) async {
    final year = DateTime.now().year;
    final employees = await _repo.listEmployees(schoolId);
    var maxSeq = 0;
    final prefix = 'EMP-$year-';
    for (final e in employees) {
      final no = e.employeeNumber;
      if (!no.startsWith(prefix)) continue;
      final seq = int.tryParse(no.substring(prefix.length)) ?? 0;
      if (seq > maxSeq) maxSeq = seq;
    }
    return '$prefix${(maxSeq + 1).toString().padLeft(4, '0')}';
  }

  Future<Map<String, dynamic>> createEmployee(String schoolId, Map<String, dynamic> body) async {
    _validateNationalId(body);
    _validateDrivingLicense(body);
    final normalizedBody = _normalizeDrivingLicense(_normalizeNationalId(body));
    final firstName = (normalizedBody['firstName'] as String? ?? '').trim();
    final lastName = (normalizedBody['lastName'] as String? ?? '').trim();
    if (firstName.isEmpty || lastName.isEmpty) {
      throw ArgumentError('firstName and lastName are required');
    }
    var employeeNumber = normalizedBody['employeeNumber'] as String? ?? '';
    if (employeeNumber.isEmpty) {
      employeeNumber = await nextEmployeeNumber(schoolId);
    }
    final hireDate = (normalizedBody['hireDate'] as String? ?? '').trim().isNotEmpty
        ? (normalizedBody['hireDate'] as String).trim()
        : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final gender = (normalizedBody['gender'] as String? ?? '').trim().isNotEmpty
        ? (normalizedBody['gender'] as String).trim()
        : 'MALE';
    final rawEmp = Employee.fromBody(
      schoolId,
      {
        ...normalizedBody,
        'firstName': firstName,
        'lastName': lastName,
        'gender': gender,
        'hireDate': hireDate,
        'employeeNumber': employeeNumber,
        'profile': {
          if (normalizedBody['profile'] is Map) ...Map<String, dynamic>.from(normalizedBody['profile'] as Map),
          'accountStatus': 'PENDING',
        },
      },
    );
    final emp = rawEmp.copyWith(clearUserId: true);
    final saved = await _repo.saveEmployee(emp);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: body['actorUserId'] as String? ?? 'system',
      actorRole: body['actorRole'] as String? ?? 'hrStaff',
      action: 'HR_EMPLOYEE_CREATE',
      detail: saved.fullName,
    );
    await _onEmployeeSaved?.call(saved);
    final depts = {for (final d in await _repo.listDepartments(schoolId)) d.id: d.name};
    return _employeeMap(saved, depts[saved.departmentId]);
  }

  Future<Map<String, dynamic>> updateEmployee(String id, Map<String, dynamic> body) async {
    final existing = await _repo.getEmployee(id);
    if (existing == null) throw StateError('Employee not found');
    _validateNationalId(body);
    _validateDrivingLicense(body);
    final normalizedBody = _normalizeDrivingLicense(_normalizeNationalId(body));
    final updated = Employee.fromBody(existing.schoolId, normalizedBody, existing: existing);
    final saved = await _repo.saveEmployee(updated);
    await _onEmployeeSaved?.call(saved);
    final depts = {for (final d in await _repo.listDepartments(saved.schoolId)) d.id: d.name};
    return _employeeMap(saved, depts[saved.departmentId]);
  }

  Future<List<Map<String, dynamic>>> listDepartments(String schoolId) async {
    await _ensureDefaultDepartments(schoolId);
    return [
      for (final t in _departmentTemplates)
        {
          'id': '$schoolId-${t.$1}',
          'schoolId': schoolId,
          'name': t.$2,
          'code': t.$3,
        },
    ];
  }

  Future<List<Map<String, dynamic>>> listLeave(String schoolId, {String? status, String? employeeId}) async {
    final items = await _repo.listLeaveRequests(schoolId, status: status, employeeId: employeeId);
    final employees = {for (final e in await _repo.listEmployees(schoolId)) e.id: e.fullName};
    return items.map((l) {
      final json = l.toJson();
      json['employeeName'] = employees[l.employeeId] ?? l.employeeId;
      return json;
    }).toList();
  }

  Future<Map<String, dynamic>> requestLeave({
    required String schoolId,
    required String employeeId,
    required Map<String, dynamic> body,
  }) async {
    final request = StaffLeaveRequest(
      id: body['id'] as String? ?? 'leave-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      employeeId: employeeId,
      leaveType: StaffLeaveType.fromRaw(body['leaveType'] as String?),
      startDate: body['startDate'] as String? ?? '',
      endDate: body['endDate'] as String? ?? '',
      days: int.tryParse('${body['days']}') ?? 1,
      reason: body['reason'] as String? ?? '',
      status: 'PENDING',
      currentStage: 'HR_REVIEW',
    );
    final saved = await _repo.saveLeaveRequest(request);
    return saved.toJson();
  }

  Future<Map<String, dynamic>> reviewLeave({
    required String leaveId,
    required ErpRole actorRole,
    required String actorUserId,
    required Map<String, dynamic> body,
  }) async {
    if (!_permissions.canApproveStaffLeave(actorRole)) {
      throw ArgumentError('Role cannot review leave');
    }
    final existing = await _repo.getLeaveRequest(leaveId);
    if (existing == null) throw StateError('Leave request not found');

    final action = (body['action'] as String? ?? body['decision'] as String? ?? '').toUpperCase();
    var status = existing.status;
    var stage = existing.currentStage;
    if (action == 'REJECT') {
      status = 'REJECTED';
      stage = 'CLOSED';
    } else if (action == 'FORWARD') {
      stage = 'HEADMASTER_REVIEW';
    } else if (action == 'APPROVE' || action == 'FINAL_APPROVE') {
      if (stage == 'HEADMASTER_REVIEW' && !_permissions.canFinalApproveLeave(actorRole)) {
        throw ArgumentError('Only headmaster can final approve at this stage');
      }
      status = 'APPROVED';
      stage = 'CLOSED';
    }

    final saved = await _repo.saveLeaveRequest(
      StaffLeaveRequest(
        id: existing.id,
        schoolId: existing.schoolId,
        employeeId: existing.employeeId,
        leaveType: existing.leaveType,
        startDate: existing.startDate,
        endDate: existing.endDate,
        days: existing.days,
        reason: existing.reason,
        status: status,
        currentStage: stage,
        workflowRequestId: existing.workflowRequestId,
      ),
    );
    await _repo.recordAudit(
      schoolId: existing.schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole.name,
      action: 'HR_LEAVE_REVIEW',
      detail: '$action ${existing.id}',
      metadata: body,
    );
    return saved.toJson();
  }

  Future<List<Map<String, dynamic>>> listPayrollRuns(String schoolId) async {
    final runs = await _repo.listPayrollRuns(schoolId);
    return runs.map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> createPayrollRun(String schoolId, Map<String, dynamic> body) async {
    if (body['dryRun'] == true) {
      return {'status': 'validated'};
    }
    final periodLabel = body['periodLabel'] as String? ?? DateTime.now().toIso8601String().substring(0, 7);
    final runId = body['id'] as String? ?? 'pay-${DateTime.now().millisecondsSinceEpoch}';
    final employees = await _repo.listEmployees(schoolId, status: 'ACTIVE');
    var totalGross = 0.0;
    var totalNet = 0.0;
    for (final emp in employees) {
      final basic = emp.basicSalary ?? 0;
      final calc = _payrollEngine.calculate(
        employeeId: emp.id,
        employeeName: emp.fullName,
        employeeNumber: emp.employeeNumber,
        basicSalary: basic,
      );
      totalGross += calc.grossSalary;
      totalNet += calc.netSalary;
      await _repo.savePayslip(
        Payslip(
          id: 'ps-$runId-${emp.id}',
          schoolId: schoolId,
          payrollRunId: runId,
          employeeId: emp.id,
          employeeName: emp.fullName,
          employeeNumber: emp.employeeNumber,
          earnings: calc.earnings,
          deductions: calc.deductions,
          grossSalary: calc.grossSalary,
          netSalary: calc.netSalary,
          periodLabel: periodLabel,
        ),
      );
    }
    final run = await _repo.savePayrollRun(
      PayrollRun(
        id: runId,
        schoolId: schoolId,
        periodLabel: periodLabel,
        periodStart: body['periodStart'] as String? ?? '',
        periodEnd: body['periodEnd'] as String? ?? '',
        status: 'PROCESSED',
        totalGross: totalGross,
        totalNet: totalNet,
        employeeCount: employees.length,
        processedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    final finance = _finance;
    if (finance != null && totalGross > 0) {
      await finance.postPayrollJournal(
        schoolId: schoolId,
        payrollRunId: runId,
        periodLabel: periodLabel,
        totalGross: totalGross,
        totalNet: totalNet,
        actorUserId: body['actorUserId'] as String? ?? 'system',
      );
    }
    return run.toJson();
  }

  Future<List<Map<String, dynamic>>> listPayslips({String? payrollRunId, String? employeeId}) async {
    if (payrollRunId != null) {
      return (await _repo.listPayslips(payrollRunId)).map((p) => p.toJson()).toList();
    }
    if (employeeId != null) {
      return (await _repo.listPayslipsForEmployee(employeeId)).map((p) => p.toJson()).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> getPayslip(String id) async {
    final slip = await _repo.getPayslip(id);
    if (slip == null) throw StateError('Payslip not found');
    return slip.toJson();
  }

  Future<Map<String, dynamic>> exportPayslip(String id, {String format = 'pdf'}) async {
    final slip = await _repo.getPayslip(id);
    if (slip == null) throw StateError('Payslip not found');
    final ctx = _brandingService != null && slip.schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(slip.schoolId)
        : null;
    return _export.exportPayslip(slip, format: format, letterhead: ctx?.letterhead);
  }

  Future<Map<String, dynamic>> selfService(String userId, String schoolId) async {
    final employee = await _repo.getEmployeeByUserId(userId);
    if (employee == null) {
      return {'linked': false, 'message': 'No employee profile linked to this account'};
    }
    final payslips = await _repo.listPayslipsForEmployee(employee.id);
    final leave = await _repo.listLeaveRequests(schoolId, employeeId: employee.id);
    return {
      'linked': true,
      'employee': await getEmployee(employee.id),
      'recentPayslips': payslips.take(6).map((p) => p.toJson()).toList(),
      'leaveRequests': leave.map((l) => l.toJson()).toList(),
    };
  }

  Future<Map<String, dynamic>> reports(String schoolId, {required String type}) async {
    final employees = await _repo.listEmployees(schoolId);
    final active = employees.where((e) => e.status == EmployeeStatus.active).length;
    final onLeave = employees.where((e) => e.status == EmployeeStatus.onLeave).length;

    switch (type) {
      case 'leave':
        final items = await listLeave(schoolId);
        final pending = items.where((i) => (i['status'] ?? '') == 'PENDING').length;
        final approved = items.where((i) => (i['status'] ?? '') == 'APPROVED').length;
        return {
          'type': type,
          'title': 'Leave summary',
          'pending': pending,
          'approved': approved,
          'total': items.length,
          'items': items,
        };
      case 'attendance':
        final today = DateTime.now().toIso8601String().substring(0, 10);
        final records = await listAttendance(schoolId, date: today);
        return {
          'type': type,
          'title': 'Attendance today',
          'date': today,
          'records': records.length,
          'present': records.where((r) => (r['status'] ?? '') == 'PRESENT').length,
          'absent': records.where((r) => (r['status'] ?? '') == 'ABSENT').length,
          'late': records.where((r) => (r['status'] ?? '') == 'LATE').length,
          'items': records,
        };
      case 'payroll':
        final runs = await _repo.listPayrollRuns(schoolId);
        final latest = runs.isNotEmpty ? runs.first : null;
        return {
          'type': type,
          'title': 'Payroll summary',
          'runs': runs.length,
          if (latest != null) ...{
            'latestPeriod': latest.periodLabel,
            'latestStatus': latest.status,
            'latestEmployees': latest.employeeCount,
            'latestNet': latest.totalNet,
          },
          'items': runs.take(12).map((r) => r.toJson()).toList(),
        };
      case 'departments':
        await _ensureDefaultDepartments(schoolId);
        final depts = await _repo.listDepartments(schoolId);
        final items = <Map<String, dynamic>>[];
        for (final d in depts) {
          final count = employees.where((e) => e.departmentId == d.id).length;
          items.add({'department': d.name, 'departmentId': d.id, 'headcount': count});
        }
        return {
          'type': type,
          'title': 'Headcount by department',
          'departments': depts.length,
          'items': items,
        };
      case 'headcount':
        return {
          'type': type,
          'title': 'Workforce headcount',
          'total': employees.length,
          'active': active,
          'onLeave': onLeave,
          'terminated': employees.where((e) => e.status == EmployeeStatus.terminated).length,
          'suspended': employees.where((e) => e.status == EmployeeStatus.suspended).length,
        };
      default:
        return {
          'type': type,
          'title': 'HR summary',
          'totalEmployees': employees.length,
          'active': active,
        };
    }
  }

  Future<Map<String, dynamic>> exportReport({
    required String schoolId,
    required String type,
    required String format,
  }) async {
    final report = await reports(schoolId, type: type);
    final rows = report.entries.map((e) => {'metric': e.key, 'value': e.value}).toList();
    final ctx = _brandingService != null && schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(schoolId)
        : null;
    return _export.exportReport(
      title: 'HR $type',
      rows: rows,
      format: format,
      letterhead: ctx?.letterhead,
    );
  }

  Future<Map<String, dynamic>> exportEmployee(String employeeId, {String format = 'pdf'}) async {
    final employee = await getEmployee(employeeId);
    final schoolId = employee['schoolId'] as String? ?? '';
    final ctx = _brandingService != null && schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(schoolId)
        : null;
    return _employeeExport.exportOne(
      employee,
      format: format,
      letterhead: ctx?.letterhead,
      documentBranding: ctx?.documents,
    );
  }

  Future<Map<String, dynamic>> exportEnrollmentConfirmation(String employeeId, {String? schoolName}) async {
    final employee = await getEmployee(employeeId);
    final docs = (employee['documents'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final schoolId = employee['schoolId'] as String? ?? '';
    final ctx = _brandingService != null && schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(schoolId, fallbackName: schoolName ?? Institution.genericSchoolFallback)
        : null;
    return _enrollmentExport.exportConfirmation(
      employee: employee,
      documents: docs,
      letterhead: ctx?.letterhead ?? ExportLetterhead.defaults(schoolName: schoolName ?? Institution.genericSchoolFallback),
      documentBranding: ctx?.documents,
    );
  }

  Future<Map<String, dynamic>> exportEmployees({
    required String schoolId,
    List<String>? employeeIds,
    required String format,
  }) async {
    final all = await listEmployees(schoolId);
    final selected = employeeIds == null || employeeIds.isEmpty
        ? all
        : all.where((e) => employeeIds.contains(e['id'])).toList();
    final ctx = _brandingService != null && schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(schoolId)
        : null;
    return _employeeExport.exportMany(selected, format: format, letterhead: ctx?.letterhead);
  }

  Future<List<Map<String, dynamic>>> listAttendance(String schoolId, {String? employeeId, String? date}) async {
    final rows = await _repo.listAttendance(schoolId, employeeId: employeeId, date: date);
    final employees = {for (final e in await _repo.listEmployees(schoolId)) e.id: e.fullName};
    return rows.map((r) {
      final json = r.toJson();
      json['employeeName'] = employees[r.employeeId] ?? r.employeeId;
      return json;
    }).toList();
  }

  Future<Map<String, dynamic>> saveAttendance(Map<String, dynamic> body) async {
    final record = StaffAttendanceRecord(
      id: body['id'] as String? ?? 'att-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: body['schoolId'] as String? ?? '',
      employeeId: body['employeeId'] as String? ?? '',
      date: body['date'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
      checkIn: body['checkIn'] as String?,
      checkOut: body['checkOut'] as String?,
      status: body['status'] as String? ?? 'PRESENT',
      source: body['source'] as String? ?? 'MANUAL',
    );
    final saved = await _repo.saveAttendance(record);
    return saved.toJson();
  }

  Future<List<Map<String, dynamic>>> listReviews(String schoolId, {String? employeeId}) async {
    return (await _repo.listReviews(schoolId, employeeId: employeeId)).map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> saveReview(Map<String, dynamic> body) async {
    final review = PerformanceReview(
      id: body['id'] as String? ?? 'rev-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: body['schoolId'] as String? ?? '',
      employeeId: body['employeeId'] as String? ?? '',
      reviewPeriod: body['reviewPeriod'] as String? ?? '',
      overallRating: double.tryParse('${body['overallRating']}') ?? 0,
      comments: body['comments'] as String? ?? '',
      reviewerId: body['reviewerId'] as String? ?? '',
      status: body['status'] as String? ?? 'DRAFT',
      metrics: body['metrics'] is Map ? Map<String, dynamic>.from(body['metrics'] as Map) : null,
    );
    final saved = await _repo.saveReview(review);
    return saved.toJson();
  }

  Future<List<Map<String, dynamic>>> listDisciplinary(String schoolId, {String? employeeId}) async {
    return (await _repo.listDisciplinary(schoolId, employeeId: employeeId)).map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> saveDisciplinary(Map<String, dynamic> body) async {
    final record = DisciplinaryRecord(
      id: body['id'] as String? ?? 'disc-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: body['schoolId'] as String? ?? '',
      employeeId: body['employeeId'] as String? ?? '',
      actionType: body['actionType'] as String? ?? '',
      description: body['description'] as String? ?? '',
      date: body['date'] as String? ?? '',
      status: body['status'] as String? ?? 'OPEN',
    );
    final saved = await _repo.saveDisciplinary(record);
    return saved.toJson();
  }

  Future<List<Map<String, dynamic>>> listTraining(String schoolId, {String? employeeId}) async {
    return (await _repo.listTraining(schoolId, employeeId: employeeId)).map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> saveTraining(Map<String, dynamic> body) async {
    final record = TrainingRecord(
      id: body['id'] as String? ?? 'tr-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: body['schoolId'] as String? ?? '',
      employeeId: body['employeeId'] as String? ?? '',
      title: body['title'] as String? ?? '',
      trainingType: body['trainingType'] as String? ?? '',
      startDate: body['startDate'] as String? ?? '',
      endDate: body['endDate'] as String? ?? '',
      status: body['status'] as String? ?? 'PLANNED',
    );
    final saved = await _repo.saveTraining(record);
    return saved.toJson();
  }

  Future<StaffDocument?> getDocument(String id) => _repo.getDocument(id);

  Future<Map<String, dynamic>> uploadDocument(Map<String, dynamic> body) async {
    final content = body['fileContent'] as String?;
    if (content != null && content.length > 7 * 1024 * 1024) {
      throw StateError('File too large (max 5 MB)');
    }
    final doc = StaffDocument(
      id: body['id'] as String? ?? 'doc-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: body['schoolId'] as String? ?? '',
      employeeId: body['employeeId'] as String? ?? '',
      documentType: body['documentType'] as String? ?? 'OTHER',
      fileName: body['fileName'] as String? ?? 'document',
      fileUrl: body['fileUrl'] as String? ?? '',
      version: int.tryParse('${body['version']}') ?? 1,
      uploadedAt: DateTime.now().toUtc().toIso8601String(),
      mimeType: body['mimeType'] as String?,
      fileContent: body['fileContent'] as String?,
    );
    final saved = await _repo.saveDocument(doc);
    return saved.toJson();
  }

  Map<String, dynamic> _employeeMap(Employee e, String? departmentName) {
    return {
      ...e.toJson(departmentName: departmentName),
      'summaryCard': {
        'employeeNumber': e.employeeNumber,
        'name': e.fullName,
        'department': departmentName ?? e.departmentId,
        'position': e.profile.designation ?? e.roleId,
        'phone': e.phone,
        'email': e.email,
        'status': e.status.wire,
        'dateHired': e.hireDate,
        'currentSalary': e.basicSalary,
      },
    };
  }

  List<Map<String, dynamic>> _leaveBalances(String employeeId, {EmployeeProfile? profile}) =>
      leaveBalancesToApiList(employeeId, profile?.leaveBalances ?? const {});

  static const _departmentTemplates = [
    ('dept-admin', 'Administration', 'ADMIN'),
    ('dept-acad', 'Academics', 'ACAD'),
    ('dept-fin', 'Finance', 'FIN'),
    ('dept-sec', 'Security', 'SEC'),
    ('dept-hostel', 'Boarding', 'BOARD'),
    ('dept-health', 'Health', 'HEALTH'),
    ('dept-transport', 'Transport', 'TRANS'),
    ('dept-kitchen', 'Kitchen', 'KIT'),
    ('dept-ict', 'ICT', 'ICT'),
  ];

  Future<void> _ensureDefaultDepartments(String schoolId) async {
    for (final t in _departmentTemplates) {
      await _repo.saveDepartment(
        Department(id: '$schoolId-${t.$1}', schoolId: schoolId, name: t.$2, code: t.$3),
      );
    }
  }

  Future<Map<String, dynamic>> getTeacherQualifications(String employeeId) async {
    final employee = await _repo.getEmployee(employeeId);
    if (employee == null) throw StateError('Employee not found');
    final profile = employee.profile;
    final teacherQual = TeacherQualificationProfile.fromJson(
      Map<String, dynamic>.from(profile.academicInfo['teacherQualification'] as Map? ?? {}),
    );
    final subjects = await _qualifications.listByTeacher(employee.schoolId, employeeId);
    return {
      'teacherQualification': teacherQual.toJson(),
      'subjectQualifications': subjects.map((s) => s.toJson()).toList(),
    };
  }

  Future<Map<String, dynamic>> updateTeacherQualificationProfile(
    String employeeId,
    Map<String, dynamic> body,
  ) async {
    final employee = await _repo.getEmployee(employeeId);
    if (employee == null) throw StateError('Employee not found');
    final teacherQual = TeacherQualificationProfile.fromJson(body);
    final academicInfo = Map<String, dynamic>.from(employee.profile.academicInfo);
    academicInfo['teacherQualification'] = teacherQual.toJson();
    final updated = employee.copyWith(
      profile: employee.profile.merge({'academicInfo': academicInfo}),
    );
    await _repo.saveEmployee(updated);
    return teacherQual.toJson();
  }

  Future<Map<String, dynamic>> addTeacherSubjectQualification(
    String employeeId,
    Map<String, dynamic> body,
  ) async {
    final employee = await _repo.getEmployee(employeeId);
    if (employee == null) throw StateError('Employee not found');
    final row = TeacherSubjectQualification(
      id: body['id'] as String? ?? 'tsq-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: employee.schoolId,
      teacherId: employeeId,
      subjectId: body['subjectId'] as String? ?? '',
      subjectName: body['subjectName'] as String? ?? '',
      level: body['level'] as String? ?? 'SECONDARY',
      isPrimarySubject: body['isPrimarySubject'] == true,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    if (row.subjectName.isEmpty) throw ArgumentError('subjectName is required');
    final saved = await _qualifications.add(row);
    return saved.toJson();
  }

  Future<bool> removeTeacherSubjectQualification(String employeeId, String qualificationId) async {
    final employee = await _repo.getEmployee(employeeId);
    if (employee == null) throw StateError('Employee not found');
    return _qualifications.remove(employee.schoolId, qualificationId);
  }

  Future<List<Map<String, dynamic>>> listLoans(
    String schoolId, {
    String? employeeId,
    String? status,
  }) async {
    final loans = await _repo.listLoans(schoolId, employeeId: employeeId, status: status);
    return loans.map((l) => l.toJson()).toList();
  }

  Future<Map<String, dynamic>> saveLoan(String schoolId, Map<String, dynamic> body) async {
    final amount = ((body['amount'] as num?) ?? 0).toDouble();
    final loan = StaffLoan(
      id: body['id'] as String? ?? 'loan-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      employeeId: body['employeeId'] as String? ?? '',
      loanType: body['loanType'] as String? ?? 'SALARY_ADVANCE',
      amount: amount,
      balance: ((body['balance'] as num?) ?? amount).toDouble(),
      monthlyDeduction: ((body['monthlyDeduction'] as num?) ?? 0).toDouble(),
      startDate: body['startDate'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
      status: body['status'] as String? ?? 'ACTIVE',
    );
    final saved = await _repo.saveLoan(loan);
    return saved.toJson();
  }

  Future<List<Map<String, dynamic>>> listPromotions(String schoolId, {String? employeeId}) async {
    final items = await _repo.listPromotions(schoolId, employeeId: employeeId);
    return items.map((p) => p.toJson()).toList();
  }

  Future<Map<String, dynamic>> savePromotion(String schoolId, Map<String, dynamic> body) async {
    final record = PromotionTransfer(
      id: body['id'] as String? ?? 'promo-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      employeeId: body['employeeId'] as String? ?? '',
      changeType: body['changeType'] as String? ?? 'PROMOTION',
      fromRole: body['fromRole'] as String? ?? '',
      toRole: body['toRole'] as String? ?? '',
      fromDepartment: body['fromDepartment'] as String? ?? '',
      toDepartment: body['toDepartment'] as String? ?? '',
      effectiveDate: body['effectiveDate'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
      reason: body['reason'] as String? ?? '',
    );
    final saved = await _repo.savePromotion(record);
    return saved.toJson();
  }

  void _validateNationalId(Map<String, dynamic> body) {
    if (body.containsKey('nationalId')) {
      TanzanianNida.assertValidField('nationalId', body['nationalId'] as String?);
    }
  }

  void _validateDrivingLicense(Map<String, dynamic> body) {
    final profile = body['profile'];
    if (profile is Map && profile.containsKey('drivingLicenseNumber')) {
      TanzanianDrivingLicense.assertValidField(
        'drivingLicenseNumber',
        profile['drivingLicenseNumber'] as String?,
      );
    }
  }

  Map<String, dynamic> _normalizeNationalId(Map<String, dynamic> body) {
    final normalized = Map<String, dynamic>.from(body);
    final value = normalized['nationalId'];
    if (value is String && value.trim().isNotEmpty) {
      normalized['nationalId'] = TanzanianNida.normalize(value);
    }
    return normalized;
  }

  Map<String, dynamic> _normalizeDrivingLicense(Map<String, dynamic> body) {
    final normalized = Map<String, dynamic>.from(body);
    final profile = normalized['profile'];
    if (profile is Map) {
      final mapped = Map<String, dynamic>.from(profile);
      final value = mapped['drivingLicenseNumber'];
      if (value is String && value.trim().isNotEmpty) {
        mapped['drivingLicenseNumber'] = TanzanianDrivingLicense.normalize(value);
      }
      normalized['profile'] = mapped;
    }
    return normalized;
  }
}
