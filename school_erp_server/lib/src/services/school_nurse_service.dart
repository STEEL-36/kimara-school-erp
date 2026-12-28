import 'package:school_erp_server/src/models/school_health.dart';
import 'package:school_erp_server/src/repositories/school_health_repository.dart';

class SchoolNurseService {
  SchoolNurseService(this._repo);
  final SchoolHealthRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final visits = await _repo.listVisits();
    final sickBay = await _repo.listSickBay();
    final medAdmin = await _repo.listMedicationAdmin();
    final referrals = await _repo.listReferrals();
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);

    final inClinic = visits.where((v) => v.visitDate == today && v.status != 'CLOSED').length;
    final inSickBay = sickBay.where((s) => s.status == 'UNDER_OBSERVATION').length;
    final firstAid = visits.where((v) => v.severity == 'MINOR' && v.visitDate == today).length;
    final pendingReview = visits.where((v) => v.status == 'PENDING_DOCTOR_REVIEW').length;
    final followUp = visits.where((v) => v.status == 'UNDER_OBSERVATION').length;

    final alerts = <Map<String, dynamic>>[];
    if (pendingReview > 0) alerts.add({'title': '$pendingReview case(s) pending doctor review', 'type': 'DOCTOR_REVIEW', 'priority': 'HIGH'});
    if (inSickBay > 0) alerts.add({'title': '$inSickBay student(s) in sick bay', 'type': 'SICK_BAY', 'priority': 'MEDIUM'});
    if (followUp > 0) alerts.add({'title': '$followUp follow-up visit(s) required', 'type': 'FOLLOW_UP', 'priority': 'MEDIUM'});

    return {
      'dailyOperations': {
        'studentsInClinic': inClinic,
        'studentsInSickBay': inSickBay,
        'firstAidCases': firstAid,
        'medicationDue': medAdmin.length,
        'pendingDoctorReview': pendingReview,
        'openReferrals': referrals.where((r) => r.status != 'CLOSED').length,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<StudentHealthProfile>> listProfiles() => _repo.listProfiles();
  Future<StudentHealthProfile?> getProfile(String studentId) => _repo.findProfile(studentId);
  Future<List<ClinicVisit>> listVisits() => _repo.listVisits();

  Future<ClinicVisit> registerVisit(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'cv-${DateTime.now().millisecondsSinceEpoch}';
    final severity = body['severity'] as String? ?? 'MINOR';
    final status = severity == 'MINOR' ? (body['status'] as String? ?? 'CLOSED') : 'PENDING_DOCTOR_REVIEW';
    return _repo.saveVisit(ClinicVisit.fromJson({
      ...body,
      'id': id,
      'visitDate': body['visitDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'recordedBy': body['recordedBy'] ?? 'School Nurse',
      'severity': severity,
      'status': status,
    }));
  }

  Future<ClinicVisit> closeMinorCase(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final visits = await _repo.listVisits();
    final current = visits.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visit not found'));
    return _repo.saveVisit(current.copyWith(
      treatment: body['treatment'] as String? ?? current.treatment,
      assessment: body['assessment'] as String? ?? current.assessment,
      status: 'CLOSED',
    ));
  }

  Future<List<SickBayRecord>> listSickBay() => _repo.listSickBay();
  Future<SickBayRecord> admitSickBay(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sb-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveSickBay(SickBayRecord.fromJson({...body, 'id': id, 'status': 'UNDER_OBSERVATION'}));
  }

  Future<List<MedicationInventoryItem>> listMedicationInventory() => _repo.listMedicationInventory();
  Future<List<MedicationAdministration>> listMedicationAdmin() => _repo.listMedicationAdmin();

  Future<MedicationAdministration> administerMedication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ma-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMedicationAdmin(MedicationAdministration.fromJson({
      ...body,
      'id': id,
      'timeGiven': body['timeGiven'] ?? DateTime.now().toIso8601String(),
      'administeredBy': body['administeredBy'] ?? 'School Nurse',
    }));
  }

  Future<List<ChronicConditionRecord>> listChronicConditions() => _repo.listChronicConditions();

  Future<HospitalReferral> draftReferral(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ref-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveReferral(HospitalReferral.fromJson({
      ...body,
      'id': id,
      'status': 'PENDING_DOCTOR_REVIEW',
      'referralDate': body['referralDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'createdBy': 'School Nurse',
    }));
  }

  Future<List<HospitalReferral>> listReferrals() => _repo.listReferrals();

  Future<MedicalLeaveRequest> draftMedicalLeave(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ml-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMedicalLeave(MedicalLeaveRequest.fromJson({
      ...body,
      'id': id,
      'status': 'PENDING_DOCTOR_REVIEW',
      'recommendedBy': 'School Nurse',
    }));
  }

  Future<List<MedicalLeaveRequest>> listMedicalLeave() => _repo.listMedicalLeave();

  Future<EmergencyCase> recordEmergency(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'em-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveEmergency(EmergencyCase.fromJson({...body, 'id': id, 'status': 'UNDER_REVIEW'}));
  }

  Future<List<EmergencyCase>> listEmergencies() => _repo.listEmergencies();

  Future<HealthCommunication> notifyParent(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'hc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(HealthCommunication.fromJson({...body, 'id': id, 'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<List<HealthCommunication>> listCommunications() => _repo.listCommunications();

  Future<Map<String, dynamic>> dailyLog() async {
    final visits = await _repo.listVisits();
    final sickBay = await _repo.listSickBay();
    final medAdmin = await _repo.listMedicationAdmin();
    return {
      'clinicVisits': visits.map((v) => v.toJson()).toList(),
      'sickBay': sickBay.map((s) => s.toJson()).toList(),
      'medicationUsage': medAdmin.map((m) => m.toJson()).toList(),
    };
  }
}
