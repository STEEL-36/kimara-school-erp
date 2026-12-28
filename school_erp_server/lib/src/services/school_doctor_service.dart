import 'package:school_erp_server/src/models/school_health.dart';
import 'package:school_erp_server/src/repositories/school_health_repository.dart';

class SchoolDoctorService {
  SchoolDoctorService(this._repo);
  final SchoolHealthRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final visits = await _repo.listVisits();
    final sickBay = await _repo.listSickBay();
    final referrals = await _repo.listReferrals();
    final leave = await _repo.listMedicalLeave();
    final emergencies = await _repo.listEmergencies();
    final chronic = await _repo.listChronicConditions();
    final inventory = await _repo.listMedicationInventory();
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);

    final visitsToday = visits.where((v) => v.visitDate == today).length;
    final underObservation = sickBay.where((s) => s.status == 'UNDER_OBSERVATION').length;
    final pendingReferrals = referrals.where((r) => r.status == 'PENDING_DOCTOR_REVIEW').length;
    final pendingLeave = leave.where((l) => l.status == 'PENDING_DOCTOR_REVIEW').length;
    final activeEmergencies = emergencies.where((e) => e.status == 'ACTIVE' || e.status == 'UNDER_REVIEW').length;
    final expiringMeds = inventory.where((m) => m.status == 'EXPIRING').length;

    final alerts = <Map<String, dynamic>>[];
    if (activeEmergencies > 0) alerts.add({'title': '$activeEmergencies emergency case(s) require attention', 'type': 'CRITICAL', 'priority': 'HIGH'});
    if (pendingReferrals > 0) alerts.add({'title': '$pendingReferrals hospital referral(s) pending approval', 'type': 'REFERRAL', 'priority': 'HIGH'});
    if (pendingLeave > 0) alerts.add({'title': '$pendingLeave medical leave request(s) pending', 'type': 'MEDICAL_LEAVE', 'priority': 'MEDIUM'});
    if (chronic.isNotEmpty) alerts.add({'title': '${chronic.length} chronic condition alert(s)', 'type': 'CHRONIC', 'priority': 'MEDIUM'});
    if (expiringMeds > 0) alerts.add({'title': '$expiringMeds medication(s) expiring soon', 'type': 'MEDICATION_EXPIRY', 'priority': 'MEDIUM'});
    if (visits.any((v) => v.status == 'PENDING_DOCTOR_REVIEW')) {
      alerts.add({'title': 'Clinic cases awaiting doctor review', 'type': 'CLINIC_REVIEW', 'priority': 'HIGH'});
    }

    return {
      'healthStatistics': {
        'clinicVisitsToday': visitsToday,
        'emergencyCases': activeEmergencies,
        'studentsUnderObservation': underObservation,
        'hospitalReferrals': pendingReferrals,
        'medicalLeaveRequests': pendingLeave,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<StudentHealthProfile>> listProfiles() => _repo.listProfiles();
  Future<StudentHealthProfile?> getProfile(String studentId) => _repo.findProfile(studentId);
  Future<List<ClinicVisit>> listVisits() => _repo.listVisits();

  Future<ClinicVisit> reviewVisit(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final visits = await _repo.listVisits();
    final current = visits.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visit not found'));
    return _repo.saveVisit(current.copyWith(
      diagnosis: body['diagnosis'] as String? ?? current.diagnosis,
      prescription: body['prescription'] as String? ?? current.prescription,
      treatment: body['treatment'] as String? ?? current.treatment,
      status: body['status'] as String? ?? 'CLOSED',
    ));
  }

  Future<List<SickBayRecord>> listSickBay() => _repo.listSickBay();
  Future<SickBayRecord> updateSickBay(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final records = await _repo.listSickBay();
    final current = records.firstWhere((s) => s.id == id, orElse: () => throw StateError('Record not found'));
    return _repo.saveSickBay(current.copyWith(
      status: body['status'] as String? ?? current.status,
      dischargeTime: body['dischargeTime'] as String? ?? current.dischargeTime,
      treatmentGiven: body['treatmentGiven'] as String? ?? current.treatmentGiven,
    ));
  }

  Future<List<MedicationInventoryItem>> listMedicationInventory() => _repo.listMedicationInventory();
  Future<List<MedicationAdministration>> listMedicationAdmin() => _repo.listMedicationAdmin();
  Future<List<EmergencyCase>> listEmergencies() => _repo.listEmergencies();

  Future<List<HospitalReferral>> listReferrals() => _repo.listReferrals();
  Future<HospitalReferral> approveReferral(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listReferrals();
    final current = items.firstWhere((r) => r.id == id, orElse: () => throw StateError('Referral not found'));
    return _repo.saveReferral(current.copyWith(status: 'APPROVED', outcome: body['outcome'] as String? ?? 'Approved by School Doctor'));
  }

  Future<List<MedicalLeaveRequest>> listMedicalLeave() => _repo.listMedicalLeave();
  Future<MedicalLeaveRequest> approveMedicalLeave(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listMedicalLeave();
    final current = items.firstWhere((l) => l.id == id, orElse: () => throw StateError('Leave request not found'));
    return _repo.saveMedicalLeave(current.copyWith(status: 'APPROVED'));
  }

  Future<List<HealthScreening>> listScreenings() => _repo.listScreenings();
  Future<HealthScreening> recordScreening(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveScreening(HealthScreening.fromJson({...body, 'id': id, 'screeningDate': body['screeningDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<List<ChronicConditionRecord>> listChronicConditions() => _repo.listChronicConditions();
  Future<List<SportsClearance>> listSportsClearance() => _repo.listSportsClearance();

  Future<SportsClearance> approveSportsClearance(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listSportsClearance();
    final current = items.firstWhere((s) => s.id == id, orElse: () => throw StateError('Clearance not found'));
    return _repo.saveSportsClearance(current.copyWith(
      clearanceStatus: body['clearanceStatus'] as String? ?? 'APPROVED',
      notes: body['notes'] as String? ?? current.notes,
    ));
  }

  Future<List<HealthCommunication>> listCommunications() => _repo.listCommunications();
  Future<HealthCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'hc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(HealthCommunication.fromJson({...body, 'id': id, 'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<Map<String, dynamic>> reports() async {
    final visits = await _repo.listVisits();
    final referrals = await _repo.listReferrals();
    final emergencies = await _repo.listEmergencies();
    final screenings = await _repo.listScreenings();
    final chronic = await _repo.listChronicConditions();
    final sickBay = await _repo.listSickBay();
    return {
      'dailyClinicReport': visits.map((v) => v.toJson()).toList(),
      'sickBayOccupancy': sickBay.map((s) => s.toJson()).toList(),
      'monthlyReferrals': referrals.map((r) => r.toJson()).toList(),
      'emergencyCases': emergencies.map((e) => e.toJson()).toList(),
      'healthScreenings': screenings.map((s) => s.toJson()).toList(),
      'studentHealthStatistics': {'totalProfiles': (await _repo.listProfiles()).length, 'chronicConditions': chronic.length},
      'vaccinationCoverage': {'recorded': screenings.length},
      'chronicDiseaseAnalysis': chronic.map((c) => c.toJson()).toList(),
    };
  }
}
