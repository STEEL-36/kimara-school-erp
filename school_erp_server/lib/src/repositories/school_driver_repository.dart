import 'package:school_erp_server/src/models/school_driver.dart';

abstract class SchoolDriverRepository {
  Future<String?> driverIdForUser(String userId);
  Future<VehicleInspection?> latestInspection(String driverId);
  Future<VehicleInspection> saveInspection(VehicleInspection inspection);
  Future<List<VehicleInspection>> listInspections(String driverId);
  Future<DriverTripSession?> activeTrip(String driverId);
  Future<List<DriverTripSession>> listTrips(String driverId);
  Future<DriverTripSession> saveTrip(DriverTripSession trip);
  Future<List<DriverFuelSubmission>> listFuel(String driverId);
  Future<DriverFuelSubmission> saveFuel(DriverFuelSubmission record);
  Future<List<DriverIncidentReport>> listIncidents(String driverId);
  Future<DriverIncidentReport> saveIncident(DriverIncidentReport report);
  Future<List<DriverMaintenanceRequest>> listMaintenanceRequests(String driverId);
  Future<DriverMaintenanceRequest> saveMaintenanceRequest(DriverMaintenanceRequest request);
  Future<List<DriverNotification>> listNotifications(String driverId);
  Future<Map<String, dynamic>?> vehicleOpsFor(String vehicleId);
  Future<Map<String, dynamic>> passengerDetailFor(String studentId);
}

class InMemorySchoolDriverRepository implements SchoolDriverRepository {
  static const _userDriverMap = <String, String>{};

  static final _inspections = <VehicleInspection>[];
  static final _trips = <DriverTripSession>[];
  static final _fuel = <DriverFuelSubmission>[];
  static final _incidents = <DriverIncidentReport>[];
  static final _maintenanceRequests = <DriverMaintenanceRequest>[];
  static final _notifications = <DriverNotification>[];

  static const _vehicleOps = <String, dynamic>{};

  static const _passengerDetails = <String, dynamic>{};

  @override
  Future<String?> driverIdForUser(String userId) async => _userDriverMap[userId];

  @override
  Future<VehicleInspection?> latestInspection(String driverId) async {
    final items = _inspections.where((i) => i.driverId == driverId).toList();
    if (items.isEmpty) return null;
    items.sort((a, b) => b.inspectionDate.compareTo(a.inspectionDate));
    return items.first;
  }

  @override
  Future<VehicleInspection> saveInspection(VehicleInspection inspection) async {
    _inspections.add(inspection);
    return inspection;
  }

  @override
  Future<List<VehicleInspection>> listInspections(String driverId) async =>
      _inspections.where((i) => i.driverId == driverId).toList();

  @override
  Future<DriverTripSession?> activeTrip(String driverId) async {
    try {
      return _trips.firstWhere((t) => t.driverId == driverId && t.status == 'IN_PROGRESS');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<DriverTripSession>> listTrips(String driverId) async =>
      _trips.where((t) => t.driverId == driverId).toList();

  @override
  Future<DriverTripSession> saveTrip(DriverTripSession trip) async {
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i >= 0) {
      _trips[i] = trip;
    } else {
      _trips.add(trip);
    }
    return trip;
  }

  @override
  Future<List<DriverFuelSubmission>> listFuel(String driverId) async =>
      _fuel.where((f) => f.driverId == driverId).toList();

  @override
  Future<DriverFuelSubmission> saveFuel(DriverFuelSubmission record) async {
    _fuel.add(record);
    return record;
  }

  @override
  Future<List<DriverIncidentReport>> listIncidents(String driverId) async =>
      _incidents.where((i) => i.driverId == driverId).toList();

  @override
  Future<DriverIncidentReport> saveIncident(DriverIncidentReport report) async {
    _incidents.add(report);
    return report;
  }

  @override
  Future<List<DriverMaintenanceRequest>> listMaintenanceRequests(String driverId) async =>
      _maintenanceRequests.where((m) => m.driverId == driverId).toList();

  @override
  Future<DriverMaintenanceRequest> saveMaintenanceRequest(DriverMaintenanceRequest request) async {
    _maintenanceRequests.add(request);
    return request;
  }

  @override
  Future<List<DriverNotification>> listNotifications(String driverId) async => List.from(_notifications);

  @override
  Future<Map<String, dynamic>?> vehicleOpsFor(String vehicleId) async =>
      _vehicleOps[vehicleId] == null ? null : Map<String, dynamic>.from(_vehicleOps[vehicleId]!);

  @override
  Future<Map<String, dynamic>> passengerDetailFor(String studentId) async =>
      Map<String, dynamic>.from(_passengerDetails[studentId] ?? {'classLabel': '—', 'emergencyContact': '—'});
}
