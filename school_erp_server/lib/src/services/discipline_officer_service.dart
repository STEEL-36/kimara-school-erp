import 'package:school_erp_server/src/models/discipline_officer.dart';
import 'package:school_erp_server/src/repositories/discipline_officer_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';

class DisciplineOfficerService {
  DisciplineOfficerService(this._repo, {StudentRepository? students, MessageDeliveryService? messageDelivery})
      : _students = students,
        _messageDelivery = messageDelivery;
  final DisciplineOfficerRepository _repo;
  StudentRepository? _students;
  MessageDeliveryService? _messageDelivery;

  void bindStudents(StudentRepository? students) {
    _students = students;
  }

  void bindMessageDelivery(MessageDeliveryService? service) {
    _messageDelivery = service;
  }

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

  Future<List<DisciplineCase>> listCasesByReporter(String reporterUserId) async {
    final all = await _repo.listCases();
    return all.where((c) => c.reporterUserId == reporterUserId).toList();
  }

  Future<List<Map<String, dynamic>>> searchStudentsForReport(
    String schoolId, {
    String query = '',
  }) async {
    final repo = _students;
    if (repo == null) return const [];
    final q = query.trim();
    final rows = q.isEmpty
        ? (await repo.listStudents(schoolId: schoolId)).take(30).toList()
        : await repo.searchStudents(schoolId: schoolId, query: q, limit: 30);
    return rows
        .map((s) => {
              'id': s.id,
              'admissionNo': s.admissionNo,
              'fullName': s.fullName,
              'className': s.className,
              'streamName': s.streamName,
              'classLabel': '${s.className} ${s.streamName}'.trim(),
            })
        .toList();
  }

