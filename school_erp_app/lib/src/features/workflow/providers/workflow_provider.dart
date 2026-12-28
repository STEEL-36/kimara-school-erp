import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/workflow/data/workflow_repository.dart';

final workflowActionsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, requestId) async {
  return ref.watch(workflowRepositoryProvider).listActions(requestId: requestId);
});

final workflowRequestsProvider =
    FutureProvider.family<List<Map<String, dynamic>>, ({String role, String? stage})>((ref, params) async {
  return ref.watch(workflowRepositoryProvider).listRequests(
        role: params.role,
        stage: params.stage,
      );
});

final workflowTimelineProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, requestId) async {
  return ref.watch(workflowRepositoryProvider).timeline(requestId: requestId);
});

final workflowAnalyticsProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, role) async {
  return ref.watch(workflowRepositoryProvider).analytics(role: role);
});

final workflowTrendAnalyticsProvider =
    FutureProvider.family<Map<String, dynamic>, ({String role, int days, int slaHours})>(
  (ref, params) async {
    return ref.watch(workflowRepositoryProvider).analyticsTrends(
          role: params.role,
          days: params.days,
          slaHours: params.slaHours,
        );
  },
);

final workflowSlaProfilesProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, role) async {
  return ref.watch(workflowRepositoryProvider).getSlaProfiles(role: role);
});

final workflowPolicyBundleProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, role) async {
  return ref.watch(workflowRepositoryProvider).getWorkflowPolicyBundle(role: role);
});
