import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/head_driver/data/head_driver_repository.dart';

final headDriverVehiclesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listVehicles());
final headDriverMaintenanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listMaintenance());
final headDriverDriversProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listDrivers());
final headDriverRoutesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listRoutes());
final headDriverStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listStudents());
final headDriverTripsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listTrips());
final headDriverFuelProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listFuel());
final headDriverIncidentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headDriverRepositoryProvider).listIncidents());
final headDriverComplianceProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headDriverRepositoryProvider).loadCompliance());
final headDriverReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headDriverRepositoryProvider).loadReports());
