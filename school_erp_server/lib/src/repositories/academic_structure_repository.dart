import 'package:school_erp_server/src/models/academic_history.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/curriculum.dart';
import 'package:school_erp_server/src/models/examination.dart';
import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/models/timetable_slot.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';

abstract class AcademicStructureRepository {
  Future<List<AcademicYear>> listYears();
  Future<AcademicYear?> getYear(String id);
  Future<AcademicYear?> getActiveYear();
  Future<AcademicYear> saveYear(AcademicYear year);
  Future<AcademicTerm?> getTerm(String termId);
  Future<AcademicTerm> saveTerm(AcademicTerm term);

  Future<List<GradingScheme>> listGradingSchemes();
  Future<GradingScheme?> getGradingScheme(String id);
  Future<GradingScheme> saveGradingScheme(GradingScheme scheme);
  Future<bool> deleteGradingScheme(String id);

  Future<List<MarkSheet>> listMarkSheets({String? status, MarkSheetQuery? query});
  Future<MarkSheet?> getMarkSheet(String id);
  Future<MarkSheet?> getMarkSheetByAssessmentId(String assessmentId);
  Future<MarkSheet> saveMarkSheet(MarkSheet sheet);

  Future<List<Examination>> listExaminations();
  Future<Examination?> getExamination(String id);
  Future<Examination> saveExamination(Examination exam);
  Future<List<ExamScheduleSlot>> listExamSchedules(String examinationId);
  Future<ExamScheduleSlot> saveExamSchedule(ExamScheduleSlot slot);

  Future<List<TimetableSlot>> listTimetableSlots({String? status});
  Future<TimetableSlot> saveTimetableSlot(TimetableSlot slot);
  Future<bool> deleteTimetableSlot(String id);

  Future<List<ResultBundle>> listResultBundles({String? className});
  Future<ResultBundle> saveResultBundle(ResultBundle bundle);

  Future<List<PromotionCandidate>> listPromotions({String? status});
  Future<PromotionCandidate> savePromotion(PromotionCandidate candidate);

  Future<List<ReportCard>> listReportCards({String? className, String? status, String? studentId});
  Future<ReportCard> saveReportCard(ReportCard card);

  Future<List<StudentAcademicSnapshot>> listAcademicHistory(String studentId);
  Future<StudentAcademicSnapshot> saveAcademicSnapshot(StudentAcademicSnapshot snapshot);

  Future<List<AcademicAnnouncement>> listAnnouncements();
  Future<AcademicAnnouncement> saveAnnouncement(AcademicAnnouncement item);

  Future<List<CurriculumSubject>> listCurriculumSubjects();
  Future<CurriculumSubject> saveCurriculumSubject(CurriculumSubject subject);
  Future<List<SubjectAssignment>> listSubjectAssignments({String? className});
  Future<SubjectAssignment> saveSubjectAssignment(SubjectAssignment assignment);
  Future<List<TeacherAllocation>> listTeacherAllocations({String? teacherName});
  Future<TeacherAllocation> saveTeacherAllocation(TeacherAllocation allocation);

  Future<List<SubjectGroup>> listSubjectGroups({String? className});
  Future<SubjectGroup> saveSubjectGroup(SubjectGroup group);
  Future<bool> deleteSubjectGroup(String id);

  // School structure (multi-tenant configuration)
  Future<Map<String, dynamic>> createSchoolStructure(Map<String, dynamic> body);
  Future<Map<String, dynamic>> updateSchoolStructure(String schoolId, Map<String, dynamic> body);
  Future<List<Map<String, dynamic>>> generateAcademicLevelsPreview(SchoolStructureType type);
  Future<List<Map<String, dynamic>>> getAcademicLevelsForSchool(String schoolId);
}

class InMemoryAcademicStructureRepository implements AcademicStructureRepository {
  static final InMemoryAcademicStructureRepository shared = InMemoryAcademicStructureRepository._();

  factory InMemoryAcademicStructureRepository() => shared;

  InMemoryAcademicStructureRepository._();

