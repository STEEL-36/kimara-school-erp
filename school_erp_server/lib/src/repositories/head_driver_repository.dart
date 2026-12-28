import 'package:school_erp_server/src/models/head_driver.dart';

abstract class HeadDriverRepository {
  Future<List<TransportVehicle>> listVehicles();
  Future<VehicleMaintenance> saveMaintenance(VehicleMaintenance record);
  Future<List<VehicleMaintenance>> listMaintenance();
  Future<List<TransportDriver>> listDrivers();
  Future<TransportDriver> assignDriver(TransportDriver driver, {String? vehicleId, String? routeId});
  Future<List<TransportRoute>> listRoutes();
  Future<TransportRoute> saveRoute(TransportRoute route);
  Future<List<StudentTransportAssignment>> listStudentAssignments();
  Future<StudentTransportAssignment> saveStudentAssignment(StudentTransportAssignment assignment);
  Future<List<TransportTrip>> listTrips();
  Future<TransportTrip> saveTrip(TransportTrip trip);
  Future<List<FuelRecord>> listFuel();
  Future<FuelRecord> saveFuel(FuelRecord record);
  Future<List<TransportIncident>> listIncidents();
  Future<TransportIncident> saveIncident(TransportIncident incident);
  Future<List<TransportNotice>> listNotices();
  Future<TransportNotice> saveNotice(TransportNotice notice);
}

class InMemoryHeadDriverRepository implements HeadDriverRepository {
  static final shared = InMemoryHeadDriverRepository();

  static final _vehicles = <TransportVehicle>[];

  static final _maintenance = <VehicleMaintenance>[];

  static final _drivers = <TransportDriver>[];

  static final _routes = <TransportRoute>[];

  static final _studentAssignments = <StudentTransportAssignment>[];

  static final _trips = <TransportTrip>[];

  static final _fuel = <FuelRecord>[];

  static final _incidents = <TransportIncident>[];

  static final _notices = <TransportNotice>[];
  static final _driverAssignments = <String, String>{};

  @override
  Future<List<TransportVehicle>> listVehicles() async => List.from(_vehicles);

  @override
  Future<List<VehicleMaintenance>> listMaintenance() async => List.from(_maintenance);

  @override
  Future<VehicleMaintenance> saveMaintenance(VehicleMaintenance record) async {
    _maintenance.add(record);
    return record;
  }

  @override
  Future<List<TransportDriver>> listDrivers() async => List.from(_drivers);

  @override
  Future<TransportDriver> assignDriver(TransportDriver driver, {String? vehicleId, String? routeId}) async {
    if (driver.licenseExpiry.compareTo(DateTime.now().toIso8601String().split('T').first) < 0) {
      throw StateError('Driver license expired');
    }
    if (vehicleId != null) {
      if (_driverAssignments.values.contains(vehicleId) && _driverAssignments[driver.id] != vehicleId) {
        throw StateError('Vehicle already assigned to another driver');
      }
      _driverAssignments[driver.id] = vehicleId;
    }
    return driver;
  }

  @override
  Future<List<TransportRoute>> listRoutes() async => List.from(_routes);

  @override
  Future<TransportRoute> saveRoute(TransportRoute route) async {
    final i = _routes.indexWhere((r) => r.id == route.id);
    if (i >= 0) {
      _routes[i] = route;
    } else {
      _routes.add(route);
    }
    return route;
  }

  @override
  Future<List<StudentTransportAssignment>> listStudentAssignments() async => List.from(_studentAssignments);

  @override
  Future<StudentTransportAssignment> saveStudentAssignment(StudentTransportAssignment assignment) async {
    final i = _studentAssignments.indexWhere((s) => s.id == assignment.id);
    if (i >= 0) {
      _studentAssignments[i] = assignment;
    } else {
      _studentAssignments.add(assignment);
    }
    return assignment;
  }

  @override
  Future<List<TransportTrip>> listTrips() async => List.from(_trips);

  @override
  Future<TransportTrip> saveTrip(TransportTrip trip) async {
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i >= 0) {
      _trips[i] = trip;
    } else {
      _trips.add(trip);
    }
    return trip;
  }

  @override
  Future<List<FuelRecord>> listFuel() async => List.from(_fuel);

  @override
  Future<FuelRecord> saveFuel(FuelRecord record) async {
    _fuel.add(record);
    return record;
  }

  @override
  Future<List<TransportIncident>> listIncidents() async => List.from(_incidents);

  @override
  Future<TransportIncident> saveIncident(TransportIncident incident) async {
    _incidents.add(incident);
    return incident;
  }

  @override
  Future<List<TransportNotice>> listNotices() async => List.from(_notices);

  @override
  Future<TransportNotice> saveNotice(TransportNotice notice) async {
    _notices.add(notice);
    return notice;
  }
}
