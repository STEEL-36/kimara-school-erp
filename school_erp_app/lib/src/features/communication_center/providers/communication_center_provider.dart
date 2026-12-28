import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';

final communicationCenterSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(communicationCenterRepositoryProvider).summary();
});

final communicationCenterPermissionsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(communicationCenterRepositoryProvider).permissions();
});

final communicationCenterInboxProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>(
  (ref, category) async {
    return ref.watch(communicationCenterRepositoryProvider).inbox(category: category);
  },
);

final communicationCenterApprovalsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(communicationCenterRepositoryProvider).approvals();
});

final communicationCenterAuditProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(communicationCenterRepositoryProvider).auditLog();
});
