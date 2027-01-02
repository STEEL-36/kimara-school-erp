import 'package:school_erp_server/src/models/headmaster.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/headmaster_student_adapter.dart';
import 'package:school_erp_server/src/services/school_analytics_service.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';

class HeadmasterActor {
  const HeadmasterActor({required this.userId, required this.displayName});

  final String userId;
  final String displayName;
}

class HeadmasterService {
  HeadmasterService(this._repo, {ExportService? exportService, SchoolAnalyticsService? analytics})
      : _export = exportService ?? ExportService(),
        _analytics = analytics;

  final HeadmasterRepository _repo;
  final ExportService _export;
  SchoolAnalyticsService? _analytics;
  AcademicStructureService? _academics;
  StudentService? _students;
  StaffAcademicUnitService? _staffUnits;
  UserRepository? _users;
  SchoolBrandingService? _brandingService;
  DisciplineOfficerService? _discipline;

  void bindBranding(SchoolBrandingService branding) => _brandingService = branding;

  void bindDiscipline(DisciplineOfficerService discipline) => _discipline = discipline;

  void bindAnalytics(SchoolAnalyticsService analytics) => _analytics = analytics;

  void bindStaffScope({StaffAcademicUnitService? staffUnits, UserRepository? users}) {
    _staffUnits = staffUnits;
    _users = users;
  }

  void bindAcademics(AcademicStructureService academics) => _academics = academics;

