import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/security_guard/data/security_guard_repository.dart';

final securityGuardDutyProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(securityGuardRepositoryProvider).loadDuty());
final securityGuardVisitorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listVisitors());
final securityGuardStudentExitsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listStudentExits());
final securityGuardVehiclesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listVehicles());
final securityGuardPatrolsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listPatrols());
final securityGuardIncidentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listIncidents());
final securityGuardEmergenciesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listEmergencies());
final securityGuardMissingStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listMissingStudents());
final securityGuardLostFoundProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listLostFound());
final securityGuardEquipmentProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listEquipment());
final securityGuardCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(securityGuardRepositoryProvider).listCommunications());
final securityGuardReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(securityGuardRepositoryProvider).loadReports());
