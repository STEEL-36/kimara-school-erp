import 'package:school_erp_server/src/models/school_secretary.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_secretary_repository.dart';

class CatalogSchoolSecretaryRepository implements SchoolSecretaryRepository {
  CatalogSchoolSecretaryRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemorySchoolSecretaryRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<StudentAdminProfile>> listStudents() => catalogList(
        store: _r('secretary-students'),
        schoolId: schoolId,
        fallback: _mem.listStudents,
        fromJson: StudentAdminProfile.fromJson,
      );

  @override
  Future<StudentAdminProfile> saveStudent(StudentAdminProfile record) => catalogSave(
        store: _r('secretary-students'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<StaffAdminRecord>> listStaff() => catalogList(
        store: _r('secretary-staff'),
        schoolId: schoolId,
        fallback: _mem.listStaff,
        fromJson: StaffAdminRecord.fromJson,
      );

  @override
  Future<List<CorrespondenceRecord>> listCorrespondence() => catalogList(
        store: _r('secretary-correspondence'),
        schoolId: schoolId,
        fallback: _mem.listCorrespondence,
        fromJson: CorrespondenceRecord.fromJson,
      );

  @override
  Future<CorrespondenceRecord> saveCorrespondence(CorrespondenceRecord record) => catalogSave(
        store: _r('secretary-correspondence'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<MeetingRecord>> listMeetings() => catalogList(
        store: _r('secretary-meetings'),
        schoolId: schoolId,
        fallback: _mem.listMeetings,
        fromJson: MeetingRecord.fromJson,
      );

  @override
  Future<MeetingRecord> saveMeeting(MeetingRecord record) => catalogSave(
        store: _r('secretary-meetings'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<OfficeVisitor>> listVisitors() => catalogList(
        store: _r('secretary-visitors'),
        schoolId: schoolId,
        fallback: _mem.listVisitors,
        fromJson: OfficeVisitor.fromJson,
      );

  @override
  Future<OfficeVisitor> saveVisitor(OfficeVisitor record) => catalogSave(
        store: _r('secretary-visitors'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<AdminDocument>> listDocuments() => catalogList(
        store: _r('secretary-documents'),
        schoolId: schoolId,
        fallback: _mem.listDocuments,
        fromJson: AdminDocument.fromJson,
      );

  @override
  Future<AdminDocument> saveDocument(AdminDocument record) => catalogSave(
        store: _r('secretary-documents'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<CertificateRequest>> listCertificates() => catalogList(
        store: _r('secretary-certificates'),
        schoolId: schoolId,
        fallback: _mem.listCertificates,
        fromJson: CertificateRequest.fromJson,
      );

  @override
  Future<CertificateRequest> saveCertificate(CertificateRequest record) => catalogSave(
        store: _r('secretary-certificates'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<TransferRequest>> listTransfers() => catalogList(
        store: _r('secretary-transfers'),
        schoolId: schoolId,
        fallback: _mem.listTransfers,
        fromJson: TransferRequest.fromJson,
      );

  @override
  Future<TransferRequest> saveTransfer(TransferRequest record) => catalogSave(
        store: _r('secretary-transfers'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<OfficeCommunication>> listCommunications() => catalogList(
        store: _r('secretary-communications'),
        schoolId: schoolId,
        fallback: _mem.listCommunications,
        fromJson: OfficeCommunication.fromJson,
      );

  @override
  Future<OfficeCommunication> saveCommunication(OfficeCommunication record) => catalogSave(
        store: _r('secretary-communications'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<AdmissionRequest>> listAdmissions() => catalogList(
        store: _r('secretary-admissions'),
        schoolId: schoolId,
        fallback: _mem.listAdmissions,
        fromJson: AdmissionRequest.fromJson,
      );

  @override
  Future<AdmissionRequest> saveAdmission(AdmissionRequest record) => catalogSave(
        store: _r('secretary-admissions'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
