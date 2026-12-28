import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/domain/subject_teacher_models.dart';

final subjectTeacherAssignmentsProvider = FutureProvider<List<SubjectAssignment>>((ref) async {
  final assignments = await ref.watch(subjectTeacherRepositoryProvider).listAssignments();
  final unit = ref.watch(activeAcademicUnitProvider);
  if (unit == null || unit.isEmpty) return assignments;
  return assignments.where((a) => classNameBelongsToAcademicUnit(a.className, unit)).toList();
});

final subjectTeacherTimetableProvider = FutureProvider<List<TimetableSlot>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listTimetable();
});

final subjectTeacherSchemeProvider = FutureProvider<List<SchemeEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listScheme();
});

final subjectTeacherLessonPlansProvider = FutureProvider<List<LessonPlanEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listLessonPlans();
});

final subjectTeacherSyllabusProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).loadSyllabusCoverage();
});

final subjectTeacherHomeworkProvider = FutureProvider<List<HomeworkTask>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listHomework();
});

final subjectTeacherAssessmentsProvider = FutureProvider<List<AssessmentEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listAssessments();
});

final subjectTeacherMarksProvider = FutureProvider.family<List<MarkEntry>, String?>((ref, assessmentId) async {
  return ref.watch(subjectTeacherRepositoryProvider).listMarks(assessmentId: assessmentId);
});

final subjectTeacherAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).loadAnalytics();
});

final subjectTeacherExamsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).loadExams();
});

final subjectTeacherMaterialsProvider = FutureProvider<List<MaterialEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listMaterials();
});

final subjectTeacherRemarksProvider = FutureProvider<List<SubjectRemarkEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listRemarks();
});

final subjectTeacherReportsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).loadReports();
});

final subjectTeacherStudentsProvider = FutureProvider.family<List<SubjectStudent>, ({String className, String streamName})>((ref, q) async {
  return ref.watch(subjectTeacherRepositoryProvider).listStudents(className: q.className, streamName: q.streamName);
});

final subjectTeacherNoticesProvider = FutureProvider<List<SubjectNoticeEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listNotices();
});

final subjectTeacherDisciplineProvider = FutureProvider<List<DisciplineReferralEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listDisciplineReferrals();
});

final subjectTeacherDiaryProvider = FutureProvider<List<TeachingDiaryEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listDiaryEntries();
});

final subjectTeacherStudentLeaveProvider = FutureProvider<List<StudentLeaveEntry>>((ref) async {
  return ref.watch(subjectTeacherRepositoryProvider).listStudentLeave();
});
