import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/school_director/data/school_director_repository.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';

final schoolDirectorDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).loadDashboard();
});
final schoolDirectorAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).loadAnalytics();
});
final schoolDirectorDepartmentsProvider = FutureProvider<Map<String, dynamic>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).loadDepartments();
});
final schoolDirectorApprovalsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).listApprovals();
});
final schoolDirectorStrategicGoalsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).listStrategicGoals();
});
final schoolDirectorRisksProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).listRisks();
});
final schoolDirectorComplianceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).listCompliance();
});
final schoolDirectorAdmissionsProvider = FutureProvider<Map<String, dynamic>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).loadAdmissions();
});
final schoolDirectorAuditLogsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).listAuditLogs();
});
final schoolDirectorReportsProvider = FutureProvider<Map<String, dynamic>>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return ref.watch(schoolDirectorRepositoryProvider).loadReports();
});

/// Refreshes all school-director data after executive actions.
void invalidateSchoolDirectorProviders(WidgetRef ref) {
  ref.invalidate(schoolDirectorDashboardProvider);
  ref.invalidate(schoolDirectorAnalyticsProvider);
  ref.invalidate(schoolDirectorDepartmentsProvider);
  ref.invalidate(schoolDirectorApprovalsProvider);
  ref.invalidate(schoolDirectorStrategicGoalsProvider);
  ref.invalidate(schoolDirectorRisksProvider);
  ref.invalidate(schoolDirectorComplianceProvider);
  ref.invalidate(schoolDirectorAdmissionsProvider);
  ref.invalidate(schoolDirectorAuditLogsProvider);
  ref.invalidate(schoolDirectorReportsProvider);
}