  void bindStudents(StudentService students) => _students = students;

  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  Future<Map<String, dynamic>> dashboardOverview(String schoolId) async {
    final approvals = await _repo.listApprovals();
    final pending = approvals.where((a) => a.status == 'PENDING').length;
    final admissions = await listAdmissions(schoolId);
    final pendingAdmissions = admissions.where((a) => a.status == 'PENDING_REVIEW').length;

    final core = _analytics != null
        ? await _analytics!.headmasterDashboardCore(schoolId)
        : <String, dynamic>{};

    final discipline = core['disciplineStatistics'] as Map<String, dynamic>? ?? {};
    final academics = core['academicStatistics'] as Map<String, dynamic>? ?? {};
    final expulsionPending = discipline['expulsionsPendingApproval'] ?? 0;
    final academicApprovals = academics['pendingAcademicApprovals'] ?? 0;

    final alerts = <Map<String, dynamic>>[
      if (pending > 0) {'title': '$pending approval(s) awaiting decision', 'type': 'APPROVAL', 'priority': 'HIGH'},
      if (pendingAdmissions > 0) {'title': '$pendingAdmissions admission(s) pending review', 'type': 'ADMISSION', 'priority': 'HIGH'},
      if (expulsionPending > 0)
        {'title': '$expulsionPending expulsion(s) pending approval', 'type': 'DISCIPLINE', 'priority': 'HIGH'},
      if (academicApprovals > 0)
        {'title': '$academicApprovals academic approval(s) pending', 'type': 'ACADEMICS', 'priority': 'MEDIUM'},
    ];

    return {
      ...core,
      'pendingApprovals': pending,
      'pendingAdmissions': pendingAdmissions,
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<Map<String, dynamic>> schoolStatistics(String schoolId) async {
    if (_analytics != null) return _analytics!.schoolStatisticsOverview(schoolId);
    return {};
  }

  Future<List<AdmissionApplication>> listAdmissions(String schoolId) async {
    final catalog = await _repo.listAdmissions();
    final students = _students;
    if (students == null) return catalog;

    final knownAdmissionNos = catalog.map((a) => a.admissionNumber).whereType<String>().toSet();
    final knownIds = catalog.map((a) => a.id).toSet();
    final merged = List<AdmissionApplication>.from(catalog);

    final summaries = await students.listStudents(schoolId: schoolId);
    for (final summary in summaries) {
      final reg = await students.getStudent(summary.id);
      if (reg == null || reg.schoolId != schoolId) continue;
      if (reg.studentStatus != 'PENDING_APPROVAL' && reg.studentStatus != 'ACTIVE') continue;
      if (knownIds.contains(reg.id) || knownAdmissionNos.contains(reg.admissionNo)) continue;
      merged.add(admissionApplicationFromStudent(reg));
    }

    merged.sort((a, b) => b.submittedDate.compareTo(a.submittedDate));
    return merged;
  }

  Future<Map<String, dynamic>> registerStudent(Map<String, dynamic> body, {HeadmasterActor? actor}) async {
    final admissionNo = _repo.nextAdmissionNumber();
    final id = body['id'] as String? ?? 'adm-${DateTime.now().millisecondsSinceEpoch}';
    final record = AdmissionApplication(
      id: id,
      applicantName: '${body['firstName'] ?? ''} ${body['lastName'] ?? ''}'.trim(),
      gender: body['gender'] as String? ?? 'MALE',
      classApplied: body['className'] as String? ?? body['class'] as String? ?? 'Form 1',
      status: 'REGISTERED',
      documentsStatus: 'COMPLETE',
      source: body['source'] as String? ?? 'HEADMASTER',
      submittedDate: DateTime.now().toIso8601String().substring(0, 10),
      admissionNumber: admissionNo,
      workflowStage: 'FEE_ASSIGNED',
    );
    await _repo.saveAdmission(record);
    Map<String, dynamic>? parentAccount;
    if (_students != null) {
      try {
        final studentId = 'st-$id';
        final outcome = await _students!.admitStudent(headmasterQuickAdmissionPayload(
          body: body,
          admissionNo: admissionNo,
          studentId: studentId,
          applicantName: record.applicantName,
          classApplied: record.classApplied,
          gender: record.gender,
        ));
        parentAccount = outcome.parentAccount?.toJson();
      } on Object {
        // Headmaster quick register still records the admission workflow when SIS validation fails.
      }
    }
    await _log(actor, 'Registered student $admissionNo', 'ADMISSIONS', '—', '${record.applicantName} · ${record.classApplied}');
    return {
      ...record.toJson(),
      'studentId': 'st-$id',
      'feeStructureAssigned': true,
      'message': 'Student registered — admission number generated',
      if (parentAccount != null) 'parentAccount': parentAccount,
    };
  }

  Future<AdmissionApplication> reviewAdmission(Map<String, dynamic> body, {HeadmasterActor? actor}) async {
    final id = body['id'] as String? ?? '';
    final decision = (body['decision'] as String? ?? 'APPROVED').toUpperCase();
    final items = await _repo.listAdmissions();
    AdmissionApplication current;
    try {
      current = items.firstWhere((a) => a.id == id);
    } catch (_) {
      final students = _students;
      if (students == null) throw StateError('Application not found');
      final reg = await students.getStudent(id);
      if (reg == null) throw StateError('Application not found');
      current = admissionApplicationFromStudent(reg);
    }

    final admissionNo = decision == 'APPROVED' && current.admissionNumber == null
        ? _repo.nextAdmissionNumber()
        : current.admissionNumber;
    final updated = current.copyWith(
      status: decision == 'APPROVED' ? 'REGISTERED' : 'REJECTED',
      admissionNumber: admissionNo,
      workflowStage: decision == 'APPROVED' ? 'CLASS_ASSIGNED' : 'REJECTED',
    );
    await _repo.saveAdmission(updated);

    final students = _students;
    if (students != null) {
      final studentId = body['studentId'] as String? ?? (id.startsWith('st-') ? id : 'st-$id');
      try {
        if (decision == 'APPROVED') {
          await students.assignAcademic(
            studentId: studentId,
            className: body['className'] as String? ?? current.classApplied,
            streamName: body['streamName'] as String? ?? body['stream'] as String? ?? 'A',
            approvedBy: actor?.userId ?? 'headmaster',
          );
        } else {
          await students.updateStudent(studentId, {'studentStatus': 'WITHDRAWN'});
        }
      } on Object {
        // Catalog admission review still succeeds when SIS record is absent.
      }
    }

    await _log(actor, 'Admission ${decision.toLowerCase()} — ${current.applicantName}', 'ADMISSIONS', current.status, updated.status);
    return updated;
  }

  Future<List<HeadmasterStudentRecord>> listStudents({
    required String schoolId,
    String? className,
    String? stream,
    String? status,
    String? academicUnit,
  }) async {
    final students = _students;
    if (students != null) {
      final summaries = await students.listStudents(schoolId: schoolId);
      var items = <HeadmasterStudentRecord>[];
      for (final summary in summaries) {
        final reg = await students.getStudent(summary.id);
        if (reg == null || reg.schoolId != schoolId) continue;
        items.add(headmasterRecordFromRegistration(reg));
      }
      if (academicUnit != null && academicUnit.isNotEmpty) {
        items = items.where((s) => classNameInAcademicUnit(s.className, academicUnit)).toList();
      }
      if (className != null && className.isNotEmpty) {
        items = items.where((s) => s.className == className).toList();
      }
      if (stream != null && stream.isNotEmpty) items = items.where((s) => s.streamName == stream).toList();
      if (status != null && status.isNotEmpty) items = items.where((s) => s.status == status).toList();
      return items;
    }
    var items = await _repo.listStudents();
    if (academicUnit != null && academicUnit.isNotEmpty) {
      items = items.where((s) => classNameInAcademicUnit(s.className, academicUnit)).toList();
    }
    if (className != null && className.isNotEmpty) items = items.where((s) => s.className == className).toList();
    if (stream != null && stream.isNotEmpty) items = items.where((s) => s.streamName == stream).toList();
    if (status != null && status.isNotEmpty) items = items.where((s) => s.status == status).toList();
    return items;
  }

  Future<HeadmasterStudentRecord> studentAction(Map<String, dynamic> body, {HeadmasterActor? actor}) async {
    final id = body['id'] as String? ?? '';
    final action = (body['action'] as String? ?? '').toUpperCase();
    final students = _students;
    if (students != null) {
      final current = await students.getStudent(id);
      if (current == null) throw StateError('Student not found');
      final newStatus = studentStatusFromHeadmasterAction(action, currentStatus: current.studentStatus);
      StudentRegistration updated;
      if (action == 'PROMOTE') {
        updated = await students.transferStudent(
          studentId: id,
          className: body['newClass'] as String? ?? current.className,
          streamName: body['newStream'] as String? ?? current.streamName,
          transferredBy: actor?.userId ?? 'headmaster',
          reason: 'HEADMASTER_PROMOTE',
        );
      } else {
        updated = await students.updateStudent(id, {'studentStatus': newStatus});
      }
      await _log(actor, '$action — ${current.fullName}', 'STUDENTS', current.studentStatus, updated.studentStatus);
      return headmasterRecordFromRegistration(updated);
    }
    final items = await _repo.listStudents();
    final current = items.firstWhere((s) => s.id == id, orElse: () => throw StateError('Student not found'));
    final newStatus = switch (action) {
      'SUSPEND' => 'SUSPENDED',
      'WITHDRAW' => 'WITHDRAWN',
      'RE_ADMIT' => 'ACTIVE',
      'ACTIVATE' => 'ACTIVE',
      'PROMOTE' => current.status,
      _ => current.status,
    };
    final updated = current.copyWith(
      status: newStatus,
      className: body['newClass'] as String? ?? current.className,
      streamName: body['newStream'] as String? ?? current.streamName,
    );
    await _repo.saveStudent(updated);
    await _log(actor, '$action — ${current.fullName}', 'STUDENTS', current.status, newStatus);
    return updated;
  }

  Future<Map<String, dynamic>> academicsOverview(String schoolId) async {
    if (_analytics != null) return _analytics!.headmasterAcademicsOverview(schoolId);
    return {'classResults': [], 'schoolPerformance': {}, 'examStatistics': {}};
  }

  Future<Map<String, dynamic>> staffOverview(String schoolId, {String? academicUnit}) async {
    if (_analytics != null) {
      return _analytics!.headmasterStaffOverview(
        schoolId,
        academicUnit: academicUnit,
        staffUnits: _staffUnits,
        users: _users,
      );
    }
    return {'teachers': [], 'attendanceToday': {}};
  }

  Future<Map<String, dynamic>> disciplineOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterDisciplineOverview(schoolId)
        : <String, dynamic>{'cases': <dynamic>[], 'warnings': 0, 'expulsionsPending': 0};
    final expulsions = _discipline != null
        ? (await _discipline!.listExpulsions()).map((e) => e.toJson()).toList()
        : const <Map<String, dynamic>>[];
    final pendingExpulsions = expulsions.where((e) => '${e['status'] ?? ''}'.toUpperCase() == 'PENDING').length;
    final basePending = (base['expulsionsPending'] as num?)?.toInt() ?? 0;
    return {
      ...base,
      'expulsions': expulsions,
      'expulsionsPending': pendingExpulsions > basePending ? pendingExpulsions : basePending,
    };
  }

  Future<Map<String, dynamic>> decideExpulsion(
    String schoolId, {
    required String expulsionId,
    required bool approve,
    required HeadmasterActor actor,
    String? notes,
  }) async {
    final svc = _discipline;
    if (svc == null) {
      throw StateError('Discipline service is not bound');
    }
    final decided = await svc.decideExpulsion(
      expulsionId: expulsionId,
      approve: approve,
      decidedBy: '${actor.displayName} (${actor.userId})',
      notes: notes,
      schoolId: schoolId,
    );
    return decided.toJson();
  }

  Future<Map<String, dynamic>> sendCommunication(Map<String, dynamic> body, {HeadmasterActor? actor}) async {
    final channel = (body['channel'] ?? 'EMAIL').toString().toUpperCase();
    final recipient = (body['recipient'] ?? '').toString();
    final subject = (body['subject'] ?? 'School communication').toString();
    final message = (body['message'] ?? body['body'] ?? '').toString();
    final schoolId = TenantSchoolScope.resolveSchoolId(Institution.id);

    if (recipient.isEmpty) {
      return {'status': 'SKIPPED', 'reason': 'No recipient specified'};
    }

    final delivery = _messageDelivery;
    if (delivery == null) {
      return {
        'status': 'LOGGED',
        'channel': channel,
        'recipient': recipient,
        'subject': subject,
        'sentDate': DateTime.now().toIso8601String(),
      };
    }

    final result = await delivery.send(
      schoolId: schoolId,
      channel: channel == 'SMS' ? 'SMS' : 'EMAIL',
      recipient: recipient,
      subject: subject,
      body: message,
    );
    return {
      'status': result['status'],
      'channel': channel,
      'recipient': recipient,
      'subject': subject,
      'messageId': result['id'],
      'sentDate': DateTime.now().toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> hostelOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterOperationsOverview(schoolId, 'hostel')
        : <String, dynamic>{};
    return {...base, 'reportFrom': 'Head Matron / Patron'};
  }

  Future<Map<String, dynamic>> securityOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterOperationsOverview(schoolId, 'security')
        : <String, dynamic>{};
    return {...base, 'reportFrom': 'Head of Security'};
  }

  Future<Map<String, dynamic>> healthOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterOperationsOverview(schoolId, 'health')
        : <String, dynamic>{};
    return {...base, 'reportFrom': 'School Doctor / Nurse'};
  }

