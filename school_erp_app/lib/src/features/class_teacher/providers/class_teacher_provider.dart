import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/academic_unit_scope.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';

import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';

final classTeacherAssignmentProvider = FutureProvider<ClassTeacherAssignment?>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  final assignment = await repo.fetchAssignment();
  final unit = ref.watch(activeAcademicUnitProvider);
  if (assignment == null || unit == null || unit.isEmpty) return assignment;
  return classBelongsToActiveUnit(unit, assignment.className) ? assignment : null;
});

final classTeacherStudentsProvider = FutureProvider<List<ClassStudent>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listStudents();
});

final classTeacherDisciplineProvider = FutureProvider<List<ClassDisciplineRecord>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listDiscipline();
});

final classTeacherRemarksProvider = FutureProvider<List<ReportCardRemark>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listRemarks();
});

final classTeacherPromotionsProvider = FutureProvider<List<PromotionRecommendation>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listPromotions();
});

final classTeacherNoticesProvider = FutureProvider<List<ParentNotice>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listNotices();
});

final classTeacherWelfareProvider = FutureProvider<List<WelfareCase>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.listWelfare();
});

final classTeacherAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(classTeacherRepositoryProvider);
  return repo.loadAnalytics();
});
