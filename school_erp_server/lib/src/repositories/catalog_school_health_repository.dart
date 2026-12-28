import 'package:school_erp_server/src/models/school_health.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_health_repository.dart';

class CatalogSchoolHealthRepository implements SchoolHealthRepository {
  CatalogSchoolHealthRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemorySchoolHealthRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<StudentHealthProfile>> listProfiles() => catalogList(
        store: _r('medical-records'),
        schoolId: schoolId,
        fallback: _mem.listProfiles,
        fromJson: StudentHealthProfile.fromJson,
      );

  @override
  Future<StudentHealthProfile?> findProfile(String studentId) async {
    final profiles = await listProfiles();
    for (final p in profiles) {
      if (p.studentId == studentId) return p;
    }
    return null;
  }

  @override
  Future<List<ClinicVisit>> listVisits() => catalogList(
        store: _r('clinic-visits'),
        schoolId: schoolId,
        fallback: _mem.listVisits,
        fromJson: ClinicVisit.fromJson,
      );

  @override
  Future<ClinicVisit> saveVisit(ClinicVisit record) => catalogSave(
        store: _r('clinic-visits'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SickBayRecord>> listSickBay() => catalogList(
        store: _r('health-sickbay'),
        schoolId: schoolId,
        fallback: _mem.listSickBay,
        fromJson: SickBayRecord.fromJson,
      );

  @override
  Future<SickBayRecord> saveSickBay(SickBayRecord record) => catalogSave(
        store: _r('health-sickbay'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<MedicationInventoryItem>> listMedicationInventory() => catalogList(
        store: _r('health-medication-inventory'),
        schoolId: schoolId,
        fallback: _mem.listMedicationInventory,
        fromJson: MedicationInventoryItem.fromJson,
      );

  @override
  Future<List<MedicationAdministration>> listMedicationAdmin() => catalogList(
        store: _r('health-medication-admin'),
        schoolId: schoolId,
        fallback: _mem.listMedicationAdmin,
        fromJson: MedicationAdministration.fromJson,
      );

  @override
  Future<MedicationAdministration> saveMedicationAdmin(MedicationAdministration record) => catalogSave(
        store: _r('health-medication-admin'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<EmergencyCase>> listEmergencies() => catalogList(
        store: _r('health-emergencies'),
        schoolId: schoolId,
        fallback: _mem.listEmergencies,
        fromJson: EmergencyCase.fromJson,
      );

  @override
  Future<EmergencyCase> saveEmergency(EmergencyCase record) => catalogSave(
        store: _r('health-emergencies'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HospitalReferral>> listReferrals() => catalogList(
        store: _r('health-referrals'),
        schoolId: schoolId,
        fallback: _mem.listReferrals,
        fromJson: HospitalReferral.fromJson,
      );

  @override
  Future<HospitalReferral> saveReferral(HospitalReferral record) => catalogSave(
        store: _r('health-referrals'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<MedicalLeaveRequest>> listMedicalLeave() => catalogList(
        store: _r('health-medical-leave'),
        schoolId: schoolId,
        fallback: _mem.listMedicalLeave,
        fromJson: MedicalLeaveRequest.fromJson,
      );

  @override
  Future<MedicalLeaveRequest> saveMedicalLeave(MedicalLeaveRequest record) => catalogSave(
        store: _r('health-medical-leave'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HealthScreening>> listScreenings() => catalogList(
        store: _r('health-screenings'),
        schoolId: schoolId,
        fallback: _mem.listScreenings,
        fromJson: HealthScreening.fromJson,
      );

  @override
  Future<HealthScreening> saveScreening(HealthScreening record) => catalogSave(
        store: _r('health-screenings'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<ChronicConditionRecord>> listChronicConditions() => catalogList(
        store: _r('health-chronic'),
        schoolId: schoolId,
        fallback: _mem.listChronicConditions,
        fromJson: ChronicConditionRecord.fromJson,
      );

  @override
  Future<List<HealthCommunication>> listCommunications() => catalogList(
        store: _r('health-communications'),
        schoolId: schoolId,
        fallback: _mem.listCommunications,
        fromJson: HealthCommunication.fromJson,
      );

  @override
  Future<HealthCommunication> saveCommunication(HealthCommunication record) => catalogSave(
        store: _r('health-communications'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SportsClearance>> listSportsClearance() => catalogList(
        store: _r('health-sports-clearance'),
        schoolId: schoolId,
        fallback: _mem.listSportsClearance,
        fromJson: SportsClearance.fromJson,
      );

  @override
  Future<SportsClearance> saveSportsClearance(SportsClearance record) => catalogSave(
        store: _r('health-sports-clearance'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
