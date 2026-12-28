import 'package:school_erp_server/src/models/school_secretary.dart';
import 'package:school_erp_server/src/repositories/school_secretary_repository.dart';

class SchoolSecretaryService {
  SchoolSecretaryService(this._repo);
  final SchoolSecretaryRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final admissions = await _repo.listAdmissions();
    final visitors = await _repo.listVisitors();
    final documents = await _repo.listDocuments();
    final meetings = await _repo.listMeetings();
    final correspondence = await _repo.listCorrespondence();
    final certificates = await _repo.listCertificates();
    final transfers = await _repo.listTransfers();
    final communications = await _repo.listCommunications();

    final pendingAdmissions = admissions.where((a) => a.status == 'PENDING' || a.status == 'UNDER_REVIEW').length;
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final visitorsToday = visitors.where((v) => v.timeIn.contains(today) || v.status == 'ON_PREMISES').length;
    final pendingDocs = documents.where((d) => d.status == 'PENDING').length;
    final scheduledMeetings = meetings.where((m) => m.status == 'SCHEDULED').length;
    final lettersPending = correspondence.where((c) => c.direction == 'OUTGOING' && c.approvalStatus == 'PENDING').length;
    final unreadMessages = communications.where((c) => c.status == 'UNREAD').length;

    final alerts = <Map<String, dynamic>>[];
    if (transfers.any((t) => t.status == 'PENDING')) alerts.add({'title': 'Student transfer request pending', 'type': 'TRANSFER', 'priority': 'HIGH'});
    if (certificates.any((c) => c.approvalStatus == 'PENDING_PRINCIPAL')) alerts.add({'title': 'Certificate awaiting principal approval', 'type': 'CERTIFICATE', 'priority': 'MEDIUM'});
    if (pendingDocs > 0) alerts.add({'title': '$pendingDocs document(s) pending verification', 'type': 'DOCUMENT', 'priority': 'MEDIUM'});
    if (scheduledMeetings > 0) alerts.add({'title': '$scheduledMeetings upcoming meeting(s)', 'type': 'MEETING', 'priority': 'LOW'});

    return {
      'officeOverview': {
        'newAdmissionRequests': pendingAdmissions,
        'visitorsToday': visitorsToday,
        'documentsPending': pendingDocs,
        'meetingsScheduled': scheduledMeetings,
        'lettersAwaitingApproval': lettersPending,
      },
      'communicationCenter': {
        'incomingMessages': communications.where((c) => c.direction == 'INCOMING').length,
        'outgoingMessages': communications.where((c) => c.direction == 'OUTGOING').length,
        'parentInquiries': communications.where((c) => c.sender.contains('parent') || c.subject.toLowerCase().contains('parent')).length,
        'staffRequests': communications.where((c) => c.channel == 'INTERNAL').length,
        'unreadMessages': unreadMessages,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<StudentAdminProfile>> listStudents() => _repo.listStudents();
  Future<StudentAdminProfile> updateStudentContact(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listStudents();
    final current = items.firstWhere((s) => s.id == id, orElse: () => throw StateError('Student not found'));
    return _repo.saveStudent(current.copyWith(parentName: body['parentName'] as String?, parentPhone: body['parentPhone'] as String?));
  }

  Future<List<StaffAdminRecord>> listStaff() => _repo.listStaff();
  Future<List<CorrespondenceRecord>> listCorrespondence() => _repo.listCorrespondence();
  Future<CorrespondenceRecord> recordCorrespondence(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'cr-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCorrespondence(CorrespondenceRecord.fromJson({...body, 'id': id}));
  }

  Future<List<MeetingRecord>> listMeetings() => _repo.listMeetings();
  Future<MeetingRecord> scheduleMeeting(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'mt-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMeeting(MeetingRecord.fromJson({...body, 'id': id, 'status': body['status'] ?? 'SCHEDULED'}));
  }

  Future<List<OfficeVisitor>> listVisitors() => _repo.listVisitors();
  Future<OfficeVisitor> registerVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ov-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveVisitor(OfficeVisitor.fromJson({...body, 'id': id, 'timeIn': body['timeIn'] ?? DateTime.now().toIso8601String(), 'status': 'ON_PREMISES'}));
  }

  Future<OfficeVisitor> exitVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listVisitors();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visitor not found'));
    return _repo.saveVisitor(current.copyWith(timeOut: body['timeOut'] as String? ?? DateTime.now().toIso8601String(), status: 'EXITED'));
  }

