import 'package:school_erp_server/src/models/discipline_officer.dart';
import 'package:school_erp_server/src/repositories/discipline_officer_repository.dart';

class DisciplineOfficerService {
  DisciplineOfficerService(this._repo);
  final DisciplineOfficerRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final cases = await _repo.listCases();
    final warnings = await _repo.listWarnings();
    final suspensions = await _repo.listSuspensions();
    final communications = await _repo.listCommunications();

    final activeCases = cases.where((c) => !{'RESOLVED', 'CLOSED'}.contains(c.status)).length;
    final openedThisTerm = cases.length;
    final closedThisTerm = cases.where((c) => c.status == 'CLOSED' || c.status == 'RESOLVED').length;
    final underWarning = warnings.where((w) => w.status == 'ACTIVE').length;
    final underSuspension = suspensions.where((s) => s.status == 'ACTIVE').length;

    final fighting = cases.where((c) => c.incidentCategory == 'FIGHTING').length;
    final truancy = cases.where((c) => c.incidentCategory == 'TRUANCY').length;
    final bullying = cases.where((c) => c.incidentCategory == 'BULLYING').length;
    final vandalism = cases.where((c) => c.incidentCategory == 'VANDALISM' || c.incidentCategory == 'PROPERTY_DAMAGE').length;
    final academic = cases.where((c) => c.incidentCategory == 'EXAM_CHEATING' || c.incidentCategory == 'ACADEMIC_MISCONDUCT').length;

    final alerts = <Map<String, dynamic>>[];
    if (cases.any((c) => c.status == 'OPEN')) {
      alerts.add({'title': 'New incident reports pending review', 'type': 'NEW_INCIDENT', 'priority': 'HIGH'});
    }
    if (cases.any((c) => c.status == 'UNDER_INVESTIGATION')) {
      alerts.add({'title': 'Cases under investigation', 'type': 'INVESTIGATION', 'priority': 'MEDIUM'});
    }
    if (communications.any((c) => c.subject.toLowerCase().contains('meeting'))) {
      alerts.add({'title': 'Parent meeting requests pending', 'type': 'PARENT_MEETING', 'priority': 'HIGH'});
    }
    if (suspensions.any((s) => s.status == 'ACTIVE')) {
      alerts.add({'title': 'Active suspensions require review', 'type': 'SUSPENSION_REVIEW', 'priority': 'MEDIUM'});
    }

