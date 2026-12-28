import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/services/academic_term_guard.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

typedef AcademicStructureRepositoryFactory = AcademicStructureRepository Function(String schoolId);

/// Bridges subject-teacher mark submissions into Academic Master `MARK_SHEET` records.
class MarksPipelineService {
  MarksPipelineService({
    required AcademicStructureRepositoryFactory academicRepoFactory,
    required SubjectTeacherRepository subjectTeacherRepo,
  })  : _academicRepoFactory = academicRepoFactory,
        _subjectTeacherRepo = subjectTeacherRepo;

  final AcademicStructureRepositoryFactory _academicRepoFactory;
  final SubjectTeacherRepository _subjectTeacherRepo;

  Future<MarkSheet> bridgeTeacherSubmission({
    required TenantContext tenant,
    required String userId,
    required String assessmentId,
  }) async {
    final repo = _academicRepoFactory(tenant.activeSchoolId);
    await AcademicTermGuard(repo).assertTermWritable();

    final assessments = await _subjectTeacherRepo.listAssessments(userId);
    SubjectAssessment? assessment;
    for (final a in assessments) {
      if (a.id == assessmentId) {
        assessment = a;
        break;
      }
    }
    if (assessment == null) throw StateError('Assessment not found');

    final marks = await _subjectTeacherRepo.listMarks(userId, assessmentId: assessmentId);
    if (marks.isEmpty) throw StateError('No marks to submit');

    final assignments = await _subjectTeacherRepo.getAssignments(userId);
    final assignment = assignments
        .where((a) => a.className == assessment!.className && a.streamName == assessment.streamName)
        .firstOrNull;
    if (assignment == null) {
      throw StateError('No subject assignment for ${assessment.className} ${assessment.streamName}');
    }

    final activeYear = await repo.getActiveYear();
    final academicYear = activeYear?.name ?? '';
    final openTerm = activeYear?.terms.where((t) => t.status == 'OPEN').firstOrNull;
    final term = openTerm?.name ?? activeYear?.terms.lastOrNull?.name ?? '';

    String examName = assessment.name;
    final examinationId = assessment.examinationId;
    if (examinationId.isNotEmpty) {
      final exam = await repo.getExamination(examinationId);
      if (exam != null) examName = exam.name;
    }

    final entries = marks
        .map(
          (m) => MarkEntry(
            studentId: m.studentId,
            studentName: m.studentName,
            score: m.score,
            maxScore: m.maxMarks.toDouble(),
          ),
        )
        .toList();

    final validationErrors = <String>[];
    for (final e in entries) {
      if (e.score == null) validationErrors.add('Missing score for ${e.studentName}');
      if (e.score != null && e.score! > e.maxScore) {
        validationErrors.add('Score exceeds max for ${e.studentName}');
      }
    }

    final sheetId = 'ms-$assessmentId';
    final existing = await repo.getMarkSheet(sheetId) ?? await repo.getMarkSheetByAssessmentId(assessmentId);

    final sheet = MarkSheet(
      id: existing?.id ?? sheetId,
      examName: examName,
      academicYear: existing?.academicYear.isNotEmpty == true ? existing!.academicYear : academicYear,
      term: existing?.term.isNotEmpty == true ? existing!.term : term,
      className: assessment.className,
      streamName: assessment.streamName,
      subject: assessment.subject.isNotEmpty ? assessment.subject : assignment.subject,
      teacherName: tenant.user.fullName,
      teacherUserId: userId,
      assessmentId: assessmentId,
      examinationId: examinationId.isNotEmpty ? examinationId : (existing?.examinationId ?? ''),
      status: MarkSheetStatus.hodPending,
      entries: entries,
      submittedAt: DateTime.now().toUtc().toIso8601String(),
      submittedBy: userId,
      validationErrors: validationErrors,
      rejectionReason: null,
      approvedBy: null,
      approvedAt: null,
    );

    return repo.saveMarkSheet(sheet);
  }
}
