import 'package:school_erp_server/src/models/school_director.dart';
import 'package:school_erp_server/src/models/school_tenant.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_director_repository.dart';

class CatalogSchoolDirectorRepository implements SchoolDirectorRepository {
  CatalogSchoolDirectorRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemorySchoolDirectorRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  String _sid(String? schoolId) =>
      (schoolId == null || schoolId.isEmpty) ? this.schoolId : schoolId;

  @override
  Future<List<SchoolTenant>> listSchools() async {
    final rows = await _r('director-schools').listForSchool(schoolId);
    if (rows.isEmpty) return _mem.listSchools();
    return rows.map((j) => SchoolTenant.fromJson(j)).toList();
  }

  @override
  Future<List<ExecutiveApproval>> listApprovals({String? schoolId}) async {
    final sid = _sid(schoolId);
    final items = await catalogList(
      store: _r('director-approvals'),
      schoolId: sid,
      fallback: () => _mem.listApprovals(schoolId: sid),
      fromJson: ExecutiveApproval.fromJson,
    );
    if (schoolId == null || schoolId.isEmpty) return items;
    return items.where((a) => a.schoolId == schoolId).toList();
  }

  @override
  Future<ExecutiveApproval> saveApproval(ExecutiveApproval record) => catalogSave(
        store: _r('director-approvals'),
        schoolId: record.schoolId.isNotEmpty ? record.schoolId : schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<StrategicGoal>> listGoals({String? schoolId}) async {
    final sid = _sid(schoolId);
    final items = await catalogList(
      store: _r('director-goals'),
      schoolId: sid,
      fallback: () => _mem.listGoals(schoolId: sid),
      fromJson: StrategicGoal.fromJson,
    );
    if (schoolId == null || schoolId.isEmpty) return items;
    return items.where((g) => g.schoolId == schoolId).toList();
  }

  @override
  Future<StrategicGoal> saveGoal(StrategicGoal record) => catalogSave(
        store: _r('director-goals'),
        schoolId: record.schoolId.isNotEmpty ? record.schoolId : schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<RiskItem>> listRisks({String? schoolId}) async {
    final sid = _sid(schoolId);
    final items = await catalogList(
      store: _r('director-risks'),
      schoolId: sid,
      fallback: () => _mem.listRisks(schoolId: sid),
      fromJson: RiskItem.fromJson,
    );
    if (schoolId == null || schoolId.isEmpty) return items;
    return items.where((r) => r.schoolId == schoolId).toList();
  }

  @override
  Future<List<ComplianceRecord>> listCompliance({String? schoolId}) async {
    final sid = _sid(schoolId);
    final items = await catalogList(
      store: _r('director-compliance'),
      schoolId: sid,
      fallback: () => _mem.listCompliance(schoolId: sid),
      fromJson: ComplianceRecord.fromJson,
    );
    if (schoolId == null || schoolId.isEmpty) return items;
    return items.where((c) => c.schoolId == schoolId).toList();
  }

  @override
  Future<List<AuditLogEntry>> listAuditLogs({String? schoolId}) async {
    final sid = _sid(schoolId);
    final items = await catalogList(
      store: _r('director-audit-logs'),
      schoolId: sid,
      fallback: () => _mem.listAuditLogs(schoolId: sid),
      fromJson: AuditLogEntry.fromJson,
    );
    if (schoolId == null || schoolId.isEmpty) return items;
    return items.where((e) => e.schoolId == schoolId).toList();
  }
}
