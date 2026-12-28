import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/parent/data/parent_repository.dart';

/// Currently selected child on the parent portal.
final selectedParentStudentIdProvider = StateProvider<String?>((ref) => null);

final parentDashboardProvider = FutureProvider.family<Map<String, dynamic>, String?>((ref, studentId) async {
  final id = studentId ?? ref.watch(selectedParentStudentIdProvider);
  return ref.watch(parentRepositoryProvider).loadDashboard(studentId: id);
});

final parentChildrenProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(parentRepositoryProvider).listChildren());

final parentChildTimetableProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadChildTimetable(studentId));

final parentAnnouncementsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(parentRepositoryProvider).listAnnouncements());

final parentMessagesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(parentRepositoryProvider).listMessages());

final parentEventsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(parentRepositoryProvider).listEvents());

final parentAttendanceProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadAttendance(studentId));

final parentAcademicsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadAcademics(studentId));

final parentNectaResultsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadNectaResults(studentId));

final parentFeesProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadFees(studentId));

final parentHealthProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadHealth(studentId));

final parentDisciplineProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadDiscipline(studentId));

final parentTransportProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadTransport(studentId));

final parentProfileProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) => ref.watch(parentRepositoryProvider).loadProfile(studentId));

final parentLeaveListProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(parentRepositoryProvider).listLeaveRequests());