  Future<DisciplineCase> submitStaffReport({
    required String schoolId,
    required String reporterUserId,
    required String reporterName,
    required String reporterRole,
    required Map<String, dynamic> body,
  }) async {
    var studentId = '${body['studentId'] ?? ''}'.trim();
    var studentName = '${body['studentName'] ?? ''}'.trim();
    var classLabel = '${body['classLabel'] ?? body['className'] ?? ''}'.trim();
    final admissionNo = '${body['admissionNo'] ?? ''}'.trim();

    if (_students != null) {
      if (studentId.isNotEmpty) {
        final found = await _students!.getStudent(studentId);
        if (found != null) {
          if (studentName.isEmpty) studentName = found.fullName;
          if (classLabel.isEmpty) classLabel = '${found.className} ${found.streamName}'.trim();
        }
      } else if (admissionNo.isNotEmpty) {
        final hits = await _students!.searchStudents(schoolId: schoolId, query: admissionNo, limit: 5);
        final exact = hits.where((s) => s.admissionNo.toUpperCase() == admissionNo.toUpperCase()).firstOrNull ?? hits.firstOrNull;
        if (exact != null) {
          studentId = exact.id;
          if (studentName.isEmpty) studentName = exact.fullName;
          if (classLabel.isEmpty) classLabel = '${exact.className} ${exact.streamName}'.trim();
        }
      }
    }

    final description = '${body['incidentDescription'] ?? body['description'] ?? ''}'.trim();
    if (studentName.isEmpty && studentId.isEmpty) {
      throw StateError('Please select a student or enter student name');
    }
    if (description.isEmpty) {
      throw StateError('Incident description is required');
    }

    final displayReporter = reporterName.trim().isNotEmpty
        ? '${reporterName.trim()} (${reporterRole.trim()})'
        : '$reporterUserId (${reporterRole.trim()})';
    final category = '${body['incidentCategory'] ?? body['category'] ?? 'MISCONDUCT'}'.trim().toUpperCase();
    final severity = '${body['severity'] ?? 'MEDIUM'}'.trim().toUpperCase();
    final date = '${body['incidentDate'] ?? ''}'.trim().isNotEmpty
        ? '${body['incidentDate']}'.trim()
        : DateTime.now().toIso8601String().split('T').first;

    return createCase({
      'studentId': studentId,
      'studentName': studentName.isNotEmpty ? studentName : studentId,
      'classLabel': classLabel,
      'incidentDate': date,
      'incidentCategory': category.isEmpty ? 'MISCONDUCT' : category,
      'incidentDescription': description,
      'severity': severity.isEmpty ? 'MEDIUM' : severity,
      'reportedBy': displayReporter,
      'reporterUserId': reporterUserId,
      'reporterRole': reporterRole.trim(),
      'witnesses': body['witnesses'] ?? const <String>[],
      'evidenceAttachments': body['evidenceAttachments'] ?? const <String>[],
      'status': 'OPEN',
    });
  }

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
    final id = (body['id'] ?? body['caseId']) as String? ?? '';
    final cases = await _repo.listCases();
    final current = cases.firstWhere((c) => c.id == id, orElse: () => throw StateError('Case not found'));
    return _repo.saveCase(current.copyWith(status: body['status'] as String? ?? current.status));
  }

  Future<DisciplineCase> addInvestigationNote(Map<String, dynamic> body) async {
    final id = (body['caseId'] ?? body['id']) as String? ?? '';
    final cases = await _repo.listCases();
    final current = cases.firstWhere((c) => c.id == id, orElse: () => throw StateError('Case not found'));
    final note = InvestigationNote(
      id: body['id'] as String? ?? 'inv-${DateTime.now().millisecondsSinceEpoch}',
      noteDate: body['noteDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      author: body['author'] as String? ?? 'Discipline Officer',
      noteType: body['noteType'] as String? ?? 'NOTE',
      content: (body['content'] ?? body['note']) as String? ?? '',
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

  Future<ExpulsionRecommendation> decideExpulsion({
    required String expulsionId,
    required bool approve,
    required String decidedBy,
    String? notes,
    String? schoolId,
  }) async {
    final all = await _repo.listExpulsions();
    final current = all.where((e) => e.id == expulsionId).firstOrNull;
    if (current == null) {
      throw StateError('Expulsion recommendation not found');
    }
    final nextStatus = approve ? 'APPROVED' : 'REJECTED';
    final updated = await _repo.saveExpulsion(
      ExpulsionRecommendation(
        id: current.id,
        studentId: current.studentId,
        studentName: current.studentName,
        caseId: current.caseId,
        recommendationDate: current.recommendationDate,
        summary: current.summary,
        status: nextStatus,
        decidedBy: decidedBy,
        decidedAt: DateTime.now().toUtc().toIso8601String(),
        decisionNotes: notes?.trim() ?? '',
      ),
    );
    if (current.caseId.isNotEmpty) {
      final cases = await _repo.listCases();
      final linkedCase = cases.where((c) => c.id == current.caseId).firstOrNull;
      if (linkedCase != null) {
        await _repo.saveCase(linkedCase.copyWith(status: approve ? 'EXPELLED' : 'EXPULSION_REJECTED'));
      }
    }
    if (approve && _messageDelivery != null && current.studentId.isNotEmpty) {
      final recipient = await _resolveGuardianRecipient(current.studentId, 'SMS');
      if (recipient.isNotEmpty) {
        await _messageDelivery!.send(
          schoolId: TenantSchoolScope.resolveSchoolId(schoolId ?? 'sch-1'),
          channel: 'SMS',
          recipient: recipient,
          subject: 'Headmaster Disciplinary Decision (${current.studentName})',
          body: 'Official notice regarding ${current.studentName}: expulsion recommendation has been approved by the Headmaster.${notes != null && notes.trim().isNotEmpty ? ' Notes: ${notes.trim()}' : ''}',
          data: {'expulsionId': updated.id, 'studentId': current.studentId},
        );
      }
    }
    return updated;
  }

  Future<List<CounselingReferral>> listReferrals() => _repo.listReferrals();

  Future<CounselingReferral> createReferral(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ref-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveReferral(CounselingReferral.fromJson({...body, 'id': id, 'status': body['status'] ?? 'OPEN'}));
  }

  Future<List<ParentDisciplineCommunication>> listCommunications() => _repo.listCommunications();

  Future<String> _resolveGuardianRecipient(String studentId, String channel) async {
    if (_students == null || studentId.trim().isEmpty) return '';
    final student = await _students!.getStudent(studentId.trim());
    if (student == null) return '';
    if (channel == 'EMAIL') {
      final e = (student.guardianEmail ?? student.motherEmail ?? student.fatherEmail ?? '').trim();
      if (e.isNotEmpty) return e;
    }
    final p = (student.guardianPhone ?? student.motherPhone ?? student.fatherPhone ?? '').trim();
    if (p.isNotEmpty) return p;
    return (student.guardianEmail ?? student.motherEmail ?? student.fatherEmail ?? '').trim();
  }

  Future<ParentDisciplineCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'pc-${DateTime.now().millisecondsSinceEpoch}';
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final requestedChannel = '${body['channel'] ?? 'SMS'}'.trim().toUpperCase();
    final subject = '${body['subject'] ?? 'Discipline Notice'}'.trim();
    final message = '${body['message'] ?? body['body'] ?? ''}'.trim();
    var recipient = '${body['recipient'] ?? ''}'.trim();
    if (recipient.isEmpty && studentId.isNotEmpty) {
      recipient = await _resolveGuardianRecipient(studentId, requestedChannel);
    }

    var deliveryStatus = 'LOGGED';
    var deliveryId = '';
    if (_messageDelivery != null && recipient.isNotEmpty && message.isNotEmpty) {
      final resolvedChannel = recipient.contains('@') ? 'EMAIL' : (requestedChannel == 'EMAIL' ? 'SMS' : requestedChannel);
      final delivery = await _messageDelivery!.send(
        schoolId: TenantSchoolScope.resolveSchoolId('${body['schoolId'] ?? 'sch-1'}'),
        channel: resolvedChannel,
        recipient: recipient,
        subject: subject,
        body: message,
        data: {
          if (studentId.isNotEmpty) 'studentId': studentId,
          if ('${body['relatedCaseId'] ?? ''}'.isNotEmpty) 'caseId': '${body['relatedCaseId']}',
        },
      );
      deliveryStatus = '${delivery['status'] ?? 'SENT'}';
      deliveryId = '${delivery['id'] ?? ''}';
    }

    return _repo.saveCommunication(ParentDisciplineCommunication.fromJson({
      ...body,
      'id': id,
      'channel': requestedChannel,
      'subject': subject,
      'message': message,
      if (recipient.isNotEmpty) 'recipient': recipient,
      'deliveryStatus': deliveryStatus,
      if (deliveryId.isNotEmpty) 'deliveryId': deliveryId,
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
