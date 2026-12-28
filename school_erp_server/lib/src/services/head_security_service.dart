import 'package:school_erp_server/src/models/head_security.dart';
import 'package:school_erp_server/src/repositories/head_security_repository.dart';

class HeadSecurityService {
  HeadSecurityService(this._repo);
  final HeadSecurityRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final staff = await _repo.listStaff();
    final incidents = await _repo.listIncidents();
    final visitors = await _repo.listVisitors();
    final vehicles = await _repo.listVehicles();
    final cctv = await _repo.listCctv();
    final accessLogs = await _repo.listAccessLogs();

    final onDuty = staff.where((s) => s.status == 'ON_DUTY').length;
    final openCases = incidents.where((i) => i.status == 'OPEN' || i.status == 'UNDER_INVESTIGATION').length;
    final investigating = incidents.where((i) => i.status == 'UNDER_INVESTIGATION').length;
    final resolved = incidents.where((i) => i.status == 'CLOSED' || i.status == 'RESOLVED').length;
    final visitorsOnCampus = visitors.where((v) => v.status == 'ON_CAMPUS').length;
    final vehiclesOnCampus = vehicles.where((v) => v.status == 'ON_CAMPUS').length;
    final unauthorized = accessLogs.where((a) => !a.authorized).length;
    final offlineCctv = cctv.where((c) => c.status != 'ONLINE').length;

    final alerts = <Map<String, dynamic>>[];
    if (unauthorized > 0) alerts.add({'title': '$unauthorized unauthorized access attempt(s) today', 'type': 'UNAUTHORIZED_ACCESS', 'priority': 'HIGH'});
    if (openCases > 0) alerts.add({'title': '$openCases active security incident(s)', 'type': 'INCIDENT', 'priority': 'HIGH'});
    if (visitors.any((v) => v.status == 'PENDING')) alerts.add({'title': 'Visitor approval requests pending', 'type': 'VISITOR', 'priority': 'MEDIUM'});
    if (offlineCctv > 0) alerts.add({'title': '$offlineCctv CCTV camera(s) offline', 'type': 'EQUIPMENT', 'priority': 'MEDIUM'});
    if (incidents.any((i) => i.incidentCategory == 'MISSING_STUDENT' && i.status != 'CLOSED')) {
      alerts.add({'title': 'Missing student alert active', 'type': 'MISSING_STUDENT', 'priority': 'HIGH'});
    }

    return {
      'securityOverview': {
        'totalSecurityGuards': staff.length,
        'guardsOnDuty': onDuty,
        'activeSecurityIncidents': openCases,
        'visitorsOnCampus': visitorsOnCampus,
        'vehiclesOnCampus': vehiclesOnCampus,
      },
      'incidentSummary': {
        'openCases': openCases,
        'investigationsInProgress': investigating,
        'resolvedCases': resolved,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<SecurityStaffMember>> listStaff() => _repo.listStaff();
  Future<SecurityStaffMember> assignStaff(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sg-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveStaff(SecurityStaffMember.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ON_DUTY'}));
  }

  Future<List<DutyRosterEntry>> listRosters() => _repo.listRosters();
  Future<DutyRosterEntry> createRoster(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'dr-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveRoster(DutyRosterEntry.fromJson({...body, 'id': id, 'status': body['status'] ?? 'SCHEDULED'}));
  }

  Future<List<AccessLogEntry>> listAccessLogs() => _repo.listAccessLogs();
  Future<AccessLogEntry> recordAccessLog(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'al-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveAccessLog(AccessLogEntry.fromJson({...body, 'id': id, 'logTime': body['logTime'] ?? DateTime.now().toIso8601String()}));
  }

  Future<List<SecurityVisitor>> listVisitors() => _repo.listVisitors();
  Future<SecurityVisitor> registerVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'vis-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveVisitor(SecurityVisitor.fromJson({...body, 'id': id, 'status': body['status'] ?? 'PENDING'}));
  }

  Future<SecurityVisitor> approveVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listVisitors();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visitor not found'));
    return _repo.saveVisitor(current.copyWith(status: 'ON_CAMPUS', entryTime: body['entryTime'] as String? ?? DateTime.now().toIso8601String()));
  }

  Future<SecurityVisitor> exitVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listVisitors();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visitor not found'));
    return _repo.saveVisitor(current.copyWith(status: 'EXITED', exitTime: body['exitTime'] as String? ?? DateTime.now().toIso8601String()));
  }

