import 'package:school_erp_server/src/models/school_director.dart';
import 'package:school_erp_server/src/models/school_tenant.dart';

abstract class SchoolDirectorRepository {
  Future<List<SchoolTenant>> listSchools();
  Future<List<ExecutiveApproval>> listApprovals({String? schoolId});
  Future<ExecutiveApproval> saveApproval(ExecutiveApproval record);
  Future<List<StrategicGoal>> listGoals({String? schoolId});
  Future<StrategicGoal> saveGoal(StrategicGoal record);
  Future<List<RiskItem>> listRisks({String? schoolId});
  Future<List<ComplianceRecord>> listCompliance({String? schoolId});
  Future<List<AuditLogEntry>> listAuditLogs({String? schoolId});
}

class InMemorySchoolDirectorRepository implements SchoolDirectorRepository {
  static final shared = InMemorySchoolDirectorRepository();

  static final schools = <SchoolTenant>[];

  static final _approvals = <ExecutiveApproval>[];

  static final _goals = <StrategicGoal>[];

  static final _risks = <RiskItem>[];

  static final _compliance = <ComplianceRecord>[];

  static final _auditLogs = <AuditLogEntry>[];

  static const _schoolMetrics = <String, Map<String, dynamic>>{};

  Map<String, dynamic> metricsForSchool(String schoolId) =>
      Map<String, dynamic>.from(_schoolMetrics[schoolId] ?? const {});

  @override
  Future<List<SchoolTenant>> listSchools() async => List.from(schools);

  @override
  Future<List<ExecutiveApproval>> listApprovals({String? schoolId}) async {
    if (schoolId == null || schoolId.isEmpty) return List.from(_approvals);
    return _approvals.where((a) => a.schoolId == schoolId).toList();
  }

  @override
  Future<ExecutiveApproval> saveApproval(ExecutiveApproval record) async {
    final i = _approvals.indexWhere((a) => a.id == record.id);
    if (i >= 0) {
      _approvals[i] = record;
    } else {
      _approvals.add(record);
    }
    return record;
  }

  @override
  Future<List<StrategicGoal>> listGoals({String? schoolId}) async {
    if (schoolId == null || schoolId.isEmpty) return List.from(_goals);
    return _goals.where((g) => g.schoolId == schoolId).toList();
  }

  @override
  Future<StrategicGoal> saveGoal(StrategicGoal record) async {
    _goals.add(record);
    return record;
  }

  @override
  Future<List<RiskItem>> listRisks({String? schoolId}) async {
    if (schoolId == null || schoolId.isEmpty) return List.from(_risks);
    return _risks.where((r) => r.schoolId == schoolId).toList();
  }

  @override
  Future<List<ComplianceRecord>> listCompliance({String? schoolId}) async {
    if (schoolId == null || schoolId.isEmpty) return List.from(_compliance);
    return _compliance.where((c) => c.schoolId == schoolId).toList();
  }

  @override
  Future<List<AuditLogEntry>> listAuditLogs({String? schoolId}) async {
    if (schoolId == null || schoolId.isEmpty) return List.from(_auditLogs);
    return _auditLogs.where((e) => e.schoolId == schoolId).toList();
  }
}
