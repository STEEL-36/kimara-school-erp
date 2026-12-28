import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/academic_history.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/curriculum.dart';
import 'package:school_erp_server/src/models/examination.dart';
import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/models/timetable_slot.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_school_config_repository.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';

/// School-scoped academic data in `academic_records`.
class MysqlAcademicStructureRepository implements AcademicStructureRepository {
  MysqlAcademicStructureRepository(this._db, this._schoolId);

  final MysqlDatabase _db;
  final String _schoolId;

  static const _year = 'ACADEMIC_YEAR';
  static const _grading = 'GRADING_SCHEME';
  static const _markSheet = 'MARK_SHEET';
  static const _exam = 'EXAMINATION';
  static const _examSchedule = 'EXAM_SCHEDULE';
  static const _ttSlot = 'TIMETABLE_SLOT';
  static const _result = 'RESULT_BUNDLE';
  static const _promotion = 'PROMOTION';
  static const _reportCard = 'REPORT_CARD';
  static const _announcement = 'ANNOUNCEMENT';
  static const _curriculum = 'CURRICULUM_SUBJECT';
  static const _subjectAssign = 'SUBJECT_ASSIGNMENT';
  static const _teacherAlloc = 'TEACHER_ALLOCATION';
  static const _subjectGroup = 'SUBJECT_GROUP';
  static const _academicHistory = 'ACADEMIC_HISTORY';

  Future<List<Map<String, dynamic>>> _listPayloads(String type, {String? status, String? refId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT id, payload_json, status FROM academic_records WHERE school_id = :schoolId AND record_type = :type';
    final params = <String, dynamic>{'schoolId': _schoolId, 'type': type};
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    if (refId != null) {
      sql += ' AND ref_id = :refId';
      params['refId'] = refId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      final payload = jsonDecode(d['payload_json']?.toString() ?? '{}') as Map<String, dynamic>;
      return {...payload, 'id': d['id'] ?? payload['id']};
    }).toList();
  }

