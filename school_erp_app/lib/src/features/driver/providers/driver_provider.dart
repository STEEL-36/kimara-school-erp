import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/driver/data/driver_repository.dart';

final driverVehicleProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(driverRepositoryProvider).loadVehicle());
final driverRouteProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(driverRepositoryProvider).loadRoute());
final driverPassengersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listPassengers());
final driverInspectionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listInspections());
final driverActiveTripProvider = FutureProvider<Map<String, dynamic>?>((ref) => ref.watch(driverRepositoryProvider).loadActiveTrip());
final driverTripsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listTrips());
final driverFuelProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listFuel());
final driverIncidentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listIncidents());
final driverMaintenanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listMaintenance());
final driverNotificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(driverRepositoryProvider).listNotifications());
final driverReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(driverRepositoryProvider).loadReports());
