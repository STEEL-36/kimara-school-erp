import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/gate_pass.dart';
import 'package:school_erp_server/src/models/medical_leave_review.dart';
import 'dart:async';

import 'package:school_erp_server/src/automation/automation_event_bus.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/models/student_leave.dart';
import 'package:school_erp_server/src/models/student_leave_enums.dart';
import 'package:school_erp_server/src/models/student_summary.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/gate_pass_export.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/workflows/workflow_stage.dart';

class StudentLeaveService {
  StudentLeaveService(
    this._leaveRepo,
    this._students,
    this._workflowActions, {
    SchoolBrandingService? brandingService,
    GatePassExport? gatePassExport,
  })  : _brandingService = brandingService,
        _gatePassExport = gatePassExport ?? GatePassExport();

  final StudentLeaveRepository _leaveRepo;
  final StudentService _students;
  final WorkflowActionService _workflowActions;
  final SchoolBrandingService? _brandingService;
  final GatePassExport _gatePassExport;

  StudentLeaveRepository get leaveRepo => _leaveRepo;

  Future<Map<String, dynamic>> createLeave(String parentUserId, Map<String, dynamic> body, {String? schoolId}) async {
    final studentId = body['studentId'] as String? ?? '';
    final summaries = await _students.listStudentsForParent(parentUserId);
    StudentSummary? student;
    for (final s in summaries) {
      if (s.id == studentId) {
        student = s;
        break;
      }
    }
    if (student == null) throw StateError('Student not linked to this parent account');

    final reason = (body['reason'] as String? ?? 'OTHER').toUpperCase();
    final leaveMode = ((body['leaveMode'] as String?)?.toUpperCase()) ??
        (student.studentType == 'BOARDING' ? 'BOARDING' : 'DAY_SCHOLAR');
    final isBoarding = leaveMode == 'BOARDING';
    final isMedical = LeaveReason.isMedical(reason);
    final workflowType = WorkflowEngine.leaveWorkflowType(isBoarding: isBoarding, isMedical: isMedical);

    final leaveId = 'leave-${DateTime.now().millisecondsSinceEpoch}';
    final workflowRequestId = 'wf-$leaveId';

    await _workflowActions.createRequest(
      requestId: workflowRequestId,
      workflowType: workflowType,
      studentId: studentId,
      requesterUserId: parentUserId,
      schoolId: schoolId,
    );

    // Parent submits → advance to class teacher review
    await _workflowActions.addAction(
      requestId: workflowRequestId,
      actorUserId: parentUserId,
      actorRole: ErpRole.parent,
      actionType: 'REVIEW',
      workflowType: workflowType,
      notes: 'Leave request submitted',
      schoolId: schoolId,
    );

    final stage = await _workflowActions.currentStage(requestId: workflowRequestId, workflowType: workflowType);

    final leave = StudentLeaveRequest(
      id: leaveId,
      studentId: studentId,
      studentName: student.fullName,
      admissionNumber: student.admissionNo,
      classLabel: '${student.className} ${student.streamName}'.trim(),
      parentUserId: parentUserId,
      leaveMode: leaveMode,
      reason: reason,
      details: (body['details'] ?? body['notes'] ?? '') as String? ?? '',
      departureDate: (body['departureDate'] ?? body['startDate'] ?? '') as String? ?? '',
      returnDate: (body['returnDate'] ?? body['endDate'] ?? '') as String? ?? '',
      guardianCollectingStudent: body['guardianCollectingStudent'] as String?,
      attachments: (body['attachments'] as List<dynamic>? ?? []).map((e) => '$e').toList(),
      workflowRequestId: workflowRequestId,
      workflowType: workflowType.name,
      currentStage: stage?.name ?? WorkflowStage.classTeacherReview.name,
      status: 'PENDING',
      createdAt: DateTime.now().toUtc().toIso8601String(),
      schoolId: schoolId,
    );

    await _leaveRepo.save(leave);
    await _audit(schoolId, leave.id, 'CREATE', parentUserId, 'Parent submitted leave request');
    return leave.toJson();
  }

  Future<List<Map<String, dynamic>>> listForParent(String parentUserId, {String? schoolId}) async {
    final items = await _leaveRepo.listForParent(parentUserId, schoolId: schoolId);
    return _syncStages(items);
  }

