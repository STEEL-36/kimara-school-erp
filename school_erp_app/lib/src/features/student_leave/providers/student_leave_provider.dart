import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/student_leave/data/student_leave_repository.dart';

final pendingLeaveRequestsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(studentLeaveRepositoryProvider).listPending();
});

final studentLeaveDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  return ref.watch(studentLeaveRepositoryProvider).getLeave(id);
});

final gatePassesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(studentLeaveRepositoryProvider).listGatePasses();
});

final leaveReportsProvider = FutureProvider.family<Map<String, dynamic>, String?>((ref, type) async {
  return ref.watch(studentLeaveRepositoryProvider).reports(type: type);
});

final approvedBoardingLeavesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final all = await ref.watch(studentLeaveRepositoryProvider).listAll(leaveMode: 'BOARDING', status: 'APPROVED');
  return all;
});
