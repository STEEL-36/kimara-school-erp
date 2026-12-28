import 'package:school_erp_server/src/models/head_security.dart';
import 'package:school_erp_server/src/repositories/head_security_repository.dart';
import 'package:school_erp_server/src/repositories/security_guard_repository.dart';

class SecurityGuardService {
  SecurityGuardService(this._securityRepo, this._guardRepo);

  final HeadSecurityRepository _securityRepo;
  final SecurityGuardRepository _guardRepo;

  Future<Map<String, dynamic>> dashboardOverview(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) {
      return {'error': 'No security guard assignment found for this account.'};
    }

    final staff = ctx.staff;
    final rosters = await _securityRepo.listRosters();
    final visitors = await _securityRepo.listVisitors();
    final vehicles = await _securityRepo.listVehicles();
    final incidents = await _securityRepo.listIncidents();
    final studentExits = await _securityRepo.listStudentExits();
    final communications = await _securityRepo.listCommunications();
    final equipment = await _securityRepo.listEquipment();

    final myRosters = rosters.where((r) => r.guardName == staff.fullName).toList();
    final today = DateTime.now().toIso8601String().split('T').first;
    final todayVisitors = visitors
        .where((v) => v.entryTime.contains(today) || v.status == 'ON_CAMPUS')
        .length;
    final vehiclesToday = vehicles.length;
    final openIncidents = incidents.where((i) => i.status == 'OPEN' || i.status == 'UNDER_INVESTIGATION').length;
    final pendingExits = studentExits.where((s) => s.status == 'OUT').length;

    final alerts = <Map<String, dynamic>>[];
    if (incidents.any((i) => i.incidentCategory == 'MISSING_STUDENT' && i.status != 'CLOSED')) {
      alerts.add({'title': 'Missing student alert — assist with search', 'type': 'MISSING_STUDENT', 'priority': 'HIGH'});
    }
    if (incidents.any((i) => i.incidentCategory == 'TRESPASSING' && i.status != 'CLOSED')) {
      alerts.add({'title': 'Suspicious activity reported — increased vigilance', 'type': 'SUSPICIOUS_ACTIVITY', 'priority': 'HIGH'});
    }
    for (final c in communications.where((c) => c.communicationType == 'SECURITY_ALERT' || c.communicationType == 'EMERGENCY')) {
      alerts.add({'title': c.subject, 'type': c.communicationType, 'priority': 'HIGH', 'message': c.message});
    }
    if (equipment.any((e) => e.assignedTo == staff.fullName && e.status != 'OPERATIONAL')) {
      alerts.add({'title': 'Equipment issue on assigned gear', 'type': 'EQUIPMENT', 'priority': 'MEDIUM'});
    }

    final shiftTime = staff.shift == 'NIGHT' ? '18:00 – 06:00' : '06:00 – 18:00';
    final patrolSchedule = myRosters.isNotEmpty
        ? myRosters.map((r) => '${r.patrolArea} (${r.shift})').join(', ')
        : staff.dutyAssignment;
    final instructions = await _guardRepo.instructionsForStaff(staff.id);

