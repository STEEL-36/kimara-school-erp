import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/school/academic_unit_scope.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_examination.dart';
import 'package:school_erp_app/src/features/academics/domain/curriculum.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_year.dart';
import 'package:school_erp_app/src/features/academics/domain/announcement.dart';
import 'package:school_erp_app/src/features/academics/domain/grading_scheme.dart';
import 'package:school_erp_app/src/features/academics/domain/mark_sheet.dart';
import 'package:school_erp_app/src/features/academics/domain/promotion.dart';
import 'package:school_erp_app/src/features/academics/domain/report_card.dart';
import 'package:school_erp_app/src/features/academics/domain/result_bundle.dart';
import 'package:school_erp_app/src/features/academics/domain/timetable.dart';
import 'package:school_erp_app/src/core/school/domain/school_structure.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';

String _role(Ref ref) => ref.watch(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;

String? _unit(Ref ref) => ref.watch(activeAcademicUnitProvider);

final schoolStructureConfigProvider = FutureProvider<SchoolStructure?>((ref) async {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  final raw = await ref.watch(academicStructureRepositoryProvider).getSchoolStructure(
        schoolId: schoolId,
        roleHeader: _role(ref),
      );
  if (raw.isEmpty) return null;
  return SchoolStructure.fromJson(raw);
});

final enabledLevelsFromStructureProvider = FutureProvider<List<AcademicLevel>>((ref) async {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  return ref.watch(academicStructureRepositoryProvider).getEnabledLevels(
        schoolId: schoolId,
        roleHeader: _role(ref),
      );
});

final enabledModulesFromStructureProvider = FutureProvider<List<String>>((ref) async {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  return ref.watch(academicStructureRepositoryProvider).getEnabledModules(
        schoolId: schoolId,
        roleHeader: _role(ref),
      );
});

final academicYearsProvider = FutureProvider<List<AcademicYear>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listYears(roleHeader: _role(ref));
});

final activeAcademicYearProvider = FutureProvider<AcademicYear?>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).fetchActiveYear(roleHeader: _role(ref));
});

final gradingSchemesProvider = FutureProvider<List<GradingScheme>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listGradingSchemes(roleHeader: _role(ref));
});

typedef MarkApprovalFilters = ({
  String? academicYear,
  String? term,
  String? className,
  String? streamName,
  String? subject,
  String? teacherName,
});

final pendingMarkApprovalsProvider = FutureProvider.family<List<MarkSheet>, MarkApprovalFilters>((ref, filters) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listPendingMarkApprovals(
        roleHeader: _role(ref),
        academicYear: filters.academicYear,
        term: filters.term,
        className: filters.className,
        streamName: filters.streamName,
        subject: filters.subject,
        teacherName: filters.teacherName,
      );
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (s) => s.className);
});

final pendingHodMarkApprovalsProvider = FutureProvider.family<List<MarkSheet>, MarkApprovalFilters>((ref, filters) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listPendingHodMarkApprovals(
        roleHeader: _role(ref),
        academicYear: filters.academicYear,
        term: filters.term,
        className: filters.className,
        streamName: filters.streamName,
        subject: filters.subject,
        teacherName: filters.teacherName,
      );
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (s) => s.className);
});

final academicStreamsProvider = FutureProvider<List<String>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listStreams(roleHeader: _role(ref));
});

final alumniListProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listAlumni(roleHeader: _role(ref));
  return scopeListByActiveUnit(
    unit: _unit(ref),
    items: items,
    classNameOf: (e) => '${e['className'] ?? ''}',
  );
});

final examinationsProvider = FutureProvider<List<Examination>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listExaminations(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (e) => e.className);
});

final subjectGroupsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listSubjectGroups(roleHeader: _role(ref));
  return scopeListByActiveUnit(
    unit: _unit(ref),
    items: items,
    classNameOf: (e) => '${e['className'] ?? ''}',
  );
});

final timetableSlotsProvider = FutureProvider<List<TimetableSlot>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listTimetableSlots(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (s) => s.className);
});

final timetableConflictsProvider = FutureProvider<List<TimetableConflict>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listTimetableConflicts(roleHeader: _role(ref));
});

final resultsProvider = FutureProvider<List<ResultBundle>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listResults(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (b) => b.className);
});

final pendingPromotionsProvider = FutureProvider<List<PromotionCandidate>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listPendingPromotions(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (p) => p.currentClass);
});

final reportCardsProvider = FutureProvider<List<ReportCard>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listReportCards(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (c) => c.className);
});

final announcementsProvider = FutureProvider<List<AcademicAnnouncement>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listAnnouncements(roleHeader: _role(ref));
});

final analyticsOverviewProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).fetchAnalyticsOverview(roleHeader: _role(ref));
});

final curriculumSubjectsProvider = FutureProvider<List<CurriculumSubject>>((ref) async {
  return ref.watch(academicStructureRepositoryProvider).listCurriculumSubjects(roleHeader: _role(ref));
});

final subjectAssignmentsProvider = FutureProvider<List<SubjectAssignment>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listSubjectAssignments(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (a) => a.className);
});

final teacherAllocationsProvider = FutureProvider<List<TeacherAllocation>>((ref) async {
  final items = await ref.watch(academicStructureRepositoryProvider).listTeacherAllocations(roleHeader: _role(ref));
  return scopeListByActiveUnit(unit: _unit(ref), items: items, classNameOf: (a) => a.className);
});
