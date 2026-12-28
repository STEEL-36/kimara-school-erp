import 'package:school_erp_server/src/models/school_health.dart';

abstract class SchoolHealthRepository {
  Future<List<StudentHealthProfile>> listProfiles();
  Future<StudentHealthProfile?> findProfile(String studentId);
  Future<List<ClinicVisit>> listVisits();
  Future<ClinicVisit> saveVisit(ClinicVisit record);
  Future<List<SickBayRecord>> listSickBay();
  Future<SickBayRecord> saveSickBay(SickBayRecord record);
  Future<List<MedicationInventoryItem>> listMedicationInventory();
  Future<List<MedicationAdministration>> listMedicationAdmin();
  Future<MedicationAdministration> saveMedicationAdmin(MedicationAdministration record);
  Future<List<EmergencyCase>> listEmergencies();
  Future<EmergencyCase> saveEmergency(EmergencyCase record);
  Future<List<HospitalReferral>> listReferrals();
  Future<HospitalReferral> saveReferral(HospitalReferral record);
  Future<List<MedicalLeaveRequest>> listMedicalLeave();
  Future<MedicalLeaveRequest> saveMedicalLeave(MedicalLeaveRequest record);
  Future<List<HealthScreening>> listScreenings();
  Future<HealthScreening> saveScreening(HealthScreening record);
  Future<List<ChronicConditionRecord>> listChronicConditions();
  Future<List<HealthCommunication>> listCommunications();
  Future<HealthCommunication> saveCommunication(HealthCommunication record);
  Future<List<SportsClearance>> listSportsClearance();
  Future<SportsClearance> saveSportsClearance(SportsClearance record);
}

class InMemorySchoolHealthRepository implements SchoolHealthRepository {
  static final shared = InMemorySchoolHealthRepository();

  static final _profiles = <StudentHealthProfile>[];

  static final _visits = <ClinicVisit>[];

  static final _sickBay = <SickBayRecord>[];

  static final _medInventory = <MedicationInventoryItem>[];

  static final _medAdmin = <MedicationAdministration>[];

  static final _emergencies = <EmergencyCase>[];

  static final _referrals = <HospitalReferral>[];

  static final _medicalLeave = <MedicalLeaveRequest>[];

  static final _screenings = <HealthScreening>[];

  static final _chronic = <ChronicConditionRecord>[];

  static final _communications = <HealthCommunication>[];

  static final _sportsClearance = <SportsClearance>[];

  @override
  Future<List<StudentHealthProfile>> listProfiles() async => List.from(_profiles);

  @override
  Future<StudentHealthProfile?> findProfile(String studentId) async {
    for (final p in _profiles) {
      if (p.studentId == studentId) return p;
    }
    return null;
  }

  @override
  Future<List<ClinicVisit>> listVisits() async => List.from(_visits);

  @override
  Future<ClinicVisit> saveVisit(ClinicVisit record) async {
    final i = _visits.indexWhere((v) => v.id == record.id);
    if (i >= 0) {
      _visits[i] = record;
    } else {
      _visits.add(record);
    }
    return record;
  }

  @override
  Future<List<SickBayRecord>> listSickBay() async => List.from(_sickBay);

  @override
  Future<SickBayRecord> saveSickBay(SickBayRecord record) async {
    final i = _sickBay.indexWhere((s) => s.id == record.id);
    if (i >= 0) {
      _sickBay[i] = record;
    } else {
      _sickBay.add(record);
    }
    return record;
  }

  @override
  Future<List<MedicationInventoryItem>> listMedicationInventory() async => List.from(_medInventory);

  @override
  Future<List<MedicationAdministration>> listMedicationAdmin() async => List.from(_medAdmin);

  @override
  Future<MedicationAdministration> saveMedicationAdmin(MedicationAdministration record) async {
    _medAdmin.add(record);
    return record;
  }

  @override
  Future<List<EmergencyCase>> listEmergencies() async => List.from(_emergencies);

  @override
  Future<EmergencyCase> saveEmergency(EmergencyCase record) async {
    _emergencies.add(record);
    return record;
  }

  @override
  Future<List<HospitalReferral>> listReferrals() async => List.from(_referrals);

  @override
  Future<HospitalReferral> saveReferral(HospitalReferral record) async {
    final i = _referrals.indexWhere((r) => r.id == record.id);
    if (i >= 0) {
      _referrals[i] = record;
    } else {
      _referrals.add(record);
    }
    return record;
  }

  @override
  Future<List<MedicalLeaveRequest>> listMedicalLeave() async => List.from(_medicalLeave);

  @override
  Future<MedicalLeaveRequest> saveMedicalLeave(MedicalLeaveRequest record) async {
    final i = _medicalLeave.indexWhere((r) => r.id == record.id);
    if (i >= 0) {
      _medicalLeave[i] = record;
    } else {
      _medicalLeave.add(record);
    }
    return record;
  }

  @override
  Future<List<HealthScreening>> listScreenings() async => List.from(_screenings);

  @override
  Future<HealthScreening> saveScreening(HealthScreening record) async {
    _screenings.add(record);
    return record;
  }

  @override
  Future<List<ChronicConditionRecord>> listChronicConditions() async => List.from(_chronic);

  @override
  Future<List<HealthCommunication>> listCommunications() async => List.from(_communications);

  @override
  Future<HealthCommunication> saveCommunication(HealthCommunication record) async {
    _communications.add(record);
    return record;
  }

  @override
  Future<List<SportsClearance>> listSportsClearance() async => List.from(_sportsClearance);

  @override
  Future<SportsClearance> saveSportsClearance(SportsClearance record) async {
    final i = _sportsClearance.indexWhere((s) => s.id == record.id);
    if (i >= 0) {
      _sportsClearance[i] = record;
    } else {
      _sportsClearance.add(record);
    }
    return record;
  }
}