  Future<Map<String, dynamic>> transportOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterOperationsOverview(schoolId, 'transport')
        : <String, dynamic>{};
    return {...base, 'reportFrom': 'Head Driver'};
  }

  Future<Map<String, dynamic>> kitchenOverview(String schoolId) async {
    final base = _analytics != null
        ? await _analytics!.headmasterOperationsOverview(schoolId, 'kitchen')
        : <String, dynamic>{};
    return {...base, 'reportFrom': 'Head Chef'};
  }

  Future<List<HeadmasterApproval>> listApprovals() => _repo.listApprovals();

  Future<List<ReportCard>> listPendingReportCards() async {
    final academics = _academics;
    if (academics == null) return [];
    return academics.listReportCards(status: 'PENDING_HEADMASTER');
  }

  Future<List<ReportCard>> approveAllPendingReportCards({
    String? className,
    String? term,
    HeadmasterActor? actor,
  }) async {
    final academics = _academics;
    if (academics == null) throw StateError('Academic service unavailable');
    return academics.approveAllPendingReportCards(
      className: className,
      term: term,
      approvedBy: actor?.displayName,
    );
  }

  Future<HeadmasterApproval> decideApproval(Map<String, dynamic> body, {HeadmasterActor? actor}) async {
    final id = body['id'] as String? ?? '';
    final decision = (body['decision'] as String? ?? 'APPROVED').toUpperCase();
    final comment = body['comment'] as String? ?? '';
    final items = await _repo.listApprovals();
    final current = items.firstWhere((a) => a.id == id, orElse: () => throw StateError('Approval not found'));

    if (id.startsWith(AcademicStructureService.reportCardApprovalPrefix) && _academics != null) {
      final reportCardId = id.substring(AcademicStructureService.reportCardApprovalPrefix.length);
      if (decision == 'APPROVED') {
        await _academics!.approveReportCardRelease(reportCardId, approvedBy: actor?.displayName);
      } else {
        await _academics!.rejectReportCardRelease(reportCardId, rejectedBy: actor?.displayName);
      }
    }

    final updated = current.copyWith(status: decision == 'APPROVED' ? 'APPROVED' : 'REJECTED');
    await _repo.saveApproval(updated);
    await _log(actor, '$decision — ${current.title}${comment.isNotEmpty ? ' ($comment)' : ''}', 'APPROVALS', 'PENDING', updated.status);
    return updated;
  }

  Future<Map<String, dynamic>> reports() async => {
        'studentReports': ['Enrollment Report', 'Admission Report', 'Transfer Report', 'Gender Distribution Report'],
        'academicReports': ['School Performance Report', 'Exam Analysis', 'Promotion Report'],
        'staffReports': ['Attendance Report', 'Leave Report'],
        'disciplineReports': ['Suspension Report', 'Incident Report'],
        'operationalReports': ['Security Report', 'Hostel Report', 'Medical Report', 'Transport Report'],
        'exportFormats': ['PDF', 'Excel', 'CSV'],
      };

  Future<Map<String, dynamic>> exportReport({
    required String schoolId,
    required String reportType,
    required String format,
  }) async {
    final letterhead = _brandingService != null && schoolId.isNotEmpty
        ? (await _brandingService!.buildDocumentExportContext(schoolId)).letterhead
        : null;
    final rows = [
      {'metric': 'Report', 'value': reportType},
      {'metric': 'Generated', 'value': DateTime.now().toIso8601String()},
      {'metric': 'School', 'value': letterhead?.schoolName ?? 'School'},
    ];
    return _export.executiveReport(
      title: 'Headmaster — $reportType',
      rows: rows,
      format: format,
      letterhead: letterhead,
    );
  }

  Future<List<HeadmasterAuditLog>> listAuditLogs() => _repo.listAuditLogs();

  Future<void> _log(HeadmasterActor? actor, String action, String module, String prev, String next) async {
    final userName = actor?.displayName ?? actor?.userId ?? 'Headmaster';
    await _repo.appendAuditLog(HeadmasterAuditLog(
      id: 'al-${DateTime.now().millisecondsSinceEpoch}',
      userName: userName,
      action: action,
      module: module,
      timestamp: DateTime.now().toIso8601String().substring(0, 16).replaceFirst('T', ' '),
      previousValue: prev,
      newValue: next,
    ));
  }
}