  Future<List<VehicleLogEntry>> listVehicles() => _repo.listVehicles();
  Future<VehicleLogEntry> recordVehicle(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'vh-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveVehicle(VehicleLogEntry.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ON_CAMPUS'}));
  }

  Future<List<SecurityIncident>> listIncidents() => _repo.listIncidents();
  Future<SecurityIncident> createIncident(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'inc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveIncident(SecurityIncident.fromJson({
      ...body,
      'id': id,
      'caseNumber': body['incidentNumber'] ?? InMemoryHeadSecurityRepository.nextIncidentNumber(),
      'incidentNumber': body['incidentNumber'] ?? InMemoryHeadSecurityRepository.nextIncidentNumber(),
      'status': body['status'] ?? 'OPEN',
    }));
  }

  Future<SecurityIncident> updateIncidentStatus(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listIncidents();
    final current = items.firstWhere((i) => i.id == id, orElse: () => throw StateError('Incident not found'));
    return _repo.saveIncident(current.copyWith(status: body['status'] as String? ?? current.status));
  }

  Future<SecurityIncident> addInvestigationNote(Map<String, dynamic> body) async {
    final id = body['incidentId'] as String? ?? '';
    final items = await _repo.listIncidents();
    final current = items.firstWhere((i) => i.id == id, orElse: () => throw StateError('Incident not found'));
    final note = InvestigationNote(
      id: body['id'] as String? ?? 'in-${DateTime.now().millisecondsSinceEpoch}',
      noteDate: body['noteDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      author: body['author'] as String? ?? 'Head of Security',
      content: body['content'] as String? ?? '',
    );
    return _repo.saveIncident(current.copyWith(
      investigationNotes: [...current.investigationNotes, note],
      status: body['status'] as String? ?? 'UNDER_INVESTIGATION',
    ));
  }

  Future<List<EmergencyRecord>> listEmergencies() => _repo.listEmergencies();
  Future<EmergencyRecord> recordEmergency(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'em-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveEmergency(EmergencyRecord.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ACTIVE'}));
  }

  Future<List<EmergencyDrill>> listDrills() => _repo.listDrills();
  Future<EmergencyDrill> recordDrill(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ed-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveDrill(EmergencyDrill.fromJson({...body, 'id': id}));
  }

  Future<List<CctvCamera>> listCctv() => _repo.listCctv();
  Future<List<PatrolRecord>> listPatrols() => _repo.listPatrols();
  Future<PatrolRecord> recordPatrol(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'pt-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.savePatrol(PatrolRecord.fromJson({...body, 'id': id, 'status': body['status'] ?? 'COMPLETED'}));
  }

  Future<List<LostFoundItem>> listLostFound() => _repo.listLostFound();
  Future<LostFoundItem> recordLostFound(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'lf-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveLostFound(LostFoundItem.fromJson({...body, 'id': id, 'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<List<SecurityEquipment>> listEquipment() => _repo.listEquipment();
  Future<List<SecurityCommunication>> listCommunications() => _repo.listCommunications();
  Future<SecurityCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(SecurityCommunication.fromJson({...body, 'id': id, 'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<Map<String, dynamic>> reports() async {
    final incidents = await _repo.listIncidents();
    final visitors = await _repo.listVisitors();
    final staff = await _repo.listStaff();
    final patrols = await _repo.listPatrols();
    final vehicles = await _repo.listVehicles();
    final drills = await _repo.listDrills();
    final emergencies = await _repo.listEmergencies();
    return {
      'dailySecurityReport': {'incidents': incidents.length, 'visitors': visitors.length, 'patrols': patrols.length},
      'incidentReport': incidents.map((i) => i.toJson()).toList(),
      'investigationReport': incidents.where((i) => i.investigationNotes.isNotEmpty).map((i) => i.toJson()).toList(),
      'visitorReport': visitors.map((v) => v.toJson()).toList(),
      'guardAttendanceReport': staff.map((s) => s.toJson()).toList(),
      'patrolReport': patrols.map((p) => p.toJson()).toList(),
      'vehicleEntryReport': vehicles.map((v) => v.toJson()).toList(),
      'emergencyResponseReport': emergencies.map((e) => e.toJson()).toList(),
      'drillPerformanceReport': drills.map((d) => d.toJson()).toList(),
    };
  }
}