    return {
      'disciplineOverview': {
        'totalActiveCases': activeCases,
        'casesOpenedThisTerm': openedThisTerm,
        'casesClosedThisTerm': closedThisTerm,
        'studentsUnderWarning': underWarning,
        'studentsUnderSuspension': underSuspension,
      },
      'incidentStatistics': {
        'fightingCases': fighting,
        'truancyCases': truancy,
        'bullyingCases': bullying,
        'vandalismCases': vandalism,
        'academicMisconductCases': academic,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<DisciplineCase>> listCases() => _repo.listCases();

  Future<DisciplineCase> createCase(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'dc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCase(DisciplineCase.fromJson({
      ...body,
      'id': id,
      'caseNumber': body['caseNumber'] ?? InMemoryDisciplineOfficerRepository.nextCaseNumber(),
      'status': body['status'] ?? 'OPEN',
    }));
  }

  Future<DisciplineCase> updateCaseStatus(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final cases = await _repo.listCases();
    final current = cases.firstWhere((c) => c.id == id, orElse: () => throw StateError('Case not found'));
    return _repo.saveCase(current.copyWith(status: body['status'] as String? ?? current.status));
  }

  Future<DisciplineCase> addInvestigationNote(Map<String, dynamic> body) async {
    final id = body['caseId'] as String? ?? '';
    final cases = await _repo.listCases();
    final current = cases.firstWhere((c) => c.id == id, orElse: () => throw StateError('Case not found'));
    final note = InvestigationNote(
      id: body['id'] as String? ?? 'inv-${DateTime.now().millisecondsSinceEpoch}',
      noteDate: body['noteDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      author: body['author'] as String? ?? 'Discipline Officer',
      noteType: body['noteType'] as String? ?? 'NOTE',
      content: body['content'] as String? ?? '',
    );
    return _repo.saveCase(current.copyWith(
      investigationNotes: [...current.investigationNotes, note],
      status: body['status'] as String? ?? 'UNDER_INVESTIGATION',
    ));
  }

  Future<Map<String, dynamic>> studentBehaviorRecord(String studentId) async {
    final cases = (await _repo.listCases()).where((c) => c.studentId == studentId).toList();
    final warnings = (await _repo.listWarnings()).where((w) => w.studentId == studentId).toList();
    final suspensions = (await _repo.listSuspensions()).where((s) => s.studentId == studentId).toList();
    final positive = (await _repo.listPositiveConduct()).where((p) => p.studentId == studentId).toList();
    final referrals = (await _repo.listReferrals()).where((r) => r.studentId == studentId).toList();
    return {
      'studentId': studentId,
      'cases': cases.map((c) => c.toJson()).toList(),
      'warnings': warnings.map((w) => w.toJson()).toList(),
      'suspensions': suspensions.map((s) => s.toJson()).toList(),
      'positiveConduct': positive.map((p) => p.toJson()).toList(),
      'counselingReferrals': referrals.map((r) => r.toJson()).toList(),
      'trendSummary': {
        'totalCases': cases.length,
        'activeWarnings': warnings.where((w) => w.status == 'ACTIVE').length,
        'positiveRecords': positive.length,
      },
    };
  }

  Future<List<StudentWarning>> listWarnings() => _repo.listWarnings();

  Future<StudentWarning> issueWarning(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'wrn-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveWarning(StudentWarning.fromJson({
      ...body,
      'id': id,
      'warningDate': body['warningDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'issuingOfficer': body['issuingOfficer'] ?? 'Discipline Officer',
      'status': 'ACTIVE',
    }));
  }

  Future<List<SuspensionRecord>> listSuspensions() => _repo.listSuspensions();

  Future<SuspensionRecord> createSuspension(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sus-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveSuspension(SuspensionRecord.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ACTIVE'}));
  }

  Future<List<ExpulsionRecommendation>> listExpulsions() => _repo.listExpulsions();

  Future<ExpulsionRecommendation> recommendExpulsion(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'exp-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveExpulsion(ExpulsionRecommendation.fromJson({
      ...body,
      'id': id,
      'recommendationDate': body['recommendationDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'status': 'PENDING',
    }));
  }

  Future<List<CounselingReferral>> listReferrals() => _repo.listReferrals();

  Future<CounselingReferral> createReferral(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ref-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveReferral(CounselingReferral.fromJson({...body, 'id': id, 'status': body['status'] ?? 'OPEN'}));
  }

  Future<List<ParentDisciplineCommunication>> listCommunications() => _repo.listCommunications();

  Future<ParentDisciplineCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'pc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(ParentDisciplineCommunication.fromJson({
      ...body,
      'id': id,
      'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<PositiveConductRecord>> listPositiveConduct() => _repo.listPositiveConduct();

  Future<PositiveConductRecord> recordPositiveConduct(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'pos-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.savePositiveConduct(PositiveConductRecord.fromJson({
      ...body,
      'id': id,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<SchoolConductRule>> listRules() => _repo.listRules();

  Future<Map<String, dynamic>> reports() async {
    final cases = await _repo.listCases();
    final warnings = await _repo.listWarnings();
    final suspensions = await _repo.listSuspensions();
    final categoryCounts = <String, int>{};
    for (final c in cases) {
      categoryCounts[c.incidentCategory] = (categoryCounts[c.incidentCategory] ?? 0) + 1;
    }
    final repeatOffenders = cases.map((c) => c.studentId).toSet().where((id) => cases.where((c) => c.studentId == id).length > 1).toList();
    return {
      'incidentReport': cases.map((c) => c.toJson()).toList(),
      'warningReport': warnings.map((w) => w.toJson()).toList(),
      'suspensionReport': suspensions.map((s) => s.toJson()).toList(),
      'mostCommonOffenses': categoryCounts.entries.map((e) => {'category': e.key, 'count': e.value}).toList(),
      'repeatOffenderReport': repeatOffenders,
      'disciplineTrends': {'opened': cases.length, 'resolved': cases.where((c) => c.status == 'RESOLVED').length},
    };
  }
}
