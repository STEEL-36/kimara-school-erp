import 'package:school_erp_server/src/models/head_security.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/head_security_repository.dart';

class CatalogHeadSecurityRepository implements HeadSecurityRepository {
  CatalogHeadSecurityRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryHeadSecurityRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<SecurityStaffMember>> listStaff() => catalogList(
        store: _r('security-staff'),
        schoolId: schoolId,
        fallback: _mem.listStaff,
        fromJson: SecurityStaffMember.fromJson,
      );

  @override
  Future<SecurityStaffMember> saveStaff(SecurityStaffMember record) => catalogSave(
        store: _r('security-staff'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<DutyRosterEntry>> listRosters() => catalogList(
        store: _r('security-rosters'),
        schoolId: schoolId,
        fallback: _mem.listRosters,
        fromJson: DutyRosterEntry.fromJson,
      );

  @override
  Future<DutyRosterEntry> saveRoster(DutyRosterEntry record) => catalogSave(
        store: _r('security-rosters'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<AccessLogEntry>> listAccessLogs() => catalogList(
        store: _r('gate-passes'),
        schoolId: schoolId,
        fallback: _mem.listAccessLogs,
        fromJson: AccessLogEntry.fromJson,
      );

  @override
  Future<AccessLogEntry> saveAccessLog(AccessLogEntry record) => catalogSave(
        store: _r('gate-passes'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SecurityVisitor>> listVisitors() => catalogList(
        store: _r('visitors'),
        schoolId: schoolId,
        fallback: _mem.listVisitors,
        fromJson: SecurityVisitor.fromJson,
      );

  @override
  Future<SecurityVisitor> saveVisitor(SecurityVisitor record) => catalogSave(
        store: _r('visitors'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<VehicleLogEntry>> listVehicles() => catalogList(
        store: _r('security-vehicle-logs'),
        schoolId: schoolId,
        fallback: _mem.listVehicles,
        fromJson: VehicleLogEntry.fromJson,
      );

  @override
  Future<VehicleLogEntry> saveVehicle(VehicleLogEntry record) => catalogSave(
        store: _r('security-vehicle-logs'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SecurityIncident>> listIncidents() => catalogList(
        store: _r('security-incidents'),
        schoolId: schoolId,
        fallback: _mem.listIncidents,
        fromJson: SecurityIncident.fromJson,
      );

  @override
  Future<SecurityIncident> saveIncident(SecurityIncident record) => catalogSave(
        store: _r('security-incidents'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<EmergencyRecord>> listEmergencies() => catalogList(
        store: _r('security-emergencies'),
        schoolId: schoolId,
        fallback: _mem.listEmergencies,
        fromJson: EmergencyRecord.fromJson,
      );

  @override
  Future<EmergencyRecord> saveEmergency(EmergencyRecord record) => catalogSave(
        store: _r('security-emergencies'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<EmergencyDrill>> listDrills() => catalogList(
        store: _r('security-drills'),
        schoolId: schoolId,
        fallback: _mem.listDrills,
        fromJson: EmergencyDrill.fromJson,
      );

  @override
  Future<EmergencyDrill> saveDrill(EmergencyDrill record) => catalogSave(
        store: _r('security-drills'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<CctvCamera>> listCctv() => catalogList(
        store: _r('security-cctv'),
        schoolId: schoolId,
        fallback: _mem.listCctv,
        fromJson: CctvCamera.fromJson,
      );

  @override
  Future<List<PatrolRecord>> listPatrols() => catalogList(
        store: _r('security-patrols'),
        schoolId: schoolId,
        fallback: _mem.listPatrols,
        fromJson: PatrolRecord.fromJson,
      );

  @override
  Future<PatrolRecord> savePatrol(PatrolRecord record) => catalogSave(
        store: _r('security-patrols'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<LostFoundItem>> listLostFound() => catalogList(
        store: _r('security-lost-found'),
        schoolId: schoolId,
        fallback: _mem.listLostFound,
        fromJson: LostFoundItem.fromJson,
      );

  @override
  Future<LostFoundItem> saveLostFound(LostFoundItem record) => catalogSave(
        store: _r('security-lost-found'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SecurityEquipment>> listEquipment() => catalogList(
        store: _r('security-equipment'),
        schoolId: schoolId,
        fallback: _mem.listEquipment,
        fromJson: SecurityEquipment.fromJson,
      );

  @override
  Future<List<SecurityCommunication>> listCommunications() => catalogList(
        store: _r('security-communications'),
        schoolId: schoolId,
        fallback: _mem.listCommunications,
        fromJson: SecurityCommunication.fromJson,
      );

  @override
  Future<SecurityCommunication> saveCommunication(SecurityCommunication record) => catalogSave(
        store: _r('security-communications'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<StudentExitLog>> listStudentExits() => catalogList(
        store: _r('security-student-exits'),
        schoolId: schoolId,
        fallback: _mem.listStudentExits,
        fromJson: StudentExitLog.fromJson,
      );

  @override
  Future<StudentExitLog> saveStudentExit(StudentExitLog record) => catalogSave(
        store: _r('security-student-exits'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
