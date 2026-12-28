import 'package:school_erp_server/src/models/headmaster.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';

class CatalogHeadmasterRepository implements HeadmasterRepository {
  CatalogHeadmasterRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryHeadmasterRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  String nextAdmissionNumber() {
    final year = DateTime.now().year;
    final n = DateTime.now().millisecondsSinceEpoch % 100000;
    return 'ADM-$year-$n';
  }

  @override
  Future<List<AdmissionApplication>> listAdmissions() => catalogList(
        store: _r('headmaster-admissions'),
        schoolId: schoolId,
        fallback: _mem.listAdmissions,
        fromJson: AdmissionApplication.fromJson,
      );

  @override
  Future<AdmissionApplication> saveAdmission(AdmissionApplication record) => catalogSave(
        store: _r('headmaster-admissions'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HeadmasterStudentRecord>> listStudents() => catalogList(
        store: _r('headmaster-students'),
        schoolId: schoolId,
        fallback: _mem.listStudents,
        fromJson: HeadmasterStudentRecord.fromJson,
      );

  @override
  Future<HeadmasterStudentRecord> saveStudent(HeadmasterStudentRecord record) => catalogSave(
        store: _r('headmaster-students'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HeadmasterApproval>> listApprovals() => catalogList(
        store: _r('headmaster-approvals'),
        schoolId: schoolId,
        fallback: _mem.listApprovals,
        fromJson: HeadmasterApproval.fromJson,
      );

  @override
  Future<HeadmasterApproval> saveApproval(HeadmasterApproval record) => catalogSave(
        store: _r('headmaster-approvals'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HeadmasterAuditLog>> listAuditLogs() => catalogList(
        store: _r('headmaster-audit'),
        schoolId: schoolId,
        fallback: _mem.listAuditLogs,
        fromJson: HeadmasterAuditLog.fromJson,
      );

  @override
  Future<HeadmasterAuditLog> appendAuditLog(HeadmasterAuditLog record) => catalogSave(
        store: _r('headmaster-audit'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