  Future<List<AdminDocument>> listDocuments() => _repo.listDocuments();
  Future<AdminDocument> uploadDocument(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'doc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveDocument(AdminDocument.fromJson({...body, 'id': id, 'uploadDate': body['uploadDate'] ?? DateTime.now().toIso8601String().split('T').first, 'status': body['status'] ?? 'PENDING'}));
  }

  Future<List<CertificateRequest>> listCertificates() => _repo.listCertificates();
  Future<CertificateRequest> createCertificate(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'cert-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCertificate(CertificateRequest.fromJson({...body, 'id': id, 'requestDate': body['requestDate'] ?? DateTime.now().toIso8601String().split('T').first, 'approvalStatus': 'SECRETARY_DRAFT'}));
  }

  Future<CertificateRequest> submitCertificateForApproval(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listCertificates();
    final current = items.firstWhere((c) => c.id == id, orElse: () => throw StateError('Certificate not found'));
    return _repo.saveCertificate(current.copyWith(approvalStatus: 'PENDING_PRINCIPAL'));
  }

  Future<List<TransferRequest>> listTransfers() => _repo.listTransfers();
  Future<TransferRequest> processTransfer(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'tr-${DateTime.now().millisecondsSinceEpoch}';
    if (body['id'] != null) {
      final items = await _repo.listTransfers();
      final current = items.firstWhere((t) => t.id == id, orElse: () => throw StateError('Transfer not found'));
      return _repo.saveTransfer(current.copyWith(status: body['status'] as String? ?? 'PROCESSING'));
    }
    return _repo.saveTransfer(TransferRequest.fromJson({...body, 'id': id, 'requestDate': DateTime.now().toIso8601String().split('T').first, 'status': 'PENDING'}));
  }

  Future<List<OfficeCommunication>> listCommunications() => _repo.listCommunications();
  Future<OfficeCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'oc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(OfficeCommunication.fromJson({...body, 'id': id, 'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first, 'status': body['status'] ?? 'SENT'}));
  }

  Future<List<AdmissionRequest>> listAdmissions() => _repo.listAdmissions();
  Future<AdmissionRequest> updateAdmission(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listAdmissions();
    final current = items.firstWhere((a) => a.id == id, orElse: () => throw StateError('Admission not found'));
    return _repo.saveAdmission(AdmissionRequest(
      id: current.id,
      applicantName: current.applicantName,
      classApplied: current.classApplied,
      submittedDate: current.submittedDate,
      documentsStatus: body['documentsStatus'] as String? ?? current.documentsStatus,
      status: body['status'] as String? ?? current.status,
    ));
  }

  Future<Map<String, dynamic>> reports() async {
    final visitors = await _repo.listVisitors();
    final correspondence = await _repo.listCorrespondence();
    final meetings = await _repo.listMeetings();
    final students = await _repo.listStudents();
    final documents = await _repo.listDocuments();
    final certificates = await _repo.listCertificates();
    final transfers = await _repo.listTransfers();
    return {
      'visitorReport': visitors.map((v) => v.toJson()).toList(),
      'correspondenceReport': correspondence.map((c) => c.toJson()).toList(),
      'meetingReport': meetings.map((m) => m.toJson()).toList(),
      'studentRecordsReport': students.map((s) => s.toJson()).toList(),
      'documentReport': documents.map((d) => d.toJson()).toList(),
      'lettersIssued': certificates.where((c) => c.approvalStatus == 'APPROVED').length,
      'certificatesIssued': certificates.where((c) => c.approvalStatus == 'APPROVED').length,
      'transferRequests': transfers.map((t) => t.toJson()).toList(),
    };
  }
}