  final SchoolConfigRepository _schoolConfig = InMemorySchoolConfigRepository.shared;
  late final SchoolSetupService _schoolSetup = SchoolSetupService(_schoolConfig);

  static final _years = <AcademicYear>[];

  static final _gradingSchemes = <GradingScheme>[];

  static final _examinations = <Examination>[];

  static final _examSchedules = <ExamScheduleSlot>[];

  static final _timetableSlots = <TimetableSlot>[];

  static final _resultBundles = <ResultBundle>[];

  static final _promotions = <PromotionCandidate>[];

  static final _reportCards = <ReportCard>[];

  static final _announcements = <AcademicAnnouncement>[];

  static final _curriculumSubjects = <CurriculumSubject>[];

  static final _subjectAssignments = <SubjectAssignment>[];

  static final _teacherAllocations = <TeacherAllocation>[];

  static final _subjectGroups = <SubjectGroup>[];

  static final _markSheets = <MarkSheet>[];

  static final _academicHistory = <StudentAcademicSnapshot>[];

  @override
  Future<List<AcademicYear>> listYears() async => List.from(_years);

  @override
  Future<AcademicYear?> getYear(String id) async {
    for (final y in _years) {
      if (y.id == id) return y;
    }
    return null;
  }

  @override
  Future<AcademicYear?> getActiveYear() async {
    for (final y in _years) {
      if (y.status == 'ACTIVE') return y;
    }
    return null;
  }

  @override
  Future<AcademicYear> saveYear(AcademicYear year) async {
    final index = _years.indexWhere((y) => y.id == year.id);
    if (index >= 0) {
      _years[index] = year;
    } else {
      _years.add(year);
    }
    return year;
  }

  @override
  Future<AcademicTerm?> getTerm(String termId) async {
    for (final y in _years) {
      for (final t in y.terms) {
        if (t.id == termId) return t;
      }
    }
    return null;
  }

  @override
  Future<AcademicTerm> saveTerm(AcademicTerm term) async {
    final yearIndex = _years.indexWhere((y) => y.id == term.academicYearId);
    if (yearIndex < 0) throw StateError('Academic year not found');
    final year = _years[yearIndex];
    final terms = List<AcademicTerm>.from(year.terms);
    final termIndex = terms.indexWhere((t) => t.id == term.id);
    if (termIndex >= 0) {
      terms[termIndex] = term;
    } else {
      terms.add(term);
    }
    _years[yearIndex] = year.copyWith(terms: terms);
    return term;
  }

  @override
  Future<List<GradingScheme>> listGradingSchemes() async => List.from(_gradingSchemes);

