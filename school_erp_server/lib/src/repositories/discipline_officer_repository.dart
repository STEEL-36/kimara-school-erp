import 'package:school_erp_server/src/models/discipline_officer.dart';

abstract class DisciplineOfficerRepository {
  Future<List<DisciplineCase>> listCases();
  Future<DisciplineCase> saveCase(DisciplineCase record);
  Future<List<StudentWarning>> listWarnings();
  Future<StudentWarning> saveWarning(StudentWarning record);
  Future<List<SuspensionRecord>> listSuspensions();
  Future<SuspensionRecord> saveSuspension(SuspensionRecord record);
  Future<List<ExpulsionRecommendation>> listExpulsions();
  Future<ExpulsionRecommendation> saveExpulsion(ExpulsionRecommendation record);
  Future<List<CounselingReferral>> listReferrals();
  Future<CounselingReferral> saveReferral(CounselingReferral record);
  Future<List<ParentDisciplineCommunication>> listCommunications();
  Future<ParentDisciplineCommunication> saveCommunication(ParentDisciplineCommunication record);
  Future<List<PositiveConductRecord>> listPositiveConduct();
  Future<PositiveConductRecord> savePositiveConduct(PositiveConductRecord record);
  Future<List<SchoolConductRule>> listRules();
}

class InMemoryDisciplineOfficerRepository implements DisciplineOfficerRepository {
  static final shared = InMemoryDisciplineOfficerRepository();

  static final _cases = <DisciplineCase>[];

  static final _warnings = <StudentWarning>[];

  static final _suspensions = <SuspensionRecord>[];

  static final _expulsions = <ExpulsionRecommendation>[];
  static final _referrals = <CounselingReferral>[];

  static final _communications = <ParentDisciplineCommunication>[];

  static final _positive = <PositiveConductRecord>[];

  static final _rules = <SchoolConductRule>[];

  static int _caseCounter = 17;

  @override
  Future<List<DisciplineCase>> listCases() async => List.from(_cases);

  @override
  Future<DisciplineCase> saveCase(DisciplineCase record) async {
    final i = _cases.indexWhere((c) => c.id == record.id);
    if (i >= 0) {
      _cases[i] = record;
    } else {
      _cases.add(record);
    }
    return record;
  }

  static String nextCaseNumber() {
    final n = _caseCounter++;
    return 'DISC-2025-${n.toString().padLeft(3, '0')}';
  }

  @override
  Future<List<StudentWarning>> listWarnings() async => List.from(_warnings);

  @override
  Future<StudentWarning> saveWarning(StudentWarning record) async {
    _warnings.add(record);
    return record;
  }

  @override
  Future<List<SuspensionRecord>> listSuspensions() async => List.from(_suspensions);

  @override
  Future<SuspensionRecord> saveSuspension(SuspensionRecord record) async {
    _suspensions.add(record);
    return record;
  }

  @override
  Future<List<ExpulsionRecommendation>> listExpulsions() async => List.from(_expulsions);

  @override
  Future<ExpulsionRecommendation> saveExpulsion(ExpulsionRecommendation record) async {
    _expulsions.add(record);
    return record;
  }

  @override
  Future<List<CounselingReferral>> listReferrals() async => List.from(_referrals);

  @override
  Future<CounselingReferral> saveReferral(CounselingReferral record) async {
    _referrals.add(record);
    return record;
  }

  @override
  Future<List<ParentDisciplineCommunication>> listCommunications() async => List.from(_communications);

  @override
  Future<ParentDisciplineCommunication> saveCommunication(ParentDisciplineCommunication record) async {
    _communications.add(record);
    return record;
  }

  @override
  Future<List<PositiveConductRecord>> listPositiveConduct() async => List.from(_positive);

  @override
  Future<PositiveConductRecord> savePositiveConduct(PositiveConductRecord record) async {
    _positive.add(record);
    return record;
  }

  @override
  Future<List<SchoolConductRule>> listRules() async => List.from(_rules);
}
