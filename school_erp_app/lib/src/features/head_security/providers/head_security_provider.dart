import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/head_security/data/head_security_repository.dart';

final headSecurityStaffProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listStaff());
final headSecurityRostersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listRosters());
final headSecurityAccessLogsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listAccessLogs());
final headSecurityVisitorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listVisitors());
final headSecurityVehiclesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listVehicles());
final headSecurityIncidentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listIncidents());
final headSecurityEmergenciesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listEmergencies());
final headSecurityDrillsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listDrills());
final headSecurityCctvProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listCctv());
final headSecurityPatrolsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listPatrols());
final headSecurityLostFoundProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listLostFound());
final headSecurityEquipmentProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listEquipment());
final headSecurityCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headSecurityRepositoryProvider).listCommunications());
final headSecurityReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headSecurityRepositoryProvider).loadReports());