  @override
  Future<GradingScheme?> getGradingScheme(String id) async {
    for (final s in _gradingSchemes) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<GradingScheme> saveGradingScheme(GradingScheme scheme) async {
    final index = _gradingSchemes.indexWhere((s) => s.id == scheme.id);
    if (index >= 0) {
      _gradingSchemes[index] = scheme;
    } else {
      _gradingSchemes.add(scheme);
    }
    return scheme;
  }

  @override
  Future<bool> deleteGradingScheme(String id) async {
    final before = _gradingSchemes.length;
    _gradingSchemes.removeWhere((s) => s.id == id);
    return _gradingSchemes.length < before;
  }

  @override
  Future<List<MarkSheet>> listMarkSheets({String? status, MarkSheetQuery? query}) async {
    var items = List<MarkSheet>.from(_markSheets);
    if (status != null) items = items.where((s) => s.status == status).toList();
    if (query != null) items = items.where((s) => s.matchesQuery(query)).toList();
    return items;
  }

  @override
  Future<MarkSheet?> getMarkSheet(String id) async {
    for (final s in _markSheets) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<MarkSheet?> getMarkSheetByAssessmentId(String assessmentId) async {
    for (final s in _markSheets) {
      if (s.assessmentId == assessmentId) return s;
    }
    return null;
  }

  @override
  Future<MarkSheet> saveMarkSheet(MarkSheet sheet) async {
    final index = _markSheets.indexWhere((s) => s.id == sheet.id);
    if (index >= 0) {
      _markSheets[index] = sheet;
    } else {
      _markSheets.add(sheet);
    }
    return sheet;
  }

  @override
  Future<List<Examination>> listExaminations() async => List.from(_examinations);

  @override
  Future<Examination?> getExamination(String id) async {
    for (final e in _examinations) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<Examination> saveExamination(Examination exam) async {
    final index = _examinations.indexWhere((e) => e.id == exam.id);
    if (index >= 0) {
      _examinations[index] = exam;
    } else {
      _examinations.add(exam);
    }
    return exam;
  }

  @override
  Future<List<ExamScheduleSlot>> listExamSchedules(String examinationId) async =>
      _examSchedules.where((s) => s.examinationId == examinationId).toList();

  @override
  Future<ExamScheduleSlot> saveExamSchedule(ExamScheduleSlot slot) async {
    final index = _examSchedules.indexWhere((s) => s.id == slot.id);
    if (index >= 0) {
      _examSchedules[index] = slot;
    } else {
      _examSchedules.add(slot);
    }
    return slot;
  }

  @override
  Future<List<TimetableSlot>> listTimetableSlots({String? status}) async {
    if (status == null) return List.from(_timetableSlots);
    return _timetableSlots.where((s) => s.status == status).toList();
  }

  @override
  Future<TimetableSlot> saveTimetableSlot(TimetableSlot slot) async {
    final index = _timetableSlots.indexWhere((s) => s.id == slot.id);
    if (index >= 0) {
      _timetableSlots[index] = slot;
    } else {
      _timetableSlots.add(slot);
    }
    return slot;
  }

  @override
  Future<bool> deleteTimetableSlot(String id) async {
    final before = _timetableSlots.length;
    _timetableSlots.removeWhere((s) => s.id == id);
    return _timetableSlots.length < before;
  }

  @override
  Future<List<ResultBundle>> listResultBundles({String? className}) async {
    if (className == null) return List.from(_resultBundles);
    return _resultBundles.where((r) => r.className == className).toList();
  }

  @override
  Future<ResultBundle> saveResultBundle(ResultBundle bundle) async {
    final index = _resultBundles.indexWhere((r) => r.id == bundle.id);
    if (index >= 0) {
      _resultBundles[index] = bundle;
    } else {
      _resultBundles.add(bundle);
    }
    return bundle;
  }

  @override
  Future<List<PromotionCandidate>> listPromotions({String? status}) async {
    if (status == null) return List.from(_promotions);
    return _promotions.where((p) => p.status == status).toList();
  }

  @override
  Future<PromotionCandidate> savePromotion(PromotionCandidate candidate) async {
    final index = _promotions.indexWhere((p) => p.id == candidate.id);
    if (index >= 0) {
      _promotions[index] = candidate;
    } else {
      _promotions.add(candidate);
    }
    return candidate;
  }

  @override
  Future<List<ReportCard>> listReportCards({String? className, String? status, String? studentId}) async {
    var items = List<ReportCard>.from(_reportCards);
    if (className != null) items = items.where((r) => r.className == className).toList();
    if (status != null) items = items.where((r) => r.status == status).toList();
    if (studentId != null) items = items.where((r) => r.studentId == studentId).toList();
    return items;
  }

  @override
  Future<List<StudentAcademicSnapshot>> listAcademicHistory(String studentId) async =>
      _academicHistory.where((h) => h.studentId == studentId).toList();

  @override
  Future<StudentAcademicSnapshot> saveAcademicSnapshot(StudentAcademicSnapshot snapshot) async {
    final index = _academicHistory.indexWhere((h) => h.id == snapshot.id);
    if (index >= 0) {
      _academicHistory[index] = snapshot;
    } else {
      _academicHistory.add(snapshot);
    }
    return snapshot;
  }

  @override
  Future<ReportCard> saveReportCard(ReportCard card) async {
    final index = _reportCards.indexWhere((r) => r.id == card.id);
    if (index >= 0) {
      _reportCards[index] = card;
    } else {
      _reportCards.add(card);
    }
    return card;
  }

  @override
  Future<List<AcademicAnnouncement>> listAnnouncements() async => List.from(_announcements);

  @override
  Future<AcademicAnnouncement> saveAnnouncement(AcademicAnnouncement item) async {
    final index = _announcements.indexWhere((a) => a.id == item.id);
    if (index >= 0) {
      _announcements[index] = item;
    } else {
      _announcements.add(item);
    }
    return item;
  }

  @override
  Future<List<CurriculumSubject>> listCurriculumSubjects() async => List.from(_curriculumSubjects);

  @override
  Future<CurriculumSubject> saveCurriculumSubject(CurriculumSubject subject) async {
    final index = _curriculumSubjects.indexWhere((s) => s.id == subject.id);
    if (index >= 0) {
      _curriculumSubjects[index] = subject;
    } else {
      _curriculumSubjects.add(subject);
    }
    return subject;
  }

  @override
  Future<List<SubjectAssignment>> listSubjectAssignments({String? className}) async {
    if (className == null) return List.from(_subjectAssignments);
    return _subjectAssignments.where((a) => a.className == className).toList();
  }

  @override
  Future<SubjectAssignment> saveSubjectAssignment(SubjectAssignment assignment) async {
    final index = _subjectAssignments.indexWhere((a) => a.id == assignment.id);
    if (index >= 0) {
      _subjectAssignments[index] = assignment;
    } else {
      _subjectAssignments.add(assignment);
    }
    return assignment;
  }

  @override
  Future<List<TeacherAllocation>> listTeacherAllocations({String? teacherName}) async {
    if (teacherName == null) return List.from(_teacherAllocations);
    return _teacherAllocations.where((a) => a.teacherName == teacherName).toList();
  }

  @override
  Future<TeacherAllocation> saveTeacherAllocation(TeacherAllocation allocation) async {
    final index = _teacherAllocations.indexWhere((a) => a.id == allocation.id);
    if (index >= 0) {
      _teacherAllocations[index] = allocation;
    } else {
      _teacherAllocations.add(allocation);
    }
    return allocation;
  }

  @override
  Future<List<SubjectGroup>> listSubjectGroups({String? className}) async {
    if (className == null || className.isEmpty) return List.from(_subjectGroups);
    return _subjectGroups.where((g) => g.className == className).toList();
  }

  @override
  Future<SubjectGroup> saveSubjectGroup(SubjectGroup group) async {
    final index = _subjectGroups.indexWhere((g) => g.id == group.id);
    if (index >= 0) {
      _subjectGroups[index] = group;
    } else {
      _subjectGroups.add(group);
    }
    return group;
  }

  @override
  Future<bool> deleteSubjectGroup(String id) async {
    final before = _subjectGroups.length;
    _subjectGroups.removeWhere((g) => g.id == id);
    return _subjectGroups.length < before;
  }

  @override
  Future<Map<String, dynamic>> createSchoolStructure(Map<String, dynamic> body) async {
    final structure = await _schoolSetup.createSchoolStructureOnly(body);
    final config = await SchoolRuntimeService(_schoolConfig).getRuntimeConfig(structure.schoolId);
    return config.toJson();
  }

  @override
  Future<Map<String, dynamic>> updateSchoolStructure(String schoolId, Map<String, dynamic> body) async {
    await _schoolSetup.updateSchoolStructure(schoolId, body);
    return SchoolRuntimeService(_schoolConfig).getRuntimeConfig(schoolId).then((c) => c.toJson());
  }

  @override
  Future<List<Map<String, dynamic>>> generateAcademicLevelsPreview(SchoolStructureType type) async {
    return SchoolStructureCatalog.generateAcademicLevels(schoolId: 'preview', structureType: type)
        .map((l) => l.toJson())
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getAcademicLevelsForSchool(String schoolId) async {
    final classes = await _schoolConfig.listClasses(schoolId);
    return classes.map((l) => l.toJson()).toList();
  }
}
