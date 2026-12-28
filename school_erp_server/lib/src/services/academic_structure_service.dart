import 'package:school_erp_server/src/models/academic_history.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/class_teacher.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/curriculum.dart';
import 'package:school_erp_server/src/models/examination.dart';
import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/models/timetable_slot.dart';
import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/models/headmaster.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/report_card_pdf.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/academic_term_guard.dart';
import 'package:school_erp_server/src/services/student_academic_metrics.dart';
import 'package:school_erp_server/src/services/teacher_allocation_workflow_service.dart';

class AcademicStructureService {
  AcademicStructureService(
    this._repository, {
    TeacherQualificationRepository? qualifications,
    TimetableRepository? timetable,
    StudentService? students,
    ClassTeacherRepository? classTeacher,
    AttendanceRecordsRepository? attendanceRecords,
    HeadmasterRepository? headmaster,
    ExportService? exportService,
    SchoolBrandingService? brandingService,
    String? schoolId,
  })  : _qualifications = qualifications,
        _timetable = timetable,
        _students = students,
        _classTeacher = classTeacher,
        _attendanceRecords = attendanceRecords ?? NoOpAttendanceRecordsRepository(),
        _headmaster = headmaster,
        _export = exportService ?? ExportService(),
        _brandingService = brandingService,
        _schoolId = schoolId ?? '';

  static const reportCardApprovalPrefix = 'hm-rc-';

  final AcademicStructureRepository _repository;
  final TeacherQualificationRepository? _qualifications;
  final TimetableRepository? _timetable;
  final StudentService? _students;
  final ClassTeacherRepository? _classTeacher;
  final AttendanceRecordsRepository _attendanceRecords;
  final HeadmasterRepository? _headmaster;
  final ExportService _export;
  SchoolBrandingService? _brandingService;
  String _schoolId;

  void bindBranding(SchoolBrandingService service, {String schoolId = 'sch-1'}) {
    _brandingService = service;
    _schoolId = schoolId;
  }

  Future<ExportLetterhead> _resolveLetterhead() async {
    if (_brandingService != null && _schoolId.isNotEmpty) {
      final ctx = await _brandingService!.buildDocumentExportContext(_schoolId);
      return ctx.letterhead;
    }
    return ExportLetterhead.defaults();
  }

  TeacherAllocationWorkflowService get _allocationWorkflow => TeacherAllocationWorkflowService(
        repository: _repository,
        qualifications: _qualifications ?? InMemoryTeacherQualificationRepository(),
        timetable: _timetable,
      );

  Future<List<AcademicYear>> listYears() => _repository.listYears();

  Future<AcademicYear?> getActiveYear() => _repository.getActiveYear();

  Future<AcademicYear> createYear(Map<String, dynamic> body) async {
    final name = body['name'] as String? ?? '';
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = body['id'] as String? ?? 'ay-${DateTime.now().millisecondsSinceEpoch}';
    final year = AcademicYear.fromJson({
      ...body,
      'id': id,
      'status': body['status'] as String? ?? 'DRAFT',
      'terms': body['terms'] ?? [],
    });
    return _repository.saveYear(year);
  }

  Future<AcademicYear?> updateYear(String id, Map<String, dynamic> body) async {
    final current = await _repository.getYear(id);
    if (current == null) return null;
    final updated = AcademicYear.fromJson({
      ...current.toJson(),
      ...body,
      'id': id,
      'terms': current.terms.map((t) => t.toJson()).toList(),
    });
    return _repository.saveYear(updated);
  }

  Future<AcademicYear?> activateYear(String id) async {
    final years = await _repository.listYears();
    for (final y in years) {
      if (y.status == 'ACTIVE' && y.id != id) {
        await _repository.saveYear(y.copyWith(status: 'CLOSED'));
      }
    }
    final target = await _repository.getYear(id);
    if (target == null) return null;
    return _repository.saveYear(target.copyWith(status: 'ACTIVE'));
  }

  Future<AcademicTerm> createTerm(String yearId, Map<String, dynamic> body) async {
    final year = await _repository.getYear(yearId);
    if (year == null) throw StateError('Academic year not found');
    final id = body['id'] as String? ?? 'term-${DateTime.now().millisecondsSinceEpoch}';
    final term = AcademicTerm.fromJson({
      ...body,
      'id': id,
      'academicYearId': yearId,
      'status': body['status'] as String? ?? 'OPEN',
    });
    return _repository.saveTerm(term);
  }

  Future<AcademicTerm?> updateTerm(String termId, Map<String, dynamic> body) async {
    final current = await _repository.getTerm(termId);
    if (current == null) return null;
    return _repository.saveTerm(AcademicTerm.fromJson({...current.toJson(), ...body, 'id': termId}));
  }

  Future<AcademicTerm?> setTermStatus(String termId, String status) async {
    final current = await _repository.getTerm(termId);
    if (current == null) return null;
    return _repository.saveTerm(current.copyWith(status: status));
  }

  Future<List<GradingScheme>> listGradingSchemes() => _repository.listGradingSchemes();

  Future<GradingScheme> createGradingScheme(Map<String, dynamic> body) async {
    final name = body['name'] as String? ?? '';
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = body['id'] as String? ?? 'grade-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveGradingScheme(GradingScheme.fromJson({...body, 'id': id}));
  }

  Future<GradingScheme?> updateGradingScheme(String id, Map<String, dynamic> body) async {
    final current = await _repository.getGradingScheme(id);
    if (current == null) return null;
    return _repository.saveGradingScheme(GradingScheme.fromJson({...current.toJson(), ...body, 'id': id}));
  }

  Future<bool> deleteGradingScheme(String id) => _repository.deleteGradingScheme(id);

  Future<List<MarkSheet>> listMarkSheets({String? status, MarkSheetQuery? query}) =>
      _repository.listMarkSheets(status: status, query: query);

  Future<List<MarkSheet>> listPendingMarkApprovals({MarkSheetQuery? query}) =>
      listMarkSheets(status: MarkSheetStatus.amPending, query: query);

  Future<List<MarkSheet>> listPendingHodMarkApprovals({MarkSheetQuery? query}) =>
      listMarkSheets(status: MarkSheetStatus.hodPending, query: query);

  Future<MarkSheet?> getMarkSheet(String id) => _repository.getMarkSheet(id);