    return {
      'todaysDuties': {
        'assignedPost': staff.dutyAssignment,
        'shiftTime': shiftTime,
        'patrolSchedule': patrolSchedule,
        'specialInstructions': instructions,
      },
      'securitySummary': {
        'visitorsToday': todayVisitors,
        'vehiclesCheckedIn': vehiclesToday,
        'studentExitRequests': pendingExits,
        'openIncidents': openIncidents,
      },
      'alerts': alerts,
      'notifications': alerts,
      'assignment': staff.toJson(),
      'rosters': myRosters.map((r) => r.toJson()).toList(),
      'emergencyContacts': await _guardRepo.emergencyContacts(),
    };
  }

  Future<Map<String, dynamic>> dutyAssignment(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return {'error': 'No assignment'};
    final rosters = await _securityRepo.listRosters();
    final myRosters = rosters.where((r) => r.guardName == ctx.staff.fullName).toList();
    return {
      'staff': ctx.staff.toJson(),
      'assignedPost': ctx.staff.dutyAssignment,
      'shiftSchedule': ctx.staff.shift == 'NIGHT' ? '18:00 – 06:00' : '06:00 – 18:00',
      'patrolAreas': myRosters.map((r) => r.patrolArea).toList(),
      'specialInstructions': await _guardRepo.instructionsForStaff(ctx.staff.id),
      'emergencyContacts': await _guardRepo.emergencyContacts(),
      'rosters': myRosters.map((r) => r.toJson()).toList(),
    };
  }

  Future<List<DutyRosterEntry>> listRosters(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return [];
    final rosters = await _securityRepo.listRosters();
    return rosters.where((r) => r.guardName == ctx.staff.fullName).toList();
  }

  Future<List<SecurityVisitor>> listVisitors(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listVisitors();
  }

  Future<SecurityVisitor> registerVisitor(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? 'vis-${DateTime.now().millisecondsSinceEpoch}';
    final pass = InMemoryHeadSecurityRepository.nextPassNumber();
    return _securityRepo.saveVisitor(SecurityVisitor.fromJson({
      ...body,
      'id': id,
      'status': 'ON_CAMPUS',
      'entryTime': body['entryTime'] ?? DateTime.now().toIso8601String(),
      'passNumber': pass,
    }));
  }

  Future<SecurityVisitor> exitVisitor(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? '';
    final items = await _securityRepo.listVisitors();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visitor not found'));
    return _securityRepo.saveVisitor(current.copyWith(
      status: 'EXITED',
      exitTime: body['exitTime'] as String? ?? DateTime.now().toIso8601String(),
      passReturned: body['passReturned'] as bool? ?? true,
      remarks: body['remarks'] as String? ?? '',
    ));
  }

  Future<List<StudentExitLog>> listStudentExits(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listStudentExits();
  }

  Future<StudentExitLog> recordStudentExit(String userId, Map<String, dynamic> body) async {
    final ctx = await _requireContext(userId);
    final id = body['id'] as String? ?? 'se-${DateTime.now().millisecondsSinceEpoch}';
    return _securityRepo.saveStudentExit(StudentExitLog.fromJson({
      ...body,
      'id': id,
      'recordedBy': ctx.staff.fullName,
      'exitTime': body['exitTime'] ?? DateTime.now().toIso8601String(),
      'status': 'OUT',
      'verificationStatus': _verificationStatus(body),
    }));
  }

  Future<StudentExitLog> recordStudentReturn(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? '';
    final items = await _securityRepo.listStudentExits();
    final current = items.firstWhere((s) => s.id == id, orElse: () => throw StateError('Exit record not found'));
    return _securityRepo.saveStudentExit(current.copyWith(
      returnTime: body['returnTime'] as String? ?? DateTime.now().toIso8601String(),
      verificationStatus: body['verificationStatus'] as String? ?? 'RETURNED',
      status: 'RETURNED',
    ));
  }

  Future<List<VehicleLogEntry>> listVehicles(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listVehicles();
  }

  Future<VehicleLogEntry> recordVehicleEntry(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? 'vh-${DateTime.now().millisecondsSinceEpoch}';
    return _securityRepo.saveVehicle(VehicleLogEntry.fromJson({
      ...body,
      'id': id,
      'status': 'ON_CAMPUS',
      'entryTime': body['entryTime'] ?? DateTime.now().toIso8601String(),
    }));
  }

  Future<VehicleLogEntry> recordVehicleExit(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? '';
    final items = await _securityRepo.listVehicles();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Vehicle not found'));
    return _securityRepo.saveVehicle(current.copyWith(
      status: 'EXITED',
      exitTime: body['exitTime'] as String? ?? DateTime.now().toIso8601String(),
      securityCheckCompleted: body['securityCheckCompleted'] as bool? ?? true,
    ));
  }

  Future<List<PatrolRecord>> listPatrols(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return [];
    final patrols = await _securityRepo.listPatrols();
    return patrols.where((p) => p.patrolOfficer == ctx.staff.fullName).toList();
  }

  Future<PatrolRecord> recordPatrol(String userId, Map<String, dynamic> body) async {
    final ctx = await _requireContext(userId);
    final id = body['id'] as String? ?? 'pt-${DateTime.now().millisecondsSinceEpoch}';
    final checklist = body['checklist'] as Map<String, dynamic>? ?? {};
    final findings = body['findings'] as String? ?? '';
    final checklistSummary = checklist.entries.map((e) => '${e.key}: ${e.value}').join('; ');
    return _securityRepo.savePatrol(PatrolRecord.fromJson({
      ...body,
      'id': id,
      'patrolOfficer': ctx.staff.fullName,
      'patrolTime': body['patrolTime'] ?? DateTime.now().toIso8601String(),
      'findings': findings.isEmpty ? checklistSummary : '$findings ($checklistSummary)',
      'status': 'COMPLETED',
    }));
  }

  Future<List<SecurityIncident>> listIncidents(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listIncidents();
  }

  Future<SecurityIncident> reportIncident(String userId, Map<String, dynamic> body) async {
    final ctx = await _requireContext(userId);
    final id = body['id'] as String? ?? 'inc-${DateTime.now().millisecondsSinceEpoch}';
    final incident = SecurityIncident.fromJson({
      ...body,
      'id': id,
      'incidentNumber': body['incidentNumber'] ?? InMemoryHeadSecurityRepository.nextIncidentNumber(),
      'incidentDate': body['incidentDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'incidentTime': body['incidentTime'] ?? DateTime.now().toIso8601String().split('T').last.substring(0, 5),
      'status': 'OPEN',
      'personsInvolved': body['personsInvolved'] ?? [],
      'investigationNotes': [],
    });
    await _securityRepo.saveIncident(incident);
    await _securityRepo.saveCommunication(SecurityCommunication(
      id: 'sc-${DateTime.now().millisecondsSinceEpoch}',
      recipient: 'Head of Security',
      subject: 'New incident: ${incident.incidentCategory}',
      message: '${incident.description} at ${incident.location}. Reported by ${ctx.staff.fullName}.',
      communicationType: 'INCIDENT_ALERT',
      sentDate: DateTime.now().toIso8601String().split('T').first,
    ));
    return incident;
  }

  Future<List<EmergencyRecord>> listEmergencies(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listEmergencies();
  }

  Future<EmergencyRecord> respondEmergency(String userId, Map<String, dynamic> body) async {
    final ctx = await _requireContext(userId);
    final id = body['id'] as String? ?? 'em-${DateTime.now().millisecondsSinceEpoch}';
    final record = EmergencyRecord.fromJson({
      ...body,
      'id': id,
      'responseTeam': body['responseTeam'] ?? ctx.staff.fullName,
      'incidentTime': body['incidentTime'] ?? DateTime.now().toIso8601String(),
      'status': body['status'] ?? 'ACTIVE',
    });
    await _securityRepo.saveEmergency(record);
    await _securityRepo.saveCommunication(SecurityCommunication(
      id: 'sc-${DateTime.now().millisecondsSinceEpoch}',
      recipient: 'Head of Security',
      subject: 'Emergency response: ${record.emergencyType}',
      message: 'Response initiated at ${record.location}. Actions: ${record.actionsTaken}',
      communicationType: 'EMERGENCY',
      sentDate: DateTime.now().toIso8601String().split('T').first,
    ));
    return record;
  }

  Future<List<SecurityIncident>> missingStudentAlerts(String userId) async {
    await _requireContext(userId);
    final incidents = await _securityRepo.listIncidents();
    return incidents.where((i) => i.incidentCategory == 'MISSING_STUDENT' && i.status != 'CLOSED').toList();
  }

  Future<List<LostFoundItem>> listLostFound(String userId) async {
    await _requireContext(userId);
    return _securityRepo.listLostFound();
  }

  Future<LostFoundItem> recordLostFound(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? 'lf-${DateTime.now().millisecondsSinceEpoch}';
    return _securityRepo.saveLostFound(LostFoundItem.fromJson({
      ...body,
      'id': id,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<LostFoundItem> returnLostFound(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    final id = body['id'] as String? ?? '';
    final items = await _securityRepo.listLostFound();
    final current = items.firstWhere((x) => x.id == id, orElse: () => throw StateError('Item not found'));
    return _securityRepo.saveLostFound(current.copyWith(
      status: 'CLAIMED',
      claimedBy: body['claimedBy'] as String? ?? '',
    ));
  }

  Future<List<SecurityEquipment>> listEquipment(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return [];
    final equipment = await _securityRepo.listEquipment();
    return equipment.where((e) => e.assignedTo == ctx.staff.fullName || e.assignedTo == ctx.staff.dutyAssignment).toList();
  }

  Future<SecurityCommunication> reportEquipmentIssue(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    return _securityRepo.saveCommunication(SecurityCommunication(
      id: body['id'] as String? ?? 'sc-${DateTime.now().millisecondsSinceEpoch}',
      recipient: 'Head of Security',
      subject: body['subject'] as String? ?? 'Equipment issue: ${body['equipmentName'] ?? ''}',
      message: body['message'] as String? ?? '',
      communicationType: 'EQUIPMENT',
      sentDate: DateTime.now().toIso8601String().split('T').first,
    ));
  }

  Future<List<SecurityCommunication>> listCommunications(String userId) async {
    await _requireContext(userId);
    final items = await _securityRepo.listCommunications();
    return items.where((c) => c.recipient == 'All Security Guards' || c.recipient == 'Head of Security').toList();
  }

  Future<SecurityCommunication> sendAlert(String userId, Map<String, dynamic> body) async {
    await _requireContext(userId);
    return _securityRepo.saveCommunication(SecurityCommunication(
      id: body['id'] as String? ?? 'sc-${DateTime.now().millisecondsSinceEpoch}',
      recipient: body['recipient'] as String? ?? 'Head of Security',
      subject: body['subject'] as String? ?? 'Alert from guard',
      message: body['message'] as String? ?? '',
      communicationType: body['communicationType'] as String? ?? 'ALERT',
      sentDate: DateTime.now().toIso8601String().split('T').first,
    ));
  }

  Future<Map<String, dynamic>> personalReports(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return {};
    final patrols = await _securityRepo.listPatrols();
    final incidents = await _securityRepo.listIncidents();
    final myPatrols = patrols.where((p) => p.patrolOfficer == ctx.staff.fullName).toList();
    return {
      'assignedShifts': (await listRosters(userId)).map((r) => r.toJson()).toList(),
      'patrolHistory': myPatrols.map((p) => p.toJson()).toList(),
      'incidentsReported': incidents.length,
      'visitorLog': (await _securityRepo.listVisitors()).map((v) => v.toJson()).toList(),
      'vehicleLog': (await _securityRepo.listVehicles()).map((v) => v.toJson()).toList(),
      'studentExitLog': (await _securityRepo.listStudentExits()).map((s) => s.toJson()).toList(),
    };
  }

  String _verificationStatus(Map<String, dynamic> body) {
    final leave = body['leavePassVerified'] as bool? ?? false;
    final parent = body['parentAuthorization'] as bool? ?? false;
    final admin = body['adminApproval'] as bool? ?? false;
    if (leave && parent && admin) return 'VERIFIED';
    if (!leave || !parent) return 'DENIED';
    return 'PENDING';
  }

  Future<({SecurityStaffMember staff})?> _resolveContext(String userId) async {
    final staffId = await _guardRepo.staffIdForUser(userId);
    if (staffId == null) return null;
    final staffList = await _securityRepo.listStaff();
    final staff = staffList.where((s) => s.id == staffId).firstOrNull;
    if (staff == null) return null;
    return (staff: staff);
  }

  Future<({SecurityStaffMember staff})> _requireContext(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No guard assignment');
    return ctx;
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
