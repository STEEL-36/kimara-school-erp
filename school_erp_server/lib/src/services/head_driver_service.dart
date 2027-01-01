import 'package:school_erp_server/src/models/head_driver.dart';
import 'package:school_erp_server/src/repositories/head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/utils/tanzanian_driving_license.dart';

class HeadDriverService {
  HeadDriverService(this._repo);
  final HeadDriverRepository _repo;
  StudentLeaveRepository? _leaveRepo;
  StudentService? _students;

  void bindLeaveRepository(StudentLeaveRepository? leaveRepo, {StudentService? students}) {
    _leaveRepo = leaveRepo;
    if (students != null) _students = students;
  }

  Future<Map<String, dynamic>> dashboardOverview() async {
    final vehicles = await _repo.listVehicles();
    final drivers = await _repo.listDrivers();
    final routes = await _repo.listRoutes();
    final trips = await _repo.listTrips();
    final students = await _repo.listStudentAssignments();
    final maintenance = await _repo.listMaintenance();

    final activeVehicles = vehicles.where((v) => v.status == 'ACTIVE').length;
    final maintenanceVehicles = vehicles.where((v) => v.status == 'UNDER_MAINTENANCE').length;
    final todayTrips = trips.where((t) => t.status != 'CANCELLED').length;
    final completedRoutes = trips.where((t) => t.status == 'COMPLETED').length;
    final totalRoutes = trips.isEmpty ? 1 : trips.length;

    final alerts = <Map<String, dynamic>>[];
    final now = DateTime.now();
    for (final v in vehicles) {
      if (v.insuranceExpiry != null) {
        final exp = DateTime.tryParse(v.insuranceExpiry!);
        if (exp != null && exp.difference(now).inDays < 60) {
          alerts.add({'title': 'Insurance expiring: ${v.plateNumber}', 'type': 'INSURANCE', 'priority': 'HIGH'});
        }
      }
      if (v.licenseExpiry != null) {
        final exp = DateTime.tryParse(v.licenseExpiry!);
        if (exp != null && exp.difference(now).inDays < 60) {
          alerts.add({'title': 'Road license expiring: ${v.plateNumber}', 'type': 'LICENSE', 'priority': 'HIGH'});
        }
      }
    }
    for (final d in drivers) {
      final exp = DateTime.tryParse(d.licenseExpiry);
      if (exp != null && exp.difference(now).inDays < 60) {
        alerts.add({'title': 'Driver license expiring: ${d.fullName}', 'type': 'DRIVER_LICENSE', 'priority': 'HIGH'});
      }
    }
    if (maintenanceVehicles > 0) {
      alerts.add({'title': '$maintenanceVehicles vehicle(s) under maintenance', 'type': 'MAINTENANCE', 'priority': 'MEDIUM'});
    }
    if (maintenance.any((m) => m.serviceType == 'PREVENTIVE')) {
      alerts.add({'title': 'Upcoming preventive maintenance due', 'type': 'MAINTENANCE', 'priority': 'MEDIUM'});
    }
    final incidents = await _repo.listIncidents();
    for (final inc in incidents.where((i) => i.incidentType == 'BREAKDOWN')) {
      alerts.add({'title': 'Breakdown: ${inc.vehiclePlate}', 'type': 'BREAKDOWN', 'priority': 'HIGH'});
    }
    if (_leaveRepo != null) {
      final assignedStudentIds = {for (final s in students) if (s.status == 'ACTIVE') s.studentId};
      for (final l in await _leaveRepo!.listAll()) {
        if (l.leaveMode != 'DAY_SCHOLAR') continue;
        if (l.status != 'APPROVED' && l.status != 'STUDENT_RELEASED') continue;
        final st = _students == null ? null : await _students!.getStudent(l.studentId);
        final usesTransport = assignedStudentIds.contains(l.studentId) || (st?.transportRequired ?? false);
        if (!usesTransport) continue;
        final route = (st?.assignedTransportRoute ?? st?.route ?? '').trim();
        final drv = (st?.assignedTransportDriver ?? '').trim();
        final detail = [if (route.isNotEmpty) route, if (drv.isNotEmpty) drv].join(' · ');
        alerts.add({
          'title': 'Transport leave: ${l.studentName} (${l.departureDate} → ${l.returnDate})'
              '${detail.isNotEmpty ? " [$detail]" : ""}',
          'type': 'STUDENT_LEAVE',
          'priority': 'MEDIUM',
        });
      }
    }

    return {
      'transportOverview': {
        'totalVehicles': vehicles.length,
        'activeVehicles': activeVehicles,
        'vehiclesUnderMaintenance': maintenanceVehicles,
        'totalDrivers': drivers.length,
        'activeRoutes': routes.length,
      },
      'dailyOperations': {
        'vehiclesScheduledToday': activeVehicles,
        'driversAssignedToday': drivers.where((d) => d.status == 'ACTIVE').length,
        'studentsUsingTransport': students.where((s) => s.status == 'ACTIVE').length,
        'tripsScheduledToday': todayTrips,
        'routeCompletionPercent': double.parse(((completedRoutes / totalRoutes) * 100).toStringAsFixed(1)),
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<TransportVehicle>> listVehicles() => _repo.listVehicles();

  Future<List<VehicleMaintenance>> listMaintenance() => _repo.listMaintenance();

  Future<VehicleMaintenance> createMaintenance(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'mnt-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMaintenance(VehicleMaintenance.fromJson({...body, 'id': id}));
  }

  Future<List<TransportDriver>> listDrivers() => _repo.listDrivers();

  Future<TransportDriver> assignDriver(Map<String, dynamic> body) async {
    final driverId = body['driverId'] as String? ?? '';
    final drivers = await _repo.listDrivers();
    final driver = drivers.firstWhere((d) => d.id == driverId, orElse: () => throw StateError('Driver not found'));
    TanzanianDrivingLicense.assertValidField('licenseNumber', driver.licenseNumber, required: true);
    return _repo.assignDriver(driver, vehicleId: body['vehicleId'] as String?, routeId: body['routeId'] as String?);
  }

  Future<List<TransportRoute>> listRoutes() => _repo.listRoutes();

  Future<TransportRoute> saveRoute(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'rte-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveRoute(TransportRoute.fromJson({...body, 'id': id}));
  }

  Future<List<StudentTransportAssignment>> listStudentAssignments() => _repo.listStudentAssignments();

  Future<StudentTransportAssignment> assignStudent(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sta-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveStudentAssignment(StudentTransportAssignment.fromJson({...body, 'id': id, 'status': 'ACTIVE'}));
  }

  Future<List<TransportTrip>> listTrips() => _repo.listTrips();

  Future<TransportTrip> saveTrip(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'trip-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveTrip(TransportTrip.fromJson({...body, 'id': id}));
  }

  Future<List<FuelRecord>> listFuel() => _repo.listFuel();

  Future<FuelRecord> saveFuel(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'fuel-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveFuel(FuelRecord.fromJson({...body, 'id': id}));
  }

  Future<List<TransportIncident>> listIncidents() => _repo.listIncidents();

  Future<TransportIncident> saveIncident(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'inc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveIncident(TransportIncident.fromJson({...body, 'id': id}));
  }

  Future<Map<String, dynamic>> complianceStatus() async {
    final vehicles = await _repo.listVehicles();
    final drivers = await _repo.listDrivers();
    return {
      'vehicleInspectionsDue': vehicles.where((v) => v.status == 'UNDER_MAINTENANCE').length,
      'insuranceExpiring': vehicles.where((v) => v.insuranceExpiry != null).length,
      'licenseExpiring': vehicles.where((v) => v.licenseExpiry != null).length,
      'driverLicenseExpiring': drivers.where((d) => d.licenseExpiry.isNotEmpty).length,
    };
  }

  Future<Map<String, dynamic>> reports() async {
    final vehicles = await _repo.listVehicles();
    final fuel = await _repo.listFuel();
    final routes = await _repo.listRoutes();
    final students = await _repo.listStudentAssignments();
    final totalFuelCost = fuel.fold<double>(0, (s, f) => s + f.costTzs);
    return {
      'vehicleUtilization': {'total': vehicles.length, 'active': vehicles.where((v) => v.status == 'ACTIVE').length},
      'maintenanceReport': {'records': (await _repo.listMaintenance()).length},
      'fuelConsumption': {'totalCostTzs': totalFuelCost, 'records': fuel.length},
      'driverAssignmentReport': {'activeDrivers': (await _repo.listDrivers()).where((d) => d.status == 'ACTIVE').length},
      'driverLicenseExpiry': (await _repo.listDrivers()).map((d) => {'name': d.fullName, 'expiry': d.licenseExpiry}).toList(),
      'routeUsage': routes.map((r) => {'name': r.name, 'occupancyRate': r.capacity == 0 ? 0 : (r.occupancy / r.capacity * 100).round()}).toList(),
      'routePerformance': routes.map((r) => {'name': r.name, 'distanceKm': r.distanceKm, 'estimatedMinutes': r.estimatedMinutes}).toList(),
      'transportEnrollment': {'activeStudents': students.where((s) => s.status == 'ACTIVE').length},
      'studentRouteList': students.map((s) => s.toJson()).toList(),
    };
  }

  Future<List<TransportNotice>> listNotices() => _repo.listNotices();

  Future<TransportNotice> sendNotice(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'tn-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveNotice(TransportNotice.fromJson({
      ...body,
      'id': id,
      'status': 'SENT',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    }));
  }
}
