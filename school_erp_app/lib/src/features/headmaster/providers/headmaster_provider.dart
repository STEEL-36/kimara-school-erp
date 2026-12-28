import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/headmaster/data/headmaster_repository.dart';

final headmasterDashboardProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadDashboard(),
);

final headmasterStatisticsProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadStatistics(),
);

final headmasterAdmissionsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(headmasterRepositoryProvider).listAdmissions(),
);

final headmasterStudentFiltersProvider = StateProvider<({String? className, String? stream, String? status})>(
  (ref) => (className: null, stream: null, status: null),
);

final headmasterStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  final filters = ref.watch(headmasterStudentFiltersProvider);
  return ref.watch(headmasterRepositoryProvider).listStudents(
        className: filters.className,
        stream: filters.stream,
        status: filters.status,
      );
});

final headmasterAcademicsProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadAcademics(),
);

final headmasterStaffProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadStaff(),
);

final headmasterDisciplineProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadDiscipline(),
);

final headmasterHostelProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadHostel(),
);

final headmasterSecurityProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadSecurity(),
);

final headmasterHealthProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadHealth(),
);

final headmasterTransportProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadTransport(),
);

final headmasterKitchenProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadKitchen(),
);

final headmasterApprovalsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(headmasterRepositoryProvider).listApprovals(),
);

final headmasterPendingReportCardsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(headmasterRepositoryProvider).listPendingReportCards(),
);

final headmasterReportsProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(headmasterRepositoryProvider).loadReports(),
);

final headmasterAuditLogsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(headmasterRepositoryProvider).listAuditLogs(),
);

/// Refreshes all headmaster data after operational actions.
void invalidateHeadmasterProviders(WidgetRef ref) {
  ref.invalidate(headmasterDashboardProvider);
  ref.invalidate(headmasterStatisticsProvider);
  ref.invalidate(headmasterAdmissionsProvider);
  ref.invalidate(headmasterStudentsProvider);
  ref.invalidate(headmasterAcademicsProvider);
  ref.invalidate(headmasterStaffProvider);
  ref.invalidate(headmasterDisciplineProvider);
  ref.invalidate(headmasterHostelProvider);
  ref.invalidate(headmasterSecurityProvider);
  ref.invalidate(headmasterHealthProvider);
  ref.invalidate(headmasterTransportProvider);
  ref.invalidate(headmasterKitchenProvider);
  ref.invalidate(headmasterApprovalsProvider);
  ref.invalidate(headmasterPendingReportCardsProvider);
  ref.invalidate(headmasterReportsProvider);
  ref.invalidate(headmasterAuditLogsProvider);
}
