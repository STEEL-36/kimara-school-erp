import 'package:school_erp_server/src/models/head_security.dart';

abstract class HeadSecurityRepository {
  Future<List<SecurityStaffMember>> listStaff();
  Future<SecurityStaffMember> saveStaff(SecurityStaffMember record);
  Future<List<DutyRosterEntry>> listRosters();
  Future<DutyRosterEntry> saveRoster(DutyRosterEntry record);
  Future<List<AccessLogEntry>> listAccessLogs();
  Future<AccessLogEntry> saveAccessLog(AccessLogEntry record);
  Future<List<SecurityVisitor>> listVisitors();
  Future<SecurityVisitor> saveVisitor(SecurityVisitor record);
  Future<List<VehicleLogEntry>> listVehicles();
  Future<VehicleLogEntry> saveVehicle(VehicleLogEntry record);
  Future<List<SecurityIncident>> listIncidents();
  Future<SecurityIncident> saveIncident(SecurityIncident record);
  Future<List<EmergencyRecord>> listEmergencies();
  Future<EmergencyRecord> saveEmergency(EmergencyRecord record);
  Future<List<EmergencyDrill>> listDrills();
  Future<EmergencyDrill> saveDrill(EmergencyDrill record);
  Future<List<CctvCamera>> listCctv();
  Future<List<PatrolRecord>> listPatrols();
  Future<PatrolRecord> savePatrol(PatrolRecord record);
  Future<List<LostFoundItem>> listLostFound();
  Future<LostFoundItem> saveLostFound(LostFoundItem record);
  Future<List<SecurityEquipment>> listEquipment();
  Future<List<SecurityCommunication>> listCommunications();
  Future<SecurityCommunication> saveCommunication(SecurityCommunication record);
  Future<List<StudentExitLog>> listStudentExits();
  Future<StudentExitLog> saveStudentExit(StudentExitLog record);
}

class InMemoryHeadSecurityRepository implements HeadSecurityRepository {
  static final shared = InMemoryHeadSecurityRepository();
  static int _incidentCounter = 8;

  static final _staff = <SecurityStaffMember>[];

  static final _rosters = <DutyRosterEntry>[];

  static final _accessLogs = <AccessLogEntry>[];

  static final _visitors = <SecurityVisitor>[];

  static final _vehicles = <VehicleLogEntry>[];

  static final _incidents = <SecurityIncident>[];

  static final _emergencies = <EmergencyRecord>[];

  static final _drills = <EmergencyDrill>[];

  static final _cctv = <CctvCamera>[];

  static final _patrols = <PatrolRecord>[];

  static final _lostFound = <LostFoundItem>[];

  static final _equipment = <SecurityEquipment>[];

  static final _communications = <SecurityCommunication>[];

  static final _studentExits = <StudentExitLog>[];

  static int _passCounter = 100;
  static String nextPassNumber() => 'VP-${++_passCounter}';

  static String nextIncidentNumber() {
    final n = _incidentCounter++;
    return 'SEC-2025-${n.toString().padLeft(3, '0')}';
  }

  @override
  Future<List<SecurityStaffMember>> listStaff() async => List.from(_staff);
  @override
  Future<SecurityStaffMember> saveStaff(SecurityStaffMember record) async { _staff.add(record); return record; }

  @override
  Future<List<DutyRosterEntry>> listRosters() async => List.from(_rosters);
  @override
  Future<DutyRosterEntry> saveRoster(DutyRosterEntry record) async { _rosters.add(record); return record; }

  @override
  Future<List<AccessLogEntry>> listAccessLogs() async => List.from(_accessLogs);
  @override
  Future<AccessLogEntry> saveAccessLog(AccessLogEntry record) async { _accessLogs.add(record); return record; }

  @override
  Future<List<SecurityVisitor>> listVisitors() async => List.from(_visitors);
  @override
  Future<SecurityVisitor> saveVisitor(SecurityVisitor record) async {
    final i = _visitors.indexWhere((v) => v.id == record.id);
    if (i >= 0) _visitors[i] = record; else _visitors.add(record);
    return record;
  }

  @override
  Future<List<VehicleLogEntry>> listVehicles() async => List.from(_vehicles);
  @override
  Future<VehicleLogEntry> saveVehicle(VehicleLogEntry record) async {
    final i = _vehicles.indexWhere((v) => v.id == record.id);
    if (i >= 0) {
      _vehicles[i] = record;
    } else {
      _vehicles.add(record);
    }
    return record;
  }

  @override
  Future<List<SecurityIncident>> listIncidents() async => List.from(_incidents);
  @override
  Future<SecurityIncident> saveIncident(SecurityIncident record) async {
    final i = _incidents.indexWhere((x) => x.id == record.id);
    if (i >= 0) _incidents[i] = record; else _incidents.add(record);
    return record;
  }

  @override
  Future<List<EmergencyRecord>> listEmergencies() async => List.from(_emergencies);
  @override
  Future<EmergencyRecord> saveEmergency(EmergencyRecord record) async { _emergencies.add(record); return record; }

  @override
  Future<List<EmergencyDrill>> listDrills() async => List.from(_drills);
  @override
  Future<EmergencyDrill> saveDrill(EmergencyDrill record) async { _drills.add(record); return record; }

  @override
  Future<List<CctvCamera>> listCctv() async => List.from(_cctv);
  @override
  Future<List<PatrolRecord>> listPatrols() async => List.from(_patrols);
  @override
  Future<PatrolRecord> savePatrol(PatrolRecord record) async { _patrols.add(record); return record; }

  @override
  Future<List<LostFoundItem>> listLostFound() async => List.from(_lostFound);
  @override
  Future<LostFoundItem> saveLostFound(LostFoundItem record) async {
    final i = _lostFound.indexWhere((x) => x.id == record.id);
    if (i >= 0) {
      _lostFound[i] = record;
    } else {
      _lostFound.add(record);
    }
    return record;
  }

  @override
  Future<List<SecurityEquipment>> listEquipment() async => List.from(_equipment);
  @override
  Future<List<SecurityCommunication>> listCommunications() async => List.from(_communications);
  @override
  Future<SecurityCommunication> saveCommunication(SecurityCommunication record) async { _communications.add(record); return record; }

  @override
  Future<List<StudentExitLog>> listStudentExits() async => List.from(_studentExits);
  @override
  Future<StudentExitLog> saveStudentExit(StudentExitLog record) async {
    final i = _studentExits.indexWhere((x) => x.id == record.id);
    if (i >= 0) {
      _studentExits[i] = record;
    } else {
      _studentExits.add(record);
    }
    return record;
  }
}