  Future<MarkSheet> hodApproveMarks(String id, String approvedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.hodPending) {
      throw StateError('Mark sheet is not pending HOD approval');
    }
    if (sheet.validationErrors.isNotEmpty) {
      throw StateError('Cannot approve until validation errors are fixed');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.amPending,
        approvedBy: approvedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
        rejectionReason: null,
      ),
    );
  }

  Future<MarkSheet> hodRejectMarks(String id, String reason, String rejectedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.hodPending) {
      throw StateError('Mark sheet is not pending HOD approval');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.rejected,
        rejectionReason: reason.isEmpty ? 'Rejected by HOD $rejectedBy' : reason,
        approvedBy: rejectedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<MarkSheet> hodReturnMarksForCorrection(String id, String reason, String returnedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.hodPending) {
      throw StateError('Only HOD-pending mark sheets can be returned for correction');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.returned,
        rejectionReason: reason.isEmpty ? 'Returned by HOD $returnedBy' : reason,
        approvedBy: returnedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<MarkSheet> approveMarks(String id, String approvedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != 'AM_PENDING') throw StateError('Mark sheet is not pending Academic Master approval');
    if (sheet.validationErrors.isNotEmpty) {
      throw StateError('Cannot approve until validation errors are fixed');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: 'APPROVED',
        approvedBy: approvedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
        rejectionReason: null,
      ),
    );
  }

  Future<MarkSheet> rejectMarks(String id, String reason, String rejectedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != 'AM_PENDING') throw StateError('Mark sheet is not pending Academic Master approval');
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: 'REJECTED',
        rejectionReason: reason.isEmpty ? 'Rejected by $rejectedBy' : reason,
        approvedBy: rejectedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<MarkSheet> returnMarksForCorrection(String id, String reason, String returnedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.amPending) {
      throw StateError('Only pending mark sheets can be returned for correction');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.returned,
        rejectionReason: reason.isEmpty ? 'Returned for correction by $returnedBy' : reason,
        approvedBy: returnedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<MarkSheet> publishMarks(String id, String publishedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.approved && sheet.status != MarkSheetStatus.locked) {
      throw StateError('Only approved mark sheets can be published');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.published,
        approvedBy: publishedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<MarkSheet> lockMarks(String id, String lockedBy) async {
    final sheet = await _requireMarkSheet(id);
    if (sheet.status != MarkSheetStatus.approved) {
      throw StateError('Only approved mark sheets can be locked');
    }
    return _repository.saveMarkSheet(
      sheet.copyWith(
        status: MarkSheetStatus.locked,
        approvedBy: lockedBy,
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<Map<String, dynamic>> dashboardMetrics() async {
    final activeYear = await _repository.getActiveYear();
    final openTerm = activeYear?.terms.where((t) => t.status == 'OPEN').firstOrNull;
    final pendingMarks = await _repository.listMarkSheets(status: MarkSheetStatus.amPending);
    final hodPending = await _repository.listMarkSheets(status: MarkSheetStatus.hodPending);
    final pendingTimetables = await _repository.listTimetableSlots(status: 'PENDING_APPROVAL');
    final pendingPromotions = await _repository.listPromotions(status: 'AM_PENDING');
    final pendingReportCards = await _repository.listReportCards(status: 'PENDING_HEADMASTER');
    return {
      'activeAcademicYear': activeYear?.name ?? '—',
      'currentTerm': openTerm?.name ?? activeYear?.terms.lastOrNull?.name ?? '—',
      'pendingMarksSubmission': hodPending.length,
      'pendingResultsApproval': pendingMarks.length,
      'marksApprovals': pendingMarks.length,
      'hodMarksApprovals': hodPending.length,
      'timetableApprovals': pendingTimetables.length,
      'promotionApprovals': pendingPromotions.length,
      'reportCardApprovals': pendingReportCards.length,
    };
  }

  // --- Examinations ---
  Future<List<Examination>> listExaminations() => _repository.listExaminations();

  Future<Examination> createExamination(Map<String, dynamic> body) async {
    final name = body['name'] as String? ?? '';
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = body['id'] as String? ?? 'exam-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveExamination(Examination.fromJson({...body, 'id': id, 'status': body['status'] ?? 'DRAFT'}));
  }

  Future<List<ExamScheduleSlot>> getExamSchedule(String examinationId) =>
      _repository.listExamSchedules(examinationId);

  Future<List<ExamScheduleSlot>> generateExamSchedule(String examinationId) async {
    final exam = await _repository.getExamination(examinationId);
    if (exam == null) throw StateError('Examination not found');
    final subjects = ['Mathematics', 'Physics', 'Chemistry', 'English'];
    final slots = <ExamScheduleSlot>[];
    for (var i = 0; i < subjects.length; i++) {
      final date = DateTime.parse(exam.startDate).add(Duration(days: i));
      final slot = ExamScheduleSlot(
        id: 'es-${DateTime.now().millisecondsSinceEpoch}-$i',
        examinationId: examinationId,
        subject: subjects[i],
        date: date.toIso8601String().substring(0, 10),
        startTime: '08:00',
        endTime: '10:30',
        room: i == 0 ? 'Hall A' : 'Room ${10 + i}',
        invigilator: 'Invigilator ${i + 1}',
      );
      slots.add(await _repository.saveExamSchedule(slot));
    }
    await _repository.saveExamination(Examination.fromJson({...exam.toJson(), 'status': 'SCHEDULED'}));
    return slots;
  }

  // --- Timetable ---
  Future<List<TimetableSlot>> listTimetableSlots({String? status}) =>
      _repository.listTimetableSlots(status: status);

  Future<TimetableSlot> createTimetableSlot(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'tt-${DateTime.now().millisecondsSinceEpoch}';
    final slot = await _repository.saveTimetableSlot(TimetableSlot.fromJson({...body, 'id': id, 'status': 'DRAFT'}));
    await _mirrorSlotToEngine(slot, body['schoolId'] as String?);
    return slot;
  }

  Future<void> _mirrorSlotToEngine(TimetableSlot slot, String? schoolId) async {
    final ttRepo = _timetable;
    if (ttRepo == null) return;
    final sid = schoolId ?? 'sch-1';
    final drafts = await ttRepo.listTimetables(sid, status: 'DRAFT');
    final timetable = drafts.isNotEmpty
        ? drafts.first
        : await ttRepo.saveTimetable(
            Timetable(
              id: 'tt-main-$sid',
              schoolId: sid,
              academicYearId: 'default',
              termId: 'default',
              name: 'Main timetable',
              status: TimetableStatus.draft,
              createdAt: DateTime.now().toUtc().toIso8601String(),
            ),
          );
    await ttRepo.saveEntry(
      TimetableEntry(
        id: 'eng-${slot.id}',
        timetableId: timetable.id,
        classId: slot.className,
        classLabel: slot.className,
        subjectId: slot.subject,
        subjectName: slot.subject,
        teacherId: slot.teacher,
        teacherName: slot.teacher,
        roomId: slot.room,
        roomName: slot.room,
        dayOfWeek: slot.day,
        periodId: 'p-${slot.period}',
        periodNumber: slot.period,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<List<TimetableConflict>> detectTimetableConflicts() async {
    final slots = await _repository.listTimetableSlots();
    final conflicts = <TimetableConflict>[];
    for (var i = 0; i < slots.length; i++) {
      for (var j = i + 1; j < slots.length; j++) {
        final a = slots[i];
        final b = slots[j];
        if (a.day != b.day || a.period != b.period) continue;
        if (a.teacher == b.teacher) {
          conflicts.add(TimetableConflict(
            type: 'TEACHER_DOUBLE_BOOKING',
            message: '${a.teacher} booked for ${a.className} and ${b.className} on ${a.day} period ${a.period}',
            slotIds: [a.id, b.id],
          ));
        }
        if (a.room == b.room) {
          conflicts.add(TimetableConflict(
            type: 'ROOM_DOUBLE_BOOKING',
            message: '${a.room} double-booked on ${a.day} period ${a.period}',
            slotIds: [a.id, b.id],
          ));
        }
        if (a.className == b.className) {
          conflicts.add(TimetableConflict(
            type: 'CLASS_CONFLICT',
            message: '${a.className} has overlapping subjects on ${a.day} period ${a.period}',
            slotIds: [a.id, b.id],
          ));
        }
      }
    }
    return conflicts;
  }

  Future<List<TimetableSlot>> publishTimetable() async {
    final conflicts = await detectTimetableConflicts();
    if (conflicts.isNotEmpty) {
      throw StateError('Resolve ${conflicts.length} conflict(s) before publishing');
    }
    final pending = await _repository.listTimetableSlots(status: 'PENDING_APPROVAL');
    final published = <TimetableSlot>[];
    for (final slot in pending) {
      published.add(await _repository.saveTimetableSlot(slot.copyWith(status: 'PUBLISHED')));
    }
    return published;
  }

  Future<TimetableSlot> approveTimetableSlot(String id) async {
    final slots = await _repository.listTimetableSlots();
    final slot = slots.where((s) => s.id == id).firstOrNull;
    if (slot == null) throw StateError('Timetable slot not found');
    return _repository.saveTimetableSlot(slot.copyWith(status: 'PENDING_APPROVAL'));
  }

  // --- Results ---
  Future<ResultBundle> generateResults({
    required String examName,
    required String className,
    String? term,
    String? streamName,
    String? examinationId,
    String reportType = 'TERM',
  }) async {
    await AcademicTermGuard(_repository).assertTermWritable(termName: term);

    final sheets = await _repository.listMarkSheets();
    final approved = sheets.where((s) {
      if (examinationId != null && examinationId.isNotEmpty) {
        if (s.examinationId != examinationId) return false;
      } else if (s.examName != examName) {
        return false;
      }
      if (s.className != className) return false;
      if (term != null && term.isNotEmpty && s.term != term) return false;
      if (streamName != null && streamName.isNotEmpty && s.streamName != streamName) return false;
      return s.status == MarkSheetStatus.approved ||
          s.status == MarkSheetStatus.published ||
          s.status == MarkSheetStatus.locked;
    }).toList();
    if (approved.isEmpty) {
      throw StateError('No approved mark sheets for ${examinationId ?? examName} / $className');
    }

    await _ensureDefaultGradingScheme();

    final scheme = await _repository.getGradingScheme('grade-default');
    final studentData = <String, ({String name, double total, int count, List<SubjectResultScore> subjects})>{};

    for (final sheet in approved) {
      for (final entry in sheet.entries) {
        if (entry.score == null) continue;
        final subjectGrade = _gradeForScore(scheme, entry.score!);
        final subjectScore = SubjectResultScore(
          subject: sheet.subject,
          score: entry.score!,
          maxScore: entry.maxScore,
          grade: subjectGrade,
        );
        final current = studentData[entry.studentId];
        if (current == null) {
          studentData[entry.studentId] = (
            name: entry.studentName,
            total: entry.score!,
            count: 1,
            subjects: [subjectScore],
          );
        } else {
          studentData[entry.studentId] = (
            name: current.name,
            total: current.total + entry.score!,
            count: current.count + 1,
            subjects: [...current.subjects, subjectScore],
          );
        }
      }
    }

    final results = studentData.entries.map((e) {
      final avg = e.value.total / e.value.count;
      final grade = _gradeForScore(scheme, avg);
      return StudentResult(
        studentId: e.key,
        studentName: e.value.name,
        totalMarks: e.value.total,
        average: double.parse(avg.toStringAsFixed(1)),
        grade: grade,
        position: 0,
        gpa: _gpaForGrade(grade),
        division: _divisionForGrade(grade),
        subjectScores: e.value.subjects,
        remark: grade == 'F' ? 'Needs improvement' : 'Satisfactory progress',
      );
    }).toList()
      ..sort((a, b) => b.average.compareTo(a.average));

    for (var i = 0; i < results.length; i++) {
      results[i] = results[i].copyWith(position: i + 1);
    }

    final bundle = ResultBundle(
      id: 'res-${DateTime.now().millisecondsSinceEpoch}',
      examName: examName,
      academicYear: approved.first.academicYear,
      term: term ?? approved.first.term,
      className: className,
      streamName: streamName ?? approved.first.streamName,
      reportType: reportType,
      generatedAt: DateTime.now().toUtc().toIso8601String(),
      results: results,
    );
    final saved = await _repository.saveResultBundle(bundle);
    await _saveResultSnapshots(saved);
    return saved;
  }

  Future<void> _saveResultSnapshots(ResultBundle bundle) async {
    final capturedAt = DateTime.now().toUtc().toIso8601String();
    for (final result in bundle.results) {
      await _repository.saveAcademicSnapshot(
        StudentAcademicSnapshot(
          id: 'hist-${bundle.id}-${result.studentId}',
          studentId: result.studentId,
          studentName: result.studentName,
          academicYear: bundle.academicYear,
          term: bundle.term,
          className: bundle.className,
          streamName: bundle.streamName,
          average: result.average,
          grade: result.grade,
          position: result.position,
          subjects: result.subjectScores
              .map(
                (s) => SubjectScoreSnapshot(
                  subject: s.subject,
                  score: s.score,
                  maxScore: s.maxScore,
                  grade: s.grade,
                ),
              )
              .toList(),
          snapshotType: bundle.reportType == 'ANNUAL' ? 'ANNUAL_RESULT' : 'TERM_RESULT',
          capturedAt: capturedAt,
          remark: result.remark,
        ),
      );
    }
  }

  Future<List<StudentAcademicSnapshot>> listStudentAcademicHistory(String studentId) =>
      _repository.listAcademicHistory(studentId);

  Future<List<ResultBundle>> listResults({String? className}) =>
      _repository.listResultBundles(className: className);

  // --- Promotions ---
  Future<List<PromotionCandidate>> listPendingPromotions() =>
      _repository.listPromotions(status: 'AM_PENDING');

  Future<PromotionCandidate> ingestClassTeacherPromotion({
    required PromotionRecommendation recommendation,
    required StudentRegistration student,
    required String className,
    required String streamName,
  }) async {
    await AcademicTermGuard(_repository).assertTermWritable();

    final proposedClass = recommendation.recommendation == 'GRADUATE'
        ? student.className
        : _nextClassLabel(student.className);
    final metrics = await StudentAcademicMetrics.computeForStudent(
      studentId: recommendation.studentId,
      academicRepo: _repository,
      attendanceRecords: _attendanceRecords,
      classTeacherRepo: _classTeacher,
      className: className,
      streamName: streamName,
    );
    final candidate = PromotionCandidate(
      id: 'pc-${recommendation.id}',
      studentId: recommendation.studentId,
      studentName: recommendation.studentName,
      currentClass: '$className $streamName',
      proposedClass: recommendation.recommendation == 'REPEAT' ? student.className : proposedClass,
      averageScore: metrics.averageScore,
      attendancePercent: metrics.attendancePercent,
      subjectPassRate: metrics.subjectPassRate,
      recommendation: recommendation.recommendation,
      status: 'AM_PENDING',
    );
    return _repository.savePromotion(candidate);
  }

  Future<PromotionCandidate> approvePromotion(String id, String action, {String? approvedBy}) async {
    final all = await _repository.listPromotions();
    final candidate = all.where((p) => p.id == id).firstOrNull;
    if (candidate == null) throw StateError('Promotion candidate not found');
    final recommendation = switch (action) {
      'repeat' => 'REPEAT',
      'graduate' => 'GRADUATE',
      _ => 'PROMOTE',
    };
    final approved = await _repository.savePromotion(
      candidate.copyWith(status: 'APPROVED', recommendation: recommendation),
    );
    await executePromotion(approved, actorUserId: approvedBy ?? 'system');
    return approved;
  }

  Future<StudentRegistration?> executePromotion(
    PromotionCandidate candidate, {
    required String actorUserId,
  }) async {
    final students = _students;
    if (students == null) return null;

    final current = await students.getStudent(candidate.studentId);
    if (current == null) throw StateError('Student not found for promotion');

    await _snapshotBeforePromotion(current);

    if (candidate.recommendation == 'GRADUATE') {
      final graduated = await students.updateStudent(candidate.studentId, {'studentStatus': 'GRADUATED'});
      await graduateToAlumni(candidate.studentId);
      return graduated;
    }

    if (candidate.recommendation == 'REPEAT') {
      return students.updateStudent(candidate.studentId, {'studentStatus': 'ACTIVE'});
    }

    final nextClass = candidate.proposedClass.isNotEmpty ? candidate.proposedClass : _nextClassLabel(current.className);
    final transferred = await students.transferStudent(
      studentId: candidate.studentId,
      className: nextClass,
      streamName: current.streamName,
      transferredBy: actorUserId,
    );
    await students.updateStudent(candidate.studentId, {'studentStatus': 'PROMOTED'});
    return transferred;
  }

  Future<void> graduateToAlumni(String studentId) async {
    final students = _students;
    if (students == null) return;
    await students.updateStudent(studentId, {
      'studentStatus': 'ALUMNI',
      'graduationYear': DateTime.now().year.toString(),
    });
  }

  Future<void> _snapshotBeforePromotion(StudentRegistration student) async {
    final history = await _repository.listAcademicHistory(student.id);
    if (history.isNotEmpty) return;
    await _repository.saveAcademicSnapshot(
      StudentAcademicSnapshot(
        id: 'hist-promo-${student.id}-${DateTime.now().millisecondsSinceEpoch}',
        studentId: student.id,
        studentName: student.fullName,
        academicYear: '',
        term: 'Promotion',
        className: student.className,
        streamName: student.streamName,
        average: 0,
        grade: '—',
        position: 0,
        subjects: const [],
        snapshotType: 'PROMOTION_BASELINE',
        capturedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  String _nextClassLabel(String className) {
    final formMatch = RegExp(r'Form (\d+)', caseSensitive: false).firstMatch(className);
    if (formMatch != null) {
      final level = int.tryParse(formMatch.group(1) ?? '');
      if (level != null) {
        return className.replaceFirst(RegExp(r'Form \d+', caseSensitive: false), 'Form ${level + 1}');
      }
    }
    final stdMatch = RegExp(r'Standard (\d+)', caseSensitive: false).firstMatch(className);
    if (stdMatch != null) {
      final level = int.tryParse(stdMatch.group(1) ?? '');
      if (level != null && level < 7) {
        return className.replaceFirst(RegExp(r'Standard \d+', caseSensitive: false), 'Standard ${level + 1}');
      }
      if (level == 7) return 'Form 1';
    }
    final babyMatch = RegExp(r'Baby Class|Middle Class|Top Class', caseSensitive: false).firstMatch(className);
    if (babyMatch != null) {
      if (className.toLowerCase().contains('baby')) return 'Middle Class';
      if (className.toLowerCase().contains('middle')) return 'Top Class';
      if (className.toLowerCase().contains('top')) return 'Standard 1';
    }
    return className;
  }

  // --- Report cards ---
  Future<List<ReportCard>> listReportCards({String? className, String? studentId, String? status}) =>
      _repository.listReportCards(className: className, studentId: studentId, status: status);

  Future<List<ReportCard>> generateReportCards({
    required String className,
    required String term,
    String reportType = 'TERM',
    String? streamName,
    String? academicYear,
  }) async {
    final bundles = await _repository.listResultBundles(className: className);
    if (bundles.isEmpty) throw StateError('Generate results first for $className');
    final latest = bundles.lastWhere(
      (b) => (term.isEmpty || b.term == term) && (streamName == null || b.streamName == streamName),
      orElse: () => bundles.last,
    );
    final resolvedStream = streamName ?? latest.streamName;
    final remarksByStudent = <String, String>{};
    final ctRepo = _classTeacher;
    if (ctRepo != null) {
      final remarks = await ctRepo.listRemarks(className, resolvedStream);
      for (final r in remarks) {
        if (term.isEmpty || r.term == term) {
          remarksByStudent[r.studentId] = r.remark;
        }
      }
    }
    final cards = <ReportCard>[];
    for (final result in latest.results) {
      final attendancePercent = await _attendanceRecords.attendancePercentForStudent(result.studentId);
      final card = ReportCard(
        id: 'rc-${DateTime.now().millisecondsSinceEpoch}-${result.studentId}',
        studentId: result.studentId,
        studentName: result.studentName,
        className: className,
        streamName: resolvedStream,
        term: term,
        academicYear: academicYear ?? latest.academicYear,
        average: result.average,
        grade: result.grade,
        position: result.position,
        conductRating: result.average >= 70 ? 'Excellent' : 'Good',
        attendancePercent: attendancePercent,
        status: 'DRAFT',
        reportType: reportType,
        subjectPerformance: result.subjectScores.map((s) => s.toJson()).toList(),
        teacherRemarks: remarksByStudent[result.studentId] ?? result.remark ?? '',
        resultBundleId: latest.id,
      );
      cards.add(await _repository.saveReportCard(card));
    }
    return cards;
  }

  /// Academic office submits a draft report card for headmaster sign-off before parent release.
  Future<ReportCard> submitReportCardForRelease(String id, {String requestedBy = 'Academic Master'}) async {
    final cards = await _repository.listReportCards();
    final card = cards.where((c) => c.id == id && !c.isArchive).firstOrNull;
    if (card == null) throw StateError('Report card not found');
    if (card.status != 'DRAFT') {
      throw StateError('Only draft report cards can be submitted for headmaster approval');
    }
    final pending = await _repository.saveReportCard(card.copyWith(status: 'PENDING_HEADMASTER'));
    await _queueHeadmasterReportCardApproval(pending, requestedBy: requestedBy);
    return pending;
  }

  Future<List<ReportCard>> submitAllDraftReportCardsForRelease({
    String? className,
    String? term,
    String requestedBy = 'Academic Master',
  }) async {
    var drafts = await _repository.listReportCards(status: 'DRAFT');
    if (className != null && className.isNotEmpty) {
      drafts = drafts.where((c) => c.className == className).toList();
    }
    if (term != null && term.isNotEmpty) {
      drafts = drafts.where((c) => c.term == term).toList();
    }
    final submitted = <ReportCard>[];
    for (final card in drafts) {
      submitted.add(await submitReportCardForRelease(card.id, requestedBy: requestedBy));
    }
    return submitted;
  }

  /// Headmaster approval — publishes to parents and archives on the student record.
  Future<ReportCard> approveReportCardRelease(String id, {String? approvedBy}) async {
    final cards = await _repository.listReportCards();
    final card = cards.where((c) => c.id == id && !c.isArchive).firstOrNull;
    if (card == null) throw StateError('Report card not found');
    if (card.status != 'PENDING_HEADMASTER') {
      throw StateError('Report card is not awaiting headmaster approval');
    }
    return _releaseReportCardToParents(card, approvedBy: approvedBy);
  }

  Future<List<ReportCard>> approveAllPendingReportCards({
    String? className,
    String? term,
    String? approvedBy,
  }) async {
    var pending = await _repository.listReportCards(status: 'PENDING_HEADMASTER');
    if (className != null && className.isNotEmpty) {
      pending = pending.where((c) => c.className == className).toList();
    }
    if (term != null && term.isNotEmpty) {
      pending = pending.where((c) => c.term == term).toList();
    }
    final released = <ReportCard>[];
    for (final card in pending) {
      released.add(await _releaseReportCardToParents(card, approvedBy: approvedBy));
    }
    return released;
  }

  Future<ReportCard> rejectReportCardRelease(String id, {String? rejectedBy}) async {
    final cards = await _repository.listReportCards();
    final card = cards.where((c) => c.id == id && !c.isArchive).firstOrNull;
    if (card == null) throw StateError('Report card not found');
    if (card.status != 'PENDING_HEADMASTER') {
      throw StateError('Report card is not awaiting headmaster approval');
    }
    final draft = await _repository.saveReportCard(card.copyWith(status: 'DRAFT'));
    await _resolveHeadmasterReportCardApproval(card.id, approved: false);
    return draft;
  }

  /// Backward-compatible alias — now queues headmaster approval instead of direct publish.
  Future<ReportCard> publishReportCard(String id) => submitReportCardForRelease(id);

  Future<ReportCard> _releaseReportCardToParents(ReportCard card, {String? approvedBy}) async {
    final published = await _repository.saveReportCard(card.copyWith(status: 'PUBLISHED'));
    final archive = ReportCard(
      id: '${published.id}-archive',
      studentId: published.studentId,
      studentName: published.studentName,
      className: published.className,
      streamName: published.streamName,
      term: published.term,
      academicYear: published.academicYear,
      average: published.average,
      grade: published.grade,
      position: published.position,
      conductRating: published.conductRating,
      attendancePercent: published.attendancePercent,
      status: 'PUBLISHED',
      reportType: published.reportType,
      subjectPerformance: published.subjectPerformance,
      teacherRemarks: published.teacherRemarks,
      resultBundleId: published.resultBundleId,
      archivedAt: DateTime.now().toUtc().toIso8601String(),
      isArchive: true,
    );
    await _repository.saveReportCard(archive);
    await _repository.saveAcademicSnapshot(
      StudentAcademicSnapshot(
        id: 'hist-rc-${published.id}',
        studentId: published.studentId,
        studentName: published.studentName,
        academicYear: published.academicYear,
        term: published.term,
        className: published.className,
        streamName: published.streamName,
        average: published.average,
        grade: published.grade,
        position: published.position,
        subjects: published.subjectPerformance
            .map(
              (s) => SubjectScoreSnapshot(
                subject: s['subject'] as String? ?? '',
                score: (s['score'] as num?)?.toDouble() ?? 0,
                maxScore: (s['maxScore'] as num?)?.toDouble() ?? 100,
                grade: s['grade'] as String? ?? '',
              ),
            )
            .toList(),
        snapshotType: published.reportType == 'ANNUAL' ? 'ANNUAL_REPORT' : 'TERM_REPORT',
        capturedAt: DateTime.now().toUtc().toIso8601String(),
        remark: published.teacherRemarks,
        reportCardId: published.id,
      ),
    );
    await _resolveHeadmasterReportCardApproval(published.id, approved: true);
    return published;
  }

  Future<void> _queueHeadmasterReportCardApproval(ReportCard card, {required String requestedBy}) async {
    final headmaster = _headmaster;
    if (headmaster == null) return;
    final approvalId = '$reportCardApprovalPrefix${card.id}';
    final existing = (await headmaster.listApprovals()).where((a) => a.id == approvalId).firstOrNull;
    final approval = HeadmasterApproval(
      id: approvalId,
      category: 'REPORT_CARDS',
      title: 'Release report card — ${card.studentName}',
      description:
          '${card.className} ${card.streamName} · ${card.term} · ${card.academicYear} · Avg ${card.average.toStringAsFixed(1)}% · Grade ${card.grade}',
      requestedBy: requestedBy,
      requestDate: DateTime.now().toIso8601String().substring(0, 10),
      priority: 'HIGH',
      status: 'PENDING',
      studentName: card.studentName,
    );
    await headmaster.saveApproval(existing?.copyWith(status: 'PENDING') ?? approval);
  }

  Future<void> _resolveHeadmasterReportCardApproval(String reportCardId, {required bool approved}) async {
    final headmaster = _headmaster;
    if (headmaster == null) return;
    final approvalId = '$reportCardApprovalPrefix$reportCardId';
    final existing = (await headmaster.listApprovals()).where((a) => a.id == approvalId).firstOrNull;
    if (existing == null) return;
    await headmaster.saveApproval(existing.copyWith(status: approved ? 'APPROVED' : 'REJECTED'));
  }

  Future<Map<String, dynamic>> exportReportCard(String id, {String format = 'pdf'}) async {
    final cards = await _repository.listReportCards();
    final card = cards.where((c) => c.id == id).firstOrNull;
    if (card == null) throw StateError('Report card not found');
    return _exportReportCard(card, format: format);
  }

  Future<Map<String, dynamic>> exportClassReportCards({
    required String className,
    String? term,
    String? streamName,
    String? status,
    String format = 'pdf',
  }) async {
    if (className.trim().isEmpty) throw ArgumentError('className is required');
    var cards = await _repository.listReportCards(className: className);
    cards = cards.where((c) => !c.isArchive).toList();
    if (term != null && term.isNotEmpty) cards = cards.where((c) => c.term == term).toList();
    if (streamName != null && streamName.isNotEmpty) {
      cards = cards.where((c) => c.streamName == streamName).toList();
    }
    if (status != null && status.isNotEmpty) {
      cards = cards.where((c) => c.status == status).toList();
    }
    if (cards.isEmpty) throw StateError('No report cards found for the selected class');

    if (format.toLowerCase() == 'pdf') {
      final payloads = <ReportCardPdfData>[];
      for (final card in cards) {
        payloads.add(await _reportCardPdfData(card));
      }
      return _export.reportCardsBookletPdf(cards: payloads, className: className, format: format);
    }

    return _export.executiveReport(
      title: 'Class report cards — $className',
      rows: cards
          .map(
            (c) => {
              'student': c.studentName,
              'stream': c.streamName,
              'term': c.term,
              'average': c.average,
              'grade': c.grade,
              'position': c.position,
              'conduct': c.conductRating,
              'attendancePercent': c.attendancePercent,
              'status': c.status,
            },
          )
          .toList(),
      format: format,
      letterhead: await _resolveLetterhead(),
    );
  }

  Future<ReportCardPdfData> _reportCardPdfData(ReportCard card) async {
    final students = _students;
    final student = students != null ? await students.getStudent(card.studentId) : null;
    StudentResult? result;
    var examName = '';
    if (card.resultBundleId.isNotEmpty) {
      final bundles = await _repository.listResultBundles();
      final bundle = bundles.where((b) => b.id == card.resultBundleId).firstOrNull;
      examName = bundle?.examName ?? '';
      result = bundle?.results.where((r) => r.studentId == card.studentId).firstOrNull;
    }
    final peers = await _repository.listReportCards(className: card.className);
    final classSize = peers
        .where((c) => !c.isArchive && c.term == card.term && c.streamName == card.streamName)
        .length;
    final grading = await _repository.getGradingScheme('grade-default');
    return ReportCardPdfData(
      letterhead: await _resolveLetterhead(),
      card: card,
      student: student,
      result: result,
      examName: examName,
      classSize: classSize,
      gradingScheme: grading,
      headTeacherRemarks: card.status == 'PUBLISHED' ? 'Approved for release to parents.' : '',
    );
  }

  Future<Map<String, dynamic>> _exportReportCard(ReportCard card, {String format = 'pdf'}) async {
    if (format.toLowerCase() == 'pdf') {
      return _export.reportCardPdf(await _reportCardPdfData(card));
    }
    final subjectLines = card.subjectPerformance
        .map((s) => '${s['subject']}: ${s['score']}/${s['maxScore']} (${s['grade']})')
        .join('; ');
    return _export.executiveReport(
      title: 'Report Card — ${card.studentName}',
      rows: [
        {'metric': 'Student', 'value': card.studentName},
        {'metric': 'Class', 'value': '${card.className} ${card.streamName}'.trim()},
        {'metric': 'Academic year', 'value': card.academicYear},
        {'metric': 'Term', 'value': card.term},
        {'metric': 'Average', 'value': '${card.average}%'},
        {'metric': 'Grade', 'value': card.grade},
        {'metric': 'Position', 'value': card.position},
        {'metric': 'Conduct', 'value': card.conductRating},
        {'metric': 'Attendance', 'value': '${card.attendancePercent}%'},
        {'metric': 'Subjects', 'value': subjectLines.isEmpty ? '—' : subjectLines},
        {'metric': 'Teacher remarks', 'value': card.teacherRemarks.isEmpty ? '—' : card.teacherRemarks},
        {'metric': 'Status', 'value': card.status},
      ],
      format: format,
      letterhead: await _resolveLetterhead(),
    );
  }

  Future<List<String>> listStreams({required String schoolId}) async {
    final students = _students;
    if (students != null) {
      final summaries = await students.listStudents(schoolId: schoolId);
      final streams = summaries.map((s) => s.streamName).where((s) => s.isNotEmpty).toSet().toList()..sort();
      if (streams.isNotEmpty) return streams;
    }
    return const [];
  }

  Future<void> _ensureDefaultGradingScheme() async {
    final existing = await _repository.getGradingScheme('grade-default');
    if (existing != null) return;
    await _repository.saveGradingScheme(
      const GradingScheme(
        id: 'grade-default',
        name: 'Tanzania O-Level Default',
        schemeType: 'PERCENTAGE',
        bands: [
          GradingBand(minScore: 75, maxScore: 100, grade: 'A', remark: 'Excellent'),
          GradingBand(minScore: 65, maxScore: 74, grade: 'B', remark: 'Very good'),
          GradingBand(minScore: 50, maxScore: 64, grade: 'C', remark: 'Good'),
          GradingBand(minScore: 40, maxScore: 49, grade: 'D', remark: 'Satisfactory'),
          GradingBand(minScore: 0, maxScore: 39, grade: 'F', remark: 'Fail'),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> listAlumni({required String schoolId}) async {
    final students = _students;
    if (students == null) return [];
    final activeYear = await _repository.getActiveYear();
    final defaultYear = activeYear?.name ?? DateTime.now().year.toString();
    final summaries = await students.listStudents(schoolId: schoolId);
    return summaries
        .where((s) => s.studentStatus == 'ALUMNI' || s.studentStatus == 'GRADUATED')
        .map(
          (s) => {
            'id': s.id,
            'fullName': s.fullName,
            'admissionNumber': s.admissionNo,
            'className': s.className,
            'streamName': s.streamName,
            'studentStatus': s.studentStatus,
            'graduationYear': defaultYear,
          },
        )
        .toList();
  }

  // --- Communications ---
  Future<List<AcademicAnnouncement>> listAnnouncements() => _repository.listAnnouncements();

  Future<AcademicAnnouncement> createAnnouncement(Map<String, dynamic> body) async {
    final title = body['title'] as String? ?? '';
    if (title.isEmpty) throw ArgumentError('title is required');
    final id = body['id'] as String? ?? 'ann-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveAnnouncement(AcademicAnnouncement.fromJson({
      ...body,
      'id': id,
      'status': 'DRAFT',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'channels': body['channels'] ?? ['APP'],
    }));
  }

  Future<AcademicAnnouncement> sendAnnouncement(String id) async {
    final items = await _repository.listAnnouncements();
    final item = items.where((a) => a.id == id).firstOrNull;
    if (item == null) throw StateError('Announcement not found');
    return _repository.saveAnnouncement(item.copyWith(status: 'SENT'));
  }

  Future<Map<String, dynamic>> analyticsOverview({String? academicUnit}) async {
    final unit = academicUnit?.trim().toUpperCase();
    var bundles = await _repository.listResultBundles();
    if (unit != null && unit.isNotEmpty) {
      bundles = filterResultBundles(bundles, unit);
    }
    final allResults = bundles.expand((b) => b.results).toList();
    final passCount = allResults.where((r) => r.grade != 'F').length;
    final failCount = allResults.length - passCount;
    final avg = allResults.isEmpty ? 0.0 : allResults.map((r) => r.average).reduce((a, b) => a + b) / allResults.length;

    var sheets = await _repository.listMarkSheets();
    if (unit != null && unit.isNotEmpty) {
      sheets = filterMarkSheets(sheets, unit);
    }
    final approvedSheets = sheets.where((s) =>
        s.status == MarkSheetStatus.approved ||
        s.status == MarkSheetStatus.published ||
        s.status == MarkSheetStatus.locked);
    final subjectStats = <String, ({double total, int count, int pass})>{};
    for (final sheet in approvedSheets) {
      for (final entry in sheet.entries) {
        if (entry.score == null) continue;
        final current = subjectStats[sheet.subject];
        final passed = entry.score! >= 50 ? 1 : 0;
        if (current == null) {
          subjectStats[sheet.subject] = (total: entry.score!, count: 1, pass: passed);
        } else {
          subjectStats[sheet.subject] = (
            total: current.total + entry.score!,
            count: current.count + 1,
            pass: current.pass + passed,
          );
        }
      }
    }
    final subjectAnalysis = subjectStats.entries
        .map((e) => {
              'subject': e.key,
              'average': double.parse((e.value.total / e.value.count).toStringAsFixed(1)),
              'passRate': double.parse(((e.value.pass / e.value.count) * 100).toStringAsFixed(1)),
            })
        .toList()
      ..sort((a, b) => (b['average'] as double).compareTo(a['average'] as double));

    return {
      'schoolAverage': double.parse(avg.toStringAsFixed(1)),
      'passRate': allResults.isEmpty ? 0 : double.parse((passCount / allResults.length * 100).toStringAsFixed(1)),
      'failureRate': allResults.isEmpty ? 0 : double.parse((failCount / allResults.length * 100).toStringAsFixed(1)),
      'totalResultsProcessed': allResults.length,
      'subjectAnalysis': subjectAnalysis,
      'classRankings': bundles.isEmpty
          ? []
          : bundles.last.results
              .take(5)
              .map((r) => {'student': r.studentName, 'average': r.average, 'position': r.position})
              .toList(),
    };
  }

  Future<List<SubjectGroup>> listSubjectGroups({String? className}) =>
      _repository.listSubjectGroups(className: className);

  Future<SubjectGroup> createSubjectGroup(Map<String, dynamic> body) async {
    final name = body['name'] as String? ?? '';
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = body['id'] as String? ?? 'sg-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveSubjectGroup(SubjectGroup.fromJson({...body, 'id': id}));
  }

  Future<bool> deleteSubjectGroup(String id) => _repository.deleteSubjectGroup(id);

  // --- Curriculum ---
  Future<List<CurriculumSubject>> listCurriculumSubjects() => _repository.listCurriculumSubjects();

  Future<CurriculumSubject> createCurriculumSubject(Map<String, dynamic> body) async {
    final name = body['name'] as String? ?? '';
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = body['id'] as String? ?? 'cur-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveCurriculumSubject(CurriculumSubject.fromJson({...body, 'id': id}));
  }

  Future<List<SubjectAssignment>> listSubjectAssignments({String? className}) =>
      _repository.listSubjectAssignments(className: className);

  Future<SubjectAssignment> createSubjectAssignment(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sa-${DateTime.now().millisecondsSinceEpoch}';
    return _repository.saveSubjectAssignment(SubjectAssignment.fromJson({...body, 'id': id}));
  }

  Future<Map<String, dynamic>> subjectCoverageReport() async {
    final assignments = await _repository.listSubjectAssignments();
    final subjects = await _repository.listCurriculumSubjects();
    final coveredClasses = assignments.map((a) => a.className).toSet().length;
    return {
      'totalSubjects': subjects.length,
      'totalAssignments': assignments.length,
      'classesCovered': coveredClasses,
      'assignments': assignments.map((a) => a.toJson()).toList(),
    };
  }

  // --- Teacher allocation ---
  Future<List<TeacherAllocation>> listTeacherAllocations({
    String? teacherName,
    String? subject,
    String? className,
    String? stream,
    String? academicYear,
    String? term,
  }) async {
    var items = await _repository.listTeacherAllocations(teacherName: teacherName);
    if (subject != null && subject.isNotEmpty) {
      items = items.where((a) => a.subjectName.toLowerCase().contains(subject.toLowerCase())).toList();
    }
    if (className != null && className.isNotEmpty) {
      items = items.where((a) => a.className == className).toList();
    }
    if (stream != null && stream.isNotEmpty) {
      items = items.where((a) => a.streamName == stream).toList();
    }
    if (academicYear != null && academicYear.isNotEmpty) {
      items = items.where((a) => a.academicYear == academicYear || a.academicYear.isEmpty).toList();
    }
    if (term != null && term.isNotEmpty) {
      items = items.where((a) => a.term == term || a.term.isEmpty).toList();
    }
    return items;
  }

  Future<TeacherAllocation> createTeacherAllocation(
    Map<String, dynamic> body, {
    required String schoolId,
    required String actorUserId,
    bool forceOverride = false,
  }) =>
      _allocationWorkflow.createAllocation(
        schoolId: schoolId,
        actorUserId: actorUserId,
        body: body,
        forceOverride: forceOverride,
      );

  Future<Map<String, dynamic>> validateAllocationQualification({
    required String schoolId,
    required String teacherId,
    required String subjectName,
    String? subjectId,
  }) =>
      _allocationWorkflow.validateQualification(
        schoolId: schoolId,
        teacherId: teacherId,
        subjectName: subjectName,
        subjectId: subjectId,
      );

  Future<Map<String, dynamic>> teacherWorkload({
    required String teacherId,
    String? teacherName,
    String? academicYear,
    String? term,
  }) =>
      _allocationWorkflow.computeWorkload(
        teacherId: teacherId,
        teacherName: teacherName,
        academicYear: academicYear,
        term: term,
      );

  Future<Map<String, dynamic>> allocationAnalytics() => _allocationWorkflow.allocationAnalytics();

  Future<List<Map<String, dynamic>>> subjectTeachersForClass({
    required String className,
    required String streamName,
  }) =>
      _allocationWorkflow.subjectTeachersForClass(className: className, streamName: streamName);

  Future<int> syncTimetableFromAllocations({
    required String schoolId,
    required String timetableId,
    String? academicYear,
    String? term,
  }) =>
      _allocationWorkflow.syncTimetableRequirements(
        schoolId: schoolId,
        timetableId: timetableId,
        academicYear: academicYear,
        term: term,
      );

  Future<List<Map<String, dynamic>>> timetableAllocationConflicts({
    required String schoolId,
    String? timetableId,
  }) =>
      _allocationWorkflow.detectTimetableConflicts(schoolId, timetableId: timetableId);

  Future<TeacherAllocation> updateSyllabusProgress(String id, int topicsCovered) async {
    final all = await _repository.listTeacherAllocations();
    final allocation = all.where((a) => a.id == id).firstOrNull;
    if (allocation == null) throw StateError('Allocation not found');
    if (topicsCovered > allocation.topicsTotal) {
      throw ArgumentError('Topics covered cannot exceed total topics');
    }
    return _repository.saveTeacherAllocation(allocation.copyWith(topicsCovered: topicsCovered));
  }

  Future<Map<String, dynamic>> teacherCoverageReport() async {
    final allocations = await _repository.listTeacherAllocations();
    final byTeacher = <String, List<TeacherAllocation>>{};
    for (final a in allocations) {
      byTeacher.putIfAbsent(a.teacherName, () => []).add(a);
    }
    return {
      'teachers': byTeacher.entries
          .map((e) => {
                'teacherName': e.key,
                'totalHours': e.value.fold<int>(0, (sum, a) => sum + a.weeklyHours),
                'avgCompletion': e.value.isEmpty
                    ? 0
                    : e.value.map((a) => a.completionPercent).reduce((a, b) => a + b) / e.value.length,
                'subjects': e.value.map((a) => a.subjectName).toList(),
              })
          .toList(),
      'allocations': allocations.map((a) => a.toJson()).toList(),
    };
  }

  String _gradeForScore(GradingScheme? scheme, double score) {
    final bands = scheme?.bands ?? const [];
    for (final band in bands) {
      if (score >= band.minScore && score <= band.maxScore) return band.grade;
    }
    return 'F';
  }

  double _gpaForGrade(String grade) => switch (grade) {
        'A' => 4.0,
        'B' => 3.0,
        'C' => 2.0,
        'D' => 1.0,
        _ => 0.0,
      };

  String _divisionForGrade(String grade) => switch (grade) {
        'A' => 'Excellent',
        'B' => 'Very Good',
        'C' => 'Good',
        'D' => 'Satisfactory',
        _ => 'Needs Improvement',
      };

  Future<MarkSheet> _requireMarkSheet(String id) async {
    final sheet = await _repository.getMarkSheet(id);
    if (sheet == null) throw StateError('Mark sheet not found');
    return sheet;
  }

  Future<Map<String, dynamic>> createSchoolStructure(Map<String, dynamic> body) =>
      _repository.createSchoolStructure(body);

  Future<Map<String, dynamic>> updateSchoolStructure(String schoolId, Map<String, dynamic> body) =>
      _repository.updateSchoolStructure(schoolId, body);

  Future<List<Map<String, dynamic>>> generateAcademicLevelsPreview(SchoolStructureType type) =>
      _repository.generateAcademicLevelsPreview(type);

  Future<List<Map<String, dynamic>>> getAcademicLevelsForSchool(String schoolId) =>
      _repository.getAcademicLevelsForSchool(schoolId);
}