  Future<void> _upsert(String type, String id, Map<String, dynamic> payload, {String? status, String? refId}) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO academic_records (id, school_id, record_type, status, ref_id, payload_json, created_at, updated_at)
      VALUES (:id, :schoolId, :type, :status, :refId, :payload, NOW(), NOW())
      ON DUPLICATE KEY UPDATE payload_json = VALUES(payload_json), status = VALUES(status), ref_id = VALUES(ref_id), updated_at = NOW()
      ''',
      {
        'id': id,
        'schoolId': _schoolId,
        'type': type,
        'status': status ?? payload['status'],
        'refId': refId,
        'payload': jsonEncode(payload),
      },
    );
  }

  Future<bool> _delete(String type, String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'DELETE FROM academic_records WHERE school_id = :schoolId AND record_type = :type AND id = :id',
      {'schoolId': _schoolId, 'type': type, 'id': id},
    );
    return result.affectedRows.toInt() > 0;
  }

  @override
  Future<List<AcademicYear>> listYears() async {
    final rows = await _listPayloads(_year);
    return rows.map((j) => AcademicYear.fromJson(j)).toList();
  }

  @override
  Future<AcademicYear?> getYear(String id) async {
    final years = await listYears();
    for (final y in years) {
      if (y.id == id) return y;
    }
    return null;
  }

  @override
  Future<AcademicYear?> getActiveYear() async {
    final years = await listYears();
    for (final y in years) {
      if (y.status == 'ACTIVE') return y;
    }
    return null;
  }

  @override
  Future<AcademicYear> saveYear(AcademicYear year) async {
    await _upsert(_year, year.id, year.toJson(), status: year.status);
    return year;
  }

  @override
  Future<AcademicTerm?> getTerm(String termId) async {
    for (final y in await listYears()) {
      for (final t in y.terms) {
        if (t.id == termId) return t;
      }
    }
    return null;
  }

  @override
  Future<AcademicTerm> saveTerm(AcademicTerm term) async {
    final year = await getYear(term.academicYearId);
    if (year == null) throw StateError('Academic year not found');
    final terms = List<AcademicTerm>.from(year.terms);
    final idx = terms.indexWhere((t) => t.id == term.id);
    if (idx >= 0) {
      terms[idx] = term;
    } else {
      terms.add(term);
    }
    await saveYear(year.copyWith(terms: terms));
    return term;
  }

  @override
  Future<List<GradingScheme>> listGradingSchemes() async {
    final rows = await _listPayloads(_grading);
    return rows.map((j) => GradingScheme.fromJson(j)).toList();
  }

  @override
  Future<GradingScheme?> getGradingScheme(String id) async {
    for (final s in await listGradingSchemes()) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<GradingScheme> saveGradingScheme(GradingScheme scheme) async {
    await _upsert(_grading, scheme.id, scheme.toJson());
    return scheme;
  }

  @override
  Future<bool> deleteGradingScheme(String id) => _delete(_grading, id);

  @override
  Future<List<MarkSheet>> listMarkSheets({String? status, MarkSheetQuery? query}) async {
    final rows = await _listPayloads(_markSheet, status: status);
    var sheets = rows.map((j) => MarkSheet.fromJson(j)).toList();
    if (query != null) sheets = sheets.where((s) => s.matchesQuery(query)).toList();
    return sheets;
  }

  @override
  Future<MarkSheet?> getMarkSheet(String id) async {
    for (final s in await listMarkSheets()) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<MarkSheet?> getMarkSheetByAssessmentId(String assessmentId) async {
    final rows = await _listPayloads(_markSheet, refId: assessmentId);
    if (rows.isEmpty) {
      for (final s in await listMarkSheets()) {
        if (s.assessmentId == assessmentId) return s;
      }
      return null;
    }
    return MarkSheet.fromJson(rows.first);
  }

  @override
  Future<MarkSheet> saveMarkSheet(MarkSheet sheet) async {
    await _upsert(
      _markSheet,
      sheet.id,
      sheet.toJson(),
      status: sheet.status,
      refId: sheet.assessmentId.isNotEmpty ? sheet.assessmentId : null,
    );
    return sheet;
  }

  @override
  Future<List<Examination>> listExaminations() async {
    final rows = await _listPayloads(_exam);
    return rows.map((j) => Examination.fromJson(j)).toList();
  }

  @override
  Future<Examination?> getExamination(String id) async {
    for (final e in await listExaminations()) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Future<Examination> saveExamination(Examination exam) async {
    await _upsert(_exam, exam.id, exam.toJson(), status: exam.status);
    return exam;
  }

  @override
  Future<List<ExamScheduleSlot>> listExamSchedules(String examinationId) async {
    final rows = await _listPayloads(_examSchedule, refId: examinationId);
    return rows.map((j) => ExamScheduleSlot.fromJson(j)).toList();
  }

  @override
  Future<ExamScheduleSlot> saveExamSchedule(ExamScheduleSlot slot) async {
    await _upsert(_examSchedule, slot.id, slot.toJson(), refId: slot.examinationId);
    return slot;
  }

  @override
  Future<List<TimetableSlot>> listTimetableSlots({String? status}) async {
    final rows = await _listPayloads(_ttSlot, status: status);
    return rows.map((j) => TimetableSlot.fromJson(j)).toList();
  }

  @override
  Future<TimetableSlot> saveTimetableSlot(TimetableSlot slot) async {
    await _upsert(_ttSlot, slot.id, slot.toJson(), status: slot.status);
    return slot;
  }

  @override
  Future<bool> deleteTimetableSlot(String id) => _delete(_ttSlot, id);

  @override
  Future<List<ResultBundle>> listResultBundles({String? className}) async {
    final rows = await _listPayloads(_result);
    final bundles = rows.map((j) => ResultBundle.fromJson(j)).toList();
    if (className == null) return bundles;
    return bundles.where((b) => b.className == className).toList();
  }

  @override
  Future<ResultBundle> saveResultBundle(ResultBundle bundle) async {
    await _upsert(_result, bundle.id, bundle.toJson());
    return bundle;
  }

  @override
  Future<List<PromotionCandidate>> listPromotions({String? status}) async {
    final rows = await _listPayloads(_promotion, status: status);
    return rows.map((j) => PromotionCandidate.fromJson(j)).toList();
  }

  @override
  Future<PromotionCandidate> savePromotion(PromotionCandidate candidate) async {
    await _upsert(_promotion, candidate.id, candidate.toJson(), status: candidate.status);
    return candidate;
  }

  @override
  Future<List<ReportCard>> listReportCards({String? className, String? status, String? studentId}) async {
    final rows = await _listPayloads(_reportCard, status: status);
    var cards = rows.map((j) => ReportCard.fromJson(j)).toList();
    if (className != null) cards = cards.where((c) => c.className == className).toList();
    if (studentId != null) cards = cards.where((c) => c.studentId == studentId).toList();
    return cards;
  }

  @override
  Future<List<StudentAcademicSnapshot>> listAcademicHistory(String studentId) async {
    final rows = await _listPayloads(_academicHistory, refId: studentId);
    final all = rows.map((j) => StudentAcademicSnapshot.fromJson(j)).toList();
    return all.where((h) => h.studentId == studentId).toList();
  }

  @override
  Future<StudentAcademicSnapshot> saveAcademicSnapshot(StudentAcademicSnapshot snapshot) async {
    await _upsert(
      _academicHistory,
      snapshot.id,
      snapshot.toJson(),
      refId: snapshot.studentId,
    );
    return snapshot;
  }

  @override
  Future<ReportCard> saveReportCard(ReportCard card) async {
    await _upsert(_reportCard, card.id, card.toJson(), status: card.status);
    return card;
  }

  @override
  Future<List<AcademicAnnouncement>> listAnnouncements() async {
    final rows = await _listPayloads(_announcement);
    return rows.map((j) => AcademicAnnouncement.fromJson(j)).toList();
  }

  @override
  Future<AcademicAnnouncement> saveAnnouncement(AcademicAnnouncement item) async {
    await _upsert(_announcement, item.id, item.toJson(), status: item.status);
    return item;
  }

  @override
  Future<List<CurriculumSubject>> listCurriculumSubjects() async {
    final rows = await _listPayloads(_curriculum);
    return rows.map((j) => CurriculumSubject.fromJson(j)).toList();
  }

  @override
  Future<CurriculumSubject> saveCurriculumSubject(CurriculumSubject subject) async {
    await _upsert(_curriculum, subject.id, subject.toJson());
    return subject;
  }

  @override
  Future<List<SubjectAssignment>> listSubjectAssignments({String? className}) async {
    final rows = await _listPayloads(_subjectAssign);
    var items = rows.map((j) => SubjectAssignment.fromJson(j)).toList();
    if (className != null) items = items.where((a) => a.className == className).toList();
    return items;
  }

  @override
  Future<SubjectAssignment> saveSubjectAssignment(SubjectAssignment assignment) async {
    await _upsert(_subjectAssign, assignment.id, assignment.toJson());
    return assignment;
  }

  @override
  Future<List<TeacherAllocation>> listTeacherAllocations({String? teacherName}) async {
    final rows = await _listPayloads(_teacherAlloc);
    var items = rows.map((j) => TeacherAllocation.fromJson(j)).toList();
    if (teacherName != null) {
      items = items.where((a) => a.teacherName.toLowerCase().contains(teacherName.toLowerCase())).toList();
    }
    return items;
  }

  @override
  Future<TeacherAllocation> saveTeacherAllocation(TeacherAllocation allocation) async {
    await _upsert(_teacherAlloc, allocation.id, allocation.toJson());
    return allocation;
  }

  @override
  Future<List<SubjectGroup>> listSubjectGroups({String? className}) async {
    final rows = await _listPayloads(_subjectGroup);
    var items = rows.map((j) => SubjectGroup.fromJson(j)).toList();
    if (className != null && className.isNotEmpty) {
      items = items.where((g) => g.className == className).toList();
    }
    return items;
  }

  @override
  Future<SubjectGroup> saveSubjectGroup(SubjectGroup group) async {
    await _upsert(_subjectGroup, group.id, group.toJson());
    return group;
  }

  @override
  Future<bool> deleteSubjectGroup(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'DELETE FROM academic_records WHERE school_id = :schoolId AND record_type = :type AND record_id = :id',
      {'schoolId': _schoolId, 'type': _subjectGroup, 'id': id},
    );
    return result.affectedRows.toInt() > 0;
  }

  late final SchoolConfigRepository _schoolConfig = MysqlSchoolConfigRepository(_db);
  late final SchoolSetupService _schoolSetup = SchoolSetupService(_schoolConfig);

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
