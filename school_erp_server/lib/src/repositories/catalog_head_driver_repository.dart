import 'package:school_erp_server/src/models/head_driver.dart';
import 'package:school_erp_server/src/repositories/catalog_demo_fallback.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/head_driver_repository.dart';

/// Transport operations persisted in ERP catalog (`vehicles`, `routes`, etc.).
class CatalogHeadDriverRepository implements HeadDriverRepository {
  CatalogHeadDriverRepository(this._catalog);

  final CatalogStore _catalog;
  late final _vehicles = CatalogJsonRepository(_catalog, 'vehicles');
  late final _routes = CatalogJsonRepository(_catalog, 'routes');
  late final _trips = CatalogJsonRepository(_catalog, 'transport-trips');
  late final _maintenance = CatalogJsonRepository(_catalog, 'vehicle-maintenance');
  late final _fuel = CatalogJsonRepository(_catalog, 'fuel-records');
  late final _incidents = CatalogJsonRepository(_catalog, 'transport-incidents');
  late final _notices = CatalogJsonRepository(_catalog, 'transport-notices');
  late final _drivers = CatalogJsonRepository(_catalog, 'transport-drivers');
  late final _assignments = CatalogJsonRepository(_catalog, 'student-transport');

  static const _defaultSchool = 'sch-1';

  Future<List<T>> _listOrEmpty<T>(
    CatalogJsonRepository repo,
    T Function(Map<String, dynamic>) fromJson,
    Future<List<T>> Function() demo,
  ) async {
    final rows = await repo.listForSchool(_defaultSchool);
    if (rows.isEmpty) {
      if (CatalogDemoFallback.enabled) return demo();
      return [];
    }
    return rows.map(fromJson).toList();
  }

  @override
  Future<List<TransportVehicle>> listVehicles() =>
      _listOrEmpty(_vehicles, TransportVehicle.fromJson, InMemoryHeadDriverRepository.shared.listVehicles);

  @override
  Future<List<TransportDriver>> listDrivers() =>
      _listOrEmpty(_drivers, TransportDriver.fromJson, InMemoryHeadDriverRepository.shared.listDrivers);

  @override
  Future<List<TransportRoute>> listRoutes() =>
      _listOrEmpty(_routes, TransportRoute.fromJson, InMemoryHeadDriverRepository.shared.listRoutes);

  @override
  Future<List<TransportTrip>> listTrips() =>
      _listOrEmpty(_trips, TransportTrip.fromJson, InMemoryHeadDriverRepository.shared.listTrips);

  @override
  Future<List<VehicleMaintenance>> listMaintenance() =>
      _listOrEmpty(_maintenance, VehicleMaintenance.fromJson, InMemoryHeadDriverRepository.shared.listMaintenance);

  @override
  Future<List<FuelRecord>> listFuel() =>
      _listOrEmpty(_fuel, FuelRecord.fromJson, InMemoryHeadDriverRepository.shared.listFuel);

  @override
  Future<List<TransportIncident>> listIncidents() =>
      _listOrEmpty(_incidents, TransportIncident.fromJson, InMemoryHeadDriverRepository.shared.listIncidents);

  @override
  Future<List<TransportNotice>> listNotices() =>
      _listOrEmpty(_notices, TransportNotice.fromJson, InMemoryHeadDriverRepository.shared.listNotices);

  @override
  Future<List<StudentTransportAssignment>> listStudentAssignments() => _listOrEmpty(
        _assignments,
        StudentTransportAssignment.fromJson,
        InMemoryHeadDriverRepository.shared.listStudentAssignments,
      );

  @override
  Future<VehicleMaintenance> saveMaintenance(VehicleMaintenance record) async {
    await _maintenance.upsert(schoolId: _defaultSchool, id: record.id, fields: record.toJson());
    return record;
  }

  @override
  Future<TransportDriver> assignDriver(TransportDriver driver, {String? vehicleId, String? routeId}) async {
    final fields = {
      ...driver.toJson(),
      if (vehicleId != null) 'assignedVehicleId': vehicleId,
      if (routeId != null) 'assignedRouteId': routeId,
    };
    await _drivers.upsert(schoolId: _defaultSchool, id: driver.id, fields: fields);
    return TransportDriver.fromJson(fields);
  }

  @override
  Future<TransportRoute> saveRoute(TransportRoute route) async {
    await _routes.upsert(schoolId: _defaultSchool, id: route.id, fields: route.toJson());
    return route;
  }

  @override
  Future<StudentTransportAssignment> saveStudentAssignment(StudentTransportAssignment assignment) async {
    await _assignments.upsert(schoolId: _defaultSchool, id: assignment.id, fields: assignment.toJson());
    return assignment;
  }

  @override
  Future<TransportTrip> saveTrip(TransportTrip trip) async {
    await _trips.upsert(schoolId: _defaultSchool, id: trip.id, fields: trip.toJson());
    return trip;
  }

  @override
  Future<FuelRecord> saveFuel(FuelRecord record) async {
    await _fuel.upsert(schoolId: _defaultSchool, id: record.id, fields: record.toJson());
    return record;
  }

  @override
  Future<TransportIncident> saveIncident(TransportIncident incident) async {
    await _incidents.upsert(schoolId: _defaultSchool, id: incident.id, fields: incident.toJson());
    return incident;
  }

  @override
  Future<TransportNotice> saveNotice(TransportNotice notice) async {
    await _notices.upsert(schoolId: _defaultSchool, id: notice.id, fields: notice.toJson());
    return notice;
  }
}
