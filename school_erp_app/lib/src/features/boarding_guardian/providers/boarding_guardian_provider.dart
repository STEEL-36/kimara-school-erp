import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/boarding_guardian/data/boarding_guardian_repository.dart';

final boardingGuardianStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listStudents());
final boardingGuardianAttendanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listAttendance());
final boardingGuardianWelfareProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listWelfare());
final boardingGuardianHealthProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listHealth());
final boardingGuardianDisciplineProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listDiscipline());
final boardingGuardianInspectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listInspections());
final boardingGuardianLeaveProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listLeave());
final boardingGuardianVisitorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listVisitors());
final boardingGuardianMaintenanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(boardingGuardianRepositoryProvider).listMaintenance());
final boardingGuardianReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(boardingGuardianRepositoryProvider).loadReports());
