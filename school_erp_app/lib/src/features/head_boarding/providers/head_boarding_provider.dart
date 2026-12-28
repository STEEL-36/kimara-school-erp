import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/head_boarding/data/head_boarding_repository.dart';

final headBoardingHostelsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listHostels());
final headBoardingRoomsProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>((ref, hostelId) => ref.watch(headBoardingRepositoryProvider).listRooms(hostelId: hostelId));
final headBoardingAllocationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listAllocations());
final headBoardingTransfersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listTransfers());
final headBoardingStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listStudents());
final headBoardingCheckInOutProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listCheckInOut());
final headBoardingAttendanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listAttendance());
final headBoardingLeaveProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listLeave());
final headBoardingWelfareProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listWelfare());
final headBoardingSickBayProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listSickBay());
final headBoardingDisciplineProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listDiscipline());
final headBoardingVisitorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listVisitors());
final headBoardingMaintenanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listMaintenance());
final headBoardingLostFoundProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headBoardingRepositoryProvider).listLostFound());
final headBoardingReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headBoardingRepositoryProvider).loadReports());
