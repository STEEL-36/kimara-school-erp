import 'package:school_erp_server/src/models/school_driver.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_driver_repository.dart';

class CatalogSchoolDriverRepository implements SchoolDriverRepository {
  CatalogSchoolDriverRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemorySchoolDriverRepository();

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  Future<Map<String, String>> _userDriverLinks() async {
    final rows = await _r('driver-user-links').listForSchool(schoolId);
    if (rows.isEmpty) {
      return {};
    }
    return {for (final r in rows) r['userId'] as String: r['driverId'] as String};
  }

  @override
  Future<String?> driverIdForUser(String userId) async {
    final links = await _userDriverLinks();
    return links[userId] ?? await _mem.driverIdForUser(userId);
  }

  Future<List<T>> _forDriver<T>(
    String driverId,
    CatalogJsonRepository store,
    Future<List<T>> Function() fallback,
    T Function(Map<String, dynamic>) fromJson, {
    bool Function(T, String)? matchDriver,
  }) async {
    final rows = await catalogList(
      store: store,
      schoolId: schoolId,
      fallback: fallback,
      fromJson: fromJson,
    );
    return rows.where((item) {
      if (matchDriver != null) return matchDriver(item, driverId);
      final json = (item as dynamic).toJson() as Map<String, dynamic>?;
      return json?['driverId'] == driverId;
    }).toList();
  }

  @override
  Future<VehicleInspection?> latestInspection(String driverId) async {
    final items = await listInspections(driverId);
    if (items.isEmpty) return null;
    items.sort((a, b) => b.inspectionDate.compareTo(a.inspectionDate));
    return items.first;
  }

  @override
  Future<VehicleInspection> saveInspection(VehicleInspection inspection) => catalogSave(
        store: _r('driver-inspections'),
        schoolId: schoolId,
        item: inspection,
        id: inspection.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<VehicleInspection>> listInspections(String driverId) => _forDriver(
        driverId,
        _r('driver-inspections'),
        () => _mem.listInspections(driverId),
        VehicleInspection.fromJson,
        matchDriver: (i, id) => i.driverId == id,
      );

  @override
  Future<DriverTripSession?> activeTrip(String driverId) async {
    final trips = await listTrips(driverId);
    try {
      return trips.firstWhere((t) => t.status == 'IN_PROGRESS');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<DriverTripSession>> listTrips(String driverId) => _forDriver(
        driverId,
        _r('driver-trips'),
        () => _mem.listTrips(driverId),
        DriverTripSession.fromJson,
        matchDriver: (t, id) => t.driverId == id,
      );

  @override
  Future<DriverTripSession> saveTrip(DriverTripSession trip) => catalogSave(
        store: _r('driver-trips'),
        schoolId: schoolId,
        item: trip,
        id: trip.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<DriverFuelSubmission>> listFuel(String driverId) => _forDriver(
        driverId,
        _r('driver-fuel'),
        () => _mem.listFuel(driverId),
        DriverFuelSubmission.fromJson,
        matchDriver: (f, id) => f.driverId == id,
      );

  @override
  Future<DriverFuelSubmission> saveFuel(DriverFuelSubmission record) => catalogSave(
        store: _r('driver-fuel'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<DriverIncidentReport>> listIncidents(String driverId) => _forDriver(
        driverId,
        _r('driver-incidents'),
        () => _mem.listIncidents(driverId),
        DriverIncidentReport.fromJson,
        matchDriver: (i, id) => i.driverId == id,
      );

  @override
  Future<DriverIncidentReport> saveIncident(DriverIncidentReport report) => catalogSave(
        store: _r('driver-incidents'),
        schoolId: schoolId,
        item: report,
        id: report.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<DriverMaintenanceRequest>> listMaintenanceRequests(String driverId) => _forDriver(
        driverId,
        _r('driver-maintenance'),
        () => _mem.listMaintenanceRequests(driverId),
        DriverMaintenanceRequest.fromJson,
        matchDriver: (m, id) => m.driverId == id,
      );

  @override
  Future<DriverMaintenanceRequest> saveMaintenanceRequest(DriverMaintenanceRequest request) => catalogSave(
        store: _r('driver-maintenance'),
        schoolId: schoolId,
        item: request,
        id: request.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<Map<String, dynamic>?> vehicleOpsFor(String vehicleId) async {
    final rows = await _r('driver-vehicle-ops').listForSchool(schoolId);
    for (final row in rows) {
      if (row['vehicleId'] == vehicleId) return row;
    }
    return await _mem.vehicleOpsFor(vehicleId);
  }

  @override
  Future<Map<String, dynamic>> passengerDetailFor(String studentId) async {
    final rows = await _r('driver-passenger-details').listForSchool(schoolId);
    for (final row in rows) {
      if (row['studentId'] == studentId) return row;
    }
    return await _mem.passengerDetailFor(studentId);
  }

  @override
  Future<List<DriverNotification>> listNotifications(String driverId) async {
    final rows = await catalogList(
      store: _r('driver-notifications'),
      schoolId: schoolId,
      fallback: () => _mem.listNotifications(driverId),
      fromJson: DriverNotification.fromJson,
    );
    return rows;
  }
}
