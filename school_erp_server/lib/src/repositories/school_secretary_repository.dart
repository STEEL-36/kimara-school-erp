import 'package:school_erp_server/src/models/school_secretary.dart';

abstract class SchoolSecretaryRepository {
  Future<List<StudentAdminProfile>> listStudents();
  Future<StudentAdminProfile> saveStudent(StudentAdminProfile record);
  Future<List<StaffAdminRecord>> listStaff();
  Future<List<CorrespondenceRecord>> listCorrespondence();
  Future<CorrespondenceRecord> saveCorrespondence(CorrespondenceRecord record);
  Future<List<MeetingRecord>> listMeetings();
  Future<MeetingRecord> saveMeeting(MeetingRecord record);
  Future<List<OfficeVisitor>> listVisitors();
  Future<OfficeVisitor> saveVisitor(OfficeVisitor record);
  Future<List<AdminDocument>> listDocuments();
  Future<AdminDocument> saveDocument(AdminDocument record);
  Future<List<CertificateRequest>> listCertificates();
  Future<CertificateRequest> saveCertificate(CertificateRequest record);
  Future<List<TransferRequest>> listTransfers();
  Future<TransferRequest> saveTransfer(TransferRequest record);
  Future<List<OfficeCommunication>> listCommunications();
  Future<OfficeCommunication> saveCommunication(OfficeCommunication record);
  Future<List<AdmissionRequest>> listAdmissions();
  Future<AdmissionRequest> saveAdmission(AdmissionRequest record);
}

class InMemorySchoolSecretaryRepository implements SchoolSecretaryRepository {
  static final shared = InMemorySchoolSecretaryRepository();

  static final _students = <StudentAdminProfile>[];

  static final _staff = <StaffAdminRecord>[];

  static final _correspondence = <CorrespondenceRecord>[];

  static final _meetings = <MeetingRecord>[];

  static final _visitors = <OfficeVisitor>[];

  static final _documents = <AdminDocument>[];

  static final _certificates = <CertificateRequest>[];

  static final _transfers = <TransferRequest>[];

  static final _communications = <OfficeCommunication>[];

  static final _admissions = <AdmissionRequest>[];

  @override
  Future<List<StudentAdminProfile>> listStudents() async => List.from(_students);
  @override
  Future<StudentAdminProfile> saveStudent(StudentAdminProfile record) async {
    final i = _students.indexWhere((s) => s.id == record.id);
    if (i >= 0) _students[i] = record; else _students.add(record);
    return record;
  }

  @override
  Future<List<StaffAdminRecord>> listStaff() async => List.from(_staff);
  @override
  Future<List<CorrespondenceRecord>> listCorrespondence() async => List.from(_correspondence);
  @override
  Future<CorrespondenceRecord> saveCorrespondence(CorrespondenceRecord record) async { _correspondence.add(record); return record; }
  @override
  Future<List<MeetingRecord>> listMeetings() async => List.from(_meetings);
  @override
  Future<MeetingRecord> saveMeeting(MeetingRecord record) async { _meetings.add(record); return record; }
  @override
  Future<List<OfficeVisitor>> listVisitors() async => List.from(_visitors);
  @override
  Future<OfficeVisitor> saveVisitor(OfficeVisitor record) async {
    final i = _visitors.indexWhere((v) => v.id == record.id);
    if (i >= 0) _visitors[i] = record; else _visitors.add(record);
    return record;
  }
  @override
  Future<List<AdminDocument>> listDocuments() async => List.from(_documents);
  @override
  Future<AdminDocument> saveDocument(AdminDocument record) async { _documents.add(record); return record; }
  @override
  Future<List<CertificateRequest>> listCertificates() async => List.from(_certificates);
  @override
  Future<CertificateRequest> saveCertificate(CertificateRequest record) async {
    final i = _certificates.indexWhere((c) => c.id == record.id);
    if (i >= 0) _certificates[i] = record; else _certificates.add(record);
    return record;
  }
  @override
  Future<List<TransferRequest>> listTransfers() async => List.from(_transfers);
  @override
  Future<TransferRequest> saveTransfer(TransferRequest record) async {
    final i = _transfers.indexWhere((t) => t.id == record.id);
    if (i >= 0) _transfers[i] = record; else _transfers.add(record);
    return record;
  }
  @override
  Future<List<OfficeCommunication>> listCommunications() async => List.from(_communications);
  @override
  Future<OfficeCommunication> saveCommunication(OfficeCommunication record) async { _communications.add(record); return record; }
  @override
  Future<List<AdmissionRequest>> listAdmissions() async => List.from(_admissions);
  @override
  Future<AdmissionRequest> saveAdmission(AdmissionRequest record) async {
    final i = _admissions.indexWhere((a) => a.id == record.id);
    if (i >= 0) _admissions[i] = record; else _admissions.add(record);
    return record;
  }
}