  Future<List<Map<String, dynamic>>> listForSchool(String schoolId, {String? status, String? leaveMode}) async {
    var items = await _leaveRepo.listAll(schoolId: schoolId);
    if (status != null) items = items.where((l) => l.status == status).toList();
    if (leaveMode != null) items = items.where((l) => l.leaveMode == leaveMode).toList();
    return _syncStages(items);
  }

  Future<List<Map<String, dynamic>>> listPendingForRole(ErpRole role, {String? schoolId}) async {
    final all = await _leaveRepo.listAll(schoolId: schoolId);
    final synced = await _syncStages(all);
    return synced.where((l) {
      final stage = l['currentStage'] as String? ?? '';
      final status = l['status'] as String? ?? '';
      return _roleHandlesStage(role, stage) && (status == 'PENDING' || status == 'UNDER_REVIEW');
    }).toList();
  }

  Future<Map<String, dynamic>> dashboardCounts(ErpRole role) async {
    final pending = await listPendingForRole(role);
    return {'pendingLeaveRequests': pending.length};
  }

  Future<Map<String, dynamic>> getLeave(String id) async {
    final leave = await _leaveRepo.getById(id);
    if (leave == null) throw StateError('Leave request not found');
    final synced = await _syncOne(leave);
    return getLeaveDetail(synced);
  }

  Future<Map<String, dynamic>> getLeaveDetail(StudentLeaveRequest leave) async {
    final workflowType = WorkflowType.values.byName(leave.workflowType);
    final actions = await _workflowActions.listActions(requestId: leave.workflowRequestId);
    final route = await _workflowHistory(leave, workflowType);
    final medical = await _leaveRepo.getMedicalReview(leave.id);
    Map<String, dynamic>? gatePass;
    if (leave.gatePassNumber != null && leave.gatePassNumber!.isNotEmpty) {
      gatePass = GatePass.fromLeave(leave.toJson(), approvedBy: leave.approvedBy ?? '').toJson();
    }
    return {
      ...leave.toJson(),
      'workflowHistory': route,
      'approvalHistory': actions,
      if (medical != null) 'medicalReview': medical.toJson(),
      if (gatePass != null) 'gatePass': gatePass,
    };
  }

  Future<List<Map<String, dynamic>>> listGatePasses({String? schoolId, String? status}) async {
    final all = await _leaveRepo.listAll(schoolId: schoolId);
    final passes = all
        .where((l) => l.gatePassNumber != null && l.gatePassNumber!.isNotEmpty)
        .where((l) => status == null || l.gatePassStatus == status)
        .map((l) => GatePass.fromLeave(l.toJson(), approvedBy: l.approvedBy ?? '').toJson())
        .toList();
    return passes;
  }

