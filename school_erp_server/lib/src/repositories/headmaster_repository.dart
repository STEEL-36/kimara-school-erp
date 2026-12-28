import 'package:school_erp_server/src/models/headmaster.dart';

abstract class HeadmasterRepository {
  String nextAdmissionNumber();

  Future<List<AdmissionApplication>> listAdmissions();
  Future<AdmissionApplication> saveAdmission(AdmissionApplication record);
  Future<List<HeadmasterStudentRecord>> listStudents();
  Future<HeadmasterStudentRecord> saveStudent(HeadmasterStudentRecord record);
  Future<List<HeadmasterApproval>> listApprovals();
  Future<HeadmasterApproval> saveApproval(HeadmasterApproval record);
  Future<List<HeadmasterAuditLog>> listAuditLogs();
  Future<HeadmasterAuditLog> appendAuditLog(HeadmasterAuditLog record);
}

class InMemoryHeadmasterRepository implements HeadmasterRepository {
  static final shared = InMemoryHeadmasterRepository();

  static final _admissions = <AdmissionApplication>[];

  static final _students = <HeadmasterStudentRecord>[];

  static final _approvals = <HeadmasterApproval>[];

  static final _auditLogs = <HeadmasterAuditLog>[];

  static int _admissionSeq = 1043;

  @override
  String nextAdmissionNumber() {
    final n = _admissionSeq++;
    return 'ADM-2025-$n';
  }

  @override
  Future<List<AdmissionApplication>> listAdmissions() async => List.from(_admissions);

  @override
  Future<AdmissionApplication> saveAdmission(AdmissionApplication record) async {
    final i = _admissions.indexWhere((a) => a.id == record.id);
    if (i >= 0) {
      _admissions[i] = record;
    } else {
      _admissions.add(record);
    }
    return record;
  }

  @override
  Future<List<HeadmasterStudentRecord>> listStudents() async => List.from(_students);

  @override
  Future<HeadmasterStudentRecord> saveStudent(HeadmasterStudentRecord record) async {
    final i = _students.indexWhere((s) => s.id == record.id);
    if (i >= 0) {
      _students[i] = record;
    } else {
      _students.add(record);
    }
    return record;
  }

  @override
  Future<List<HeadmasterApproval>> listApprovals() async => List.from(_approvals);

  @override
  Future<HeadmasterApproval> saveApproval(HeadmasterApproval record) async {
    final i = _approvals.indexWhere((a) => a.id == record.id);
    if (i >= 0) {
      _approvals[i] = record;
    } else {
      _approvals.add(record);
    }
    return record;
  }

  @override
  Future<List<HeadmasterAuditLog>> listAuditLogs() async => List.from(_auditLogs);

  @override
  Future<HeadmasterAuditLog> appendAuditLog(HeadmasterAuditLog record) async {
    _auditLogs.insert(0, record);
    return record;
  }
}
