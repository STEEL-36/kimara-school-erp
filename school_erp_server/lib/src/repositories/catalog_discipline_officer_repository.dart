import 'package:school_erp_server/src/models/discipline_officer.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/discipline_officer_repository.dart';

class CatalogDisciplineOfficerRepository implements DisciplineOfficerRepository {
  CatalogDisciplineOfficerRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryDisciplineOfficerRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<DisciplineCase>> listCases() => catalogList(
        store: _r('discipline-cases'),
        schoolId: schoolId,
        fallback: _mem.listCases,
        fromJson: DisciplineCase.fromJson,
      );

  @override
  Future<DisciplineCase> saveCase(DisciplineCase record) => catalogSave(
        store: _r('discipline-cases'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<StudentWarning>> listWarnings() => catalogList(
        store: _r('discipline-warnings'),
        schoolId: schoolId,
        fallback: _mem.listWarnings,
        fromJson: StudentWarning.fromJson,
      );

  @override
  Future<StudentWarning> saveWarning(StudentWarning record) => catalogSave(
        store: _r('discipline-warnings'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SuspensionRecord>> listSuspensions() => catalogList(
        store: _r('discipline-suspensions'),
        schoolId: schoolId,
        fallback: _mem.listSuspensions,
        fromJson: SuspensionRecord.fromJson,
      );

  @override
  Future<SuspensionRecord> saveSuspension(SuspensionRecord record) => catalogSave(
        store: _r('discipline-suspensions'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<ExpulsionRecommendation>> listExpulsions() => catalogList(
        store: _r('discipline-expulsions'),
        schoolId: schoolId,
        fallback: _mem.listExpulsions,
        fromJson: ExpulsionRecommendation.fromJson,
      );

  @override
  Future<ExpulsionRecommendation> saveExpulsion(ExpulsionRecommendation record) => catalogSave(
        store: _r('discipline-expulsions'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<CounselingReferral>> listReferrals() => catalogList(
        store: _r('discipline-referrals'),
        schoolId: schoolId,
        fallback: _mem.listReferrals,
        fromJson: CounselingReferral.fromJson,
      );

  @override
  Future<CounselingReferral> saveReferral(CounselingReferral record) => catalogSave(
        store: _r('discipline-referrals'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<ParentDisciplineCommunication>> listCommunications() => catalogList(
        store: _r('discipline-communications'),
        schoolId: schoolId,
        fallback: _mem.listCommunications,
        fromJson: ParentDisciplineCommunication.fromJson,
      );

  @override
  Future<ParentDisciplineCommunication> saveCommunication(ParentDisciplineCommunication record) =>
      catalogSave(
        store: _r('discipline-communications'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<PositiveConductRecord>> listPositiveConduct() => catalogList(
        store: _r('discipline-positive'),
        schoolId: schoolId,
        fallback: _mem.listPositiveConduct,
        fromJson: PositiveConductRecord.fromJson,
      );

  @override
  Future<PositiveConductRecord> savePositiveConduct(PositiveConductRecord record) => catalogSave(
        store: _r('discipline-positive'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SchoolConductRule>> listRules() => catalogList(
        store: _r('discipline-rules'),
        schoolId: schoolId,
        fallback: _mem.listRules,
        fromJson: SchoolConductRule.fromJson,
      );
}