  Future<Map<String, dynamic>> exportGatePass(String leaveId) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');
    if (leave.gatePassNumber == null || leave.gatePassNumber!.isEmpty) {
      throw StateError('Gate pass has not been issued for this leave request');
    }
    final gatePass = GatePass.fromLeave(leave.toJson(), approvedBy: leave.approvedBy ?? '').toJson();
    final schoolId = leave.schoolId ?? '';
    final ctx = _brandingService != null && schoolId.isNotEmpty
        ? await _brandingService.buildDocumentExportContext(schoolId)
        : null;
    return _gatePassExport.exportGatePass(
      gatePass: gatePass,
      letterhead: ctx?.letterhead ?? ExportLetterhead.defaults(),
      documentBranding: ctx?.documents,
    );
  }

  Future<Map<String, dynamic>> submitMedicalReview({
    required String leaveId,
    required String doctorUserId,
    required Map<String, dynamic> body,
  }) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');
    if (!LeaveReason.isMedical(leave.reason)) throw StateError('Not a medical leave request');

    final review = MedicalLeaveReview(
      id: 'mlr-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: leave.schoolId ?? '',
      leaveRequestId: leaveId,
      doctorUserId: doctorUserId,
      findings: body['findings'] as String? ?? '',
      recommendation: (body['recommendation'] as String? ?? 'ESCALATE').toUpperCase(),
      medicalReportUrl: body['medicalReportUrl'] as String? ?? '',
      escalate: body['escalate'] as bool? ?? false,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _leaveRepo.saveMedicalReview(review);

    var updated = leave.copyWith(medicalReviewId: review.id);
    await _leaveRepo.save(updated);
    await _audit(leave.schoolId, leaveId, 'MEDICAL_REVIEW', doctorUserId, review.findings);

    final rec = review.recommendation;
    if (rec == 'REJECT') {
      return reviewLeave(leaveId: leaveId, actorUserId: doctorUserId, actorRole: ErpRole.schoolDoctor, actionType: 'REJECT', notes: review.findings);
    }
    return reviewLeave(
      leaveId: leaveId,
      actorUserId: doctorUserId,
      actorRole: ErpRole.schoolDoctor,
      actionType: rec == 'APPROVE' ? 'FINAL_APPROVE' : 'REVIEW',
      notes: review.findings,
    );
  }

  Future<Map<String, dynamic>> recordGateExit({
    required String leaveId,
    required String actorUserId,
    required ErpRole actorRole,
    String? guardianVerified,
  }) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');
    final allowed = {ErpRole.securityGuard, ErpRole.headSecurity};
    if (!allowed.contains(actorRole)) throw StateError('Security role required');

    final now = DateTime.now().toUtc().toIso8601String();
    var updated = leave.copyWith(
      gatePassStatus: GatePassStatus.released.apiCode,
      status: LeaveStatus.studentReleased.apiCode,
      exitRecordedAt: now,
      notifications: [
        ...leave.notifications,
        _notify('Student exited campus — gate pass ${leave.gatePassNumber}', 'PARENT', leave.id),
      ],
    );
    await _leaveRepo.save(updated);
    await _audit(leave.schoolId, leaveId, 'GATE_EXIT', actorUserId, guardianVerified ?? '');

    if (leave.leaveMode == 'BOARDING') {
      updated = await _onStudentReleased(updated);
    }
    return updated.toJson();
  }

  Future<Map<String, dynamic>> closeDayScholarLeave({
    required String leaveId,
    required String actorUserId,
    required ErpRole actorRole,
  }) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');
    if (leave.leaveMode != 'DAY_SCHOLAR') throw StateError('Use boarding return flow for boarding students');
    if (actorRole != ErpRole.classTeacher) throw StateError('Class teacher confirms day scholar return');

    final now = DateTime.now().toUtc().toIso8601String();
    final updated = leave.copyWith(
      status: LeaveStatus.closed.apiCode,
      currentStage: WorkflowStage.completed.name,
      actualReturnDate: now,
      attendanceMarked: true,
      attendanceStatus: 'PRESENT',
      notifications: [
        ...leave.notifications,
        _notify('Student returned — leave closed', 'PARENT', leave.id),
      ],
    );
    await _leaveRepo.save(updated);
    await _audit(leave.schoolId, leaveId, 'DAY_SCHOLAR_RETURN', actorUserId, '');
    return updated.toJson();
  }

  Future<Map<String, dynamic>> reports({
    String? schoolId,
    String? reportType,
  }) async {
    final all = await _syncStages(await _leaveRepo.listAll(schoolId: schoolId));
    Iterable<Map<String, dynamic>> filtered = all;
    if (reportType == 'medical') {
      filtered = all.where((l) => LeaveReason.isMedical(l['reason'] as String?));
    } else if (reportType == 'boarding') {
      filtered = all.where((l) => l['leaveMode'] == 'BOARDING');
    } else if (reportType == 'rejected') {
      filtered = all.where((l) => l['status'] == 'REJECTED');
    }
    return {
      'reportType': reportType ?? 'all',
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'items': filtered.toList(),
      'summary': {
        'total': filtered.length,
        'approved': filtered.where((l) => l['status'] == 'APPROVED' || l['status'] == 'CLOSED').length,
        'rejected': filtered.where((l) => l['status'] == 'REJECTED').length,
        'pending': filtered.where((l) => l['status'] == 'PENDING' || l['status'] == 'UNDER_REVIEW').length,
      },
    };
  }

  Future<Map<String, dynamic>> reviewLeave({
    required String leaveId,
    required String actorUserId,
    required ErpRole actorRole,
    required String actionType,
    String? notes,
  }) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');

    final workflowType = WorkflowType.values.byName(leave.workflowType);
    final result = await _workflowActions.addAction(
      requestId: leave.workflowRequestId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      actionType: actionType,
      workflowType: workflowType,
      notes: notes,
      schoolId: leave.schoolId,
    );
    if (result['error'] != null) return result;

    final priorStage = leave.currentStage;
    var updated = await _syncOne(leave);
    final action = actionType.toUpperCase();

    final headmasterApproved = action == 'FINAL_APPROVE' ||
        (priorStage == WorkflowStage.headmasterApproval.name &&
            action == 'REVIEW' &&
            updated.currentStage == WorkflowStage.completed.name);

    if (headmasterApproved &&
        updated.status != 'APPROVED' &&
        updated.status != 'CLOSED' &&
        updated.status != 'REJECTED') {
      updated = await _onApproved(updated, workflowType, actorUserId: actorUserId);
    }

    if (action == 'REVIEW' && priorStage == WorkflowStage.securityClearance.name && leave.leaveMode == 'BOARDING') {
      updated = await _onStudentReleased(updated);
    }

    if (action == 'REJECT') {
      updated = updated.copyWith(
        status: LeaveStatus.rejected.apiCode,
        currentStage: WorkflowStage.rejected.name,
        notifications: [...updated.notifications, _notify('Leave request rejected', 'PARENT', leave.id)],
      );
      await _leaveRepo.save(updated);
      await _audit(leave.schoolId, leaveId, 'REJECT', actorUserId, notes ?? '');
    } else {
      await _audit(leave.schoolId, leaveId, action, actorUserId, notes ?? '');
    }

    return {...result, 'leave': (await getLeaveDetail(updated))};
  }

  Future<Map<String, dynamic>> recordReturn({
    required String leaveId,
    required ErpRole actorRole,
    required String actorUserId,
  }) async {
    final leave = await _leaveRepo.getById(leaveId);
    if (leave == null) throw StateError('Leave request not found');
    if (leave.leaveMode != 'BOARDING') throw StateError('Return workflow applies to boarding students only');

    final allowed = {ErpRole.securityGuard, ErpRole.headSecurity, ErpRole.headBoarding, ErpRole.boardingGuardian};
    if (!allowed.contains(actorRole)) throw StateError('Role cannot record student return');

    final notifications = [...leave.notifications];
    if (actorRole == ErpRole.securityGuard || actorRole == ErpRole.headSecurity) {
      notifications.add(_notify('Security verified student return', 'SECURITY', leave.id));
    }
    if (actorRole == ErpRole.headBoarding || actorRole == ErpRole.boardingGuardian) {
      notifications.add(_notify('Matron confirmed hostel return — attendance reactivated', 'HOSTEL', leave.id));
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final updated = leave.copyWith(
      gatePassStatus: GatePassStatus.returned.apiCode,
      status: LeaveStatus.closed.apiCode,
      currentStage: WorkflowStage.completed.name,
      actualReturnDate: now,
      attendanceMarked: true,
      attendanceStatus: 'PRESENT',
      notifications: notifications,
    );
    await _leaveRepo.save(updated);
    await _audit(leave.schoolId, leaveId, 'BOARDING_RETURN', actorUserId, '');
    return updated.toJson();
  }

  Future<StudentLeaveRequest> _onApproved(StudentLeaveRequest leave, WorkflowType workflowType, {String? actorUserId}) async {
    final isBoarding = leave.leaveMode == 'BOARDING';
    final isMedical = LeaveReason.isMedical(leave.reason);
    final now = DateTime.now().toUtc().toIso8601String();
    final notifications = <Map<String, dynamic>>[
      _notify('Leave approved for ${leave.studentName}', 'PARENT', leave.id),
      _notify('Approved absence recorded — ${leave.departureDate} to ${leave.returnDate}', 'CLASS_TEACHER', leave.id),
    ];

    if (!isMedical || isBoarding) {
      notifications.add(_notify('Attendance exemption recorded', 'ACADEMIC_MASTER', leave.id));
    }
    if (isMedical) {
      notifications.add(_notify('Medical leave approved — prepare summary & follow-up', 'SCHOOL_DOCTOR', leave.id));
      notifications.add(_notify('Medical report & treatment instructions sent to parent', 'PARENT', leave.id));
    }
    if (isBoarding) {
      final gatePass = 'GP-${DateTime.now().millisecondsSinceEpoch % 100000}';
      notifications.addAll([
        _notify('Approved boarding leave — prepare student release', 'HEAD_MATRON', leave.id),
        _notify('Verify hostel checkout & belongings', 'MATRON', leave.id),
        _notify('Generate gate pass $gatePass', 'HEAD_SECURITY', leave.id),
        _notify('Gate pass $gatePass — authorize exit at gate', 'SECURITY_GUARD', leave.id),
      ]);
      final updated = leave.copyWith(
        gatePassNumber: gatePass,
        gatePassStatus: GatePassStatus.pendingExit.apiCode,
        status: LeaveStatus.approved.apiCode,
        attendanceMarked: true,
        attendanceStatus: 'APPROVED_LEAVE',
        approvedBy: actorUserId,
        approvedAt: now,
        notifications: notifications,
      );
      await _leaveRepo.save(updated);
      _emitLeaveApproved(updated);
      return updated;
    }

    final updated = leave.copyWith(
      status: LeaveStatus.approved.apiCode,
      currentStage: WorkflowStage.completed.name,
      attendanceMarked: true,
      attendanceStatus: 'APPROVED_LEAVE',
      approvedBy: actorUserId,
      approvedAt: now,
      notifications: [
        ...notifications,
        ...await _dayTransportNotifications(leave),
      ],
    );
    await _leaveRepo.save(updated);
    _emitLeaveApproved(updated);
    return updated;
  }

  Future<List<Map<String, dynamic>>> _dayTransportNotifications(StudentLeaveRequest leave) async {
    final student = await _students.getStudent(leave.studentId);
    if (student == null || !student.transportRequired) return const [];
    final route = (student.assignedTransportRoute ?? student.route ?? '').trim();
    final vehicle = (student.assignedTransportVehicle ?? '').trim();
    final driver = (student.assignedTransportDriver ?? '').trim();
    final pickup = (student.assignedTransportPickupPoint ?? student.pickupPoint ?? '').trim();
    final routeSummary = [
      if (route.isNotEmpty) route,
      if (vehicle.isNotEmpty) vehicle,
      if (pickup.isNotEmpty) 'Stop: $pickup',
    ].join(' · ');
    final contextSuffix = routeSummary.isEmpty ? '' : ' ($routeSummary)';
    final dates = '${leave.departureDate} to ${leave.returnDate}';
    return [
      {
        ..._notify(
          'Approved day-scholar leave: ${leave.studentName}$contextSuffix — $dates',
          'DRIVER',
          leave.id,
        ),
        if (driver.isNotEmpty) 'driverName': driver,
        if (vehicle.isNotEmpty) 'vehicle': vehicle,
        if (route.isNotEmpty) 'route': route,
        if (pickup.isNotEmpty) 'pickupPoint': pickup,
      },
      {
        ..._notify(
          'Day-scholar transport leave approved: ${leave.studentName}$contextSuffix'
          '${driver.isNotEmpty ? " · Driver: $driver" : ""} — $dates',
          'HEAD_DRIVER',
          leave.id,
        ),
        if (driver.isNotEmpty) 'driverName': driver,
        if (vehicle.isNotEmpty) 'vehicle': vehicle,
        if (route.isNotEmpty) 'route': route,
        if (pickup.isNotEmpty) 'pickupPoint': pickup,
      },
    ];
  }

  void _emitLeaveApproved(StudentLeaveRequest leave) {
    unawaited(AutomationEventBus.emit(
      schoolId: leave.schoolId ?? 'sch-1',
      trigger: AutomationTrigger.leaveRequestApproved,
      sourceModule: 'student_leave',
      context: {
        'leaveId': leave.id,
        'studentId': leave.studentId,
        'studentName': leave.studentName,
        'leaveType': leave.leaveType,
        'departureDate': leave.departureDate,
        'returnDate': leave.returnDate,
      },
    ));
  }

  Future<StudentLeaveRequest> _onStudentReleased(StudentLeaveRequest leave) async {
    final updated = leave.copyWith(
      gatePassStatus: GatePassStatus.released.apiCode,
      status: LeaveStatus.studentReleased.apiCode,
      notifications: [
        ...leave.notifications,
        _notify('Student released — gate pass ${leave.gatePassNumber} verified', 'PARENT', leave.id),
      ],
    );
    await _leaveRepo.save(updated);
    return updated;
  }

  Future<List<Map<String, dynamic>>> _syncStages(List<StudentLeaveRequest> items) async {
    final out = <Map<String, dynamic>>[];
    for (final l in items) {
      out.add((await _syncOne(l)).toJson());
    }
    return out;
  }

  Future<StudentLeaveRequest> _syncOne(StudentLeaveRequest leave) async {
    final workflowType = WorkflowType.values.byName(leave.workflowType);
    final stage = await _workflowActions.currentStage(
      requestId: leave.workflowRequestId,
      workflowType: workflowType,
    );
    if (stage == null) return leave;
    final wf = await _workflowActions.getRequest(leave.workflowRequestId);
    final status = wf?['status'] as String? ?? leave.status;
    var mappedStatus = leave.status;
    if (status == 'REJECTED') {
      mappedStatus = LeaveStatus.rejected.apiCode;
    } else if (stage != WorkflowStage.completed && stage != WorkflowStage.parentRequest) {
      mappedStatus = LeaveStatus.underReview.apiCode;
    } else if (stage == WorkflowStage.completed && leave.status == 'PENDING') {
      mappedStatus = LeaveStatus.underReview.apiCode;
    }

    final updated = leave.copyWith(
      status: mappedStatus,
      currentStage: stage.name,
    );
    await _leaveRepo.save(updated);
    return updated;
  }

  Future<List<Map<String, dynamic>>> _workflowHistory(
    StudentLeaveRequest leave,
    WorkflowType workflowType,
  ) async {
    final actions = await _workflowActions.listActions(requestId: leave.workflowRequestId);
    final completedStages = <String>{};
    for (final a in actions) {
      completedStages.add(a['stage'] as String? ?? a['actorRole'] as String? ?? '');
    }

    final labels = <Map<String, dynamic>>[
      {'stage': 'parentRequest', 'label': 'Parent submitted', 'done': true},
    ];

    void addStage(String stage, String label) {
      final done = actions.any((a) => (a['notes'] as String? ?? '').isNotEmpty) ||
          leave.currentStage == stage ||
          _stageIndex(leave.currentStage) > _stageIndex(stage);
      labels.add({'stage': stage, 'label': label, 'done': done, 'pending': !done && leave.currentStage == stage});
    }

    addStage('classTeacherReview', 'Class teacher');
    if (!LeaveReason.isMedical(leave.reason)) {
      addStage('academicMasterReview', 'Academic master');
    } else {
      addStage('healthReview', 'School doctor');
    }
    if (leave.leaveMode == 'BOARDING') {
      addStage('boardingGuardianReview', 'Head matron');
    }
    addStage('headmasterApproval', 'Headmaster');
    if (leave.leaveMode == 'BOARDING') {
      addStage('securityClearance', 'Security clearance');
    }

    return labels;
  }

  int _stageIndex(String stage) {
    const order = [
      'parentRequest',
      'classTeacherReview',
      'academicMasterReview',
      'healthReview',
      'boardingGuardianReview',
      'headmasterApproval',
      'securityClearance',
      'completed',
    ];
    return order.indexOf(stage);
  }

  Future<void> _audit(String? schoolId, String leaveId, String action, String actorId, String detail) async {
    await _leaveRepo.addAudit(schoolId ?? '', {
      'leaveId': leaveId,
      'action': action,
      'actorId': actorId,
      'detail': detail,
    });
  }

  bool _roleHandlesStage(ErpRole role, String stageName) {
    final stage = WorkflowStage.values.where((s) => s.name == stageName).firstOrNull;
    if (stage == null) return false;
    return switch (stage) {
      WorkflowStage.classTeacherReview => role == ErpRole.classTeacher,
      WorkflowStage.academicMasterReview => role == ErpRole.academicMaster,
      WorkflowStage.healthReview => {ErpRole.schoolDoctor, ErpRole.schoolNurse, ErpRole.healthOfficer}.contains(role),
      WorkflowStage.headmasterApproval => role == ErpRole.headmaster,
      WorkflowStage.securityClearance => {ErpRole.headSecurity, ErpRole.securityGuard, ErpRole.securityOfficer}.contains(role),
      WorkflowStage.boardingGuardianReview => {ErpRole.headBoarding, ErpRole.boardingGuardian}.contains(role),
      _ => false,
    };
  }

  Map<String, dynamic> _notify(String message, String recipient, String leaveId) => {
        'message': message,
        'recipient': recipient,
        'leaveId': leaveId,
        'sentAt': DateTime.now().toUtc().toIso8601String(),
      };
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final it = iterator;
    if (it.moveNext()) return it.current;
    return null;
  }
}
