import 'package:school_erp_server/src/models/head_driver.dart';
import 'package:school_erp_server/src/models/school_driver.dart';
import 'package:school_erp_server/src/models/student_leave.dart';
import 'package:school_erp_server/src/repositories/head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/school_driver_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/services/student_service.dart';

class SchoolDriverService {
  SchoolDriverService(this._transportRepo, this._driverRepo);

  final HeadDriverRepository _transportRepo;
  final SchoolDriverRepository _driverRepo;
  StudentLeaveRepository? _leaveRepo;
  StudentService? _students;

  void bindLeaveRepository(StudentLeaveRepository? leaveRepo, {StudentService? students}) {
    _leaveRepo = leaveRepo;
    if (students != null) _students = students;
  }

  Future<Map<String, dynamic>> dashboardOverview(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) {
      return {'error': 'No driver assignment found for this account.'};
    }

    final driver = ctx.driver;
    final route = ctx.route;
    final vehicle = ctx.vehicle;
    final ops = await _driverRepo.vehicleOpsFor(vehicle.id) ?? {};
    final passengers = await _passengersForRoute(route.name);
    final inspection = await _driverRepo.latestInspection(driver.id);
    final activeTrip = await _driverRepo.activeTrip(driver.id);
    final notifications = await listNotifications(userId);

    final insuranceOk = _isDateValid(vehicle.insuranceExpiry);
    final licenseOk = _isDateValid(vehicle.licenseExpiry);

    return {
      'assignment': {
        'driverId': driver.id,
        'driverName': driver.fullName,
        'routeName': route.name,
        'pickupTime': '06:30',
        'dropOffTime': '07:15',
        'studentCount': passengers.length,
        'tripStatus': activeTrip?.status ?? 'NOT_STARTED',
      },
      'vehicle': {
        ...vehicle.toJson(),
        'mileage': ops['mileage'],
        'fuelLevelPercent': ops['fuelLevelPercent'],
        'lastServiceDate': ops['lastServiceDate'],
        'condition': ops['condition'],
        'insuranceStatus': insuranceOk ? 'VALID' : 'EXPIRING',
        'roadLicenseStatus': licenseOk ? 'VALID' : 'EXPIRING',
      },
      'route': {
        ...route.toJson(),
        'schedule': {'morningPickup': '06:30', 'morningDropOff': '07:15', 'afternoonPickup': '15:30', 'afternoonDropOff': '17:00'},
      },
      'inspectionToday': inspection?.toJson(),
      'activeTrip': activeTrip?.toJson(),
      'notifications': notifications.map((n) => n.toJson()).toList(),
    };
  }

  Future<Map<String, dynamic>> assignedVehicle(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return {'error': 'No assignment'};
    final ops = await _driverRepo.vehicleOpsFor(ctx.vehicle.id) ?? {};
    final insuranceOk = _isDateValid(ctx.vehicle.insuranceExpiry);
    final licenseOk = _isDateValid(ctx.vehicle.licenseExpiry);
    return {
      'vehicle': {
        ...ctx.vehicle.toJson(),
        'mileage': ops['mileage'],
        'fuelLevelPercent': ops['fuelLevelPercent'],
        'lastServiceDate': ops['lastServiceDate'],
        'condition': ops['condition'],
        'insuranceStatus': insuranceOk ? 'VALID' : 'EXPIRING',
        'roadLicenseStatus': licenseOk ? 'VALID' : 'EXPIRING',
      },
    };
  }

  Future<Map<String, dynamic>> assignedRoute(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return {'error': 'No assignment'};
    final passengers = await _passengersForRoute(ctx.route.name);
    return {
      'route': {
        ...ctx.route.toJson(),
        'schedule': {'morningPickup': '06:30', 'morningDropOff': '07:15', 'afternoonPickup': '15:30', 'afternoonDropOff': '17:00'},
        'assignedStudents': passengers,
      },
    };
  }

  Future<List<Map<String, dynamic>>> passengerList(String userId) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) return [];
    return _passengersForRoute(ctx.route.name);
  }

  Future<VehicleInspection> submitInspection(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final checks = (body['checks'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v.toString()));
    final overall = checks.values.every((v) => v == 'PASS') ? 'PASS' : 'FAIL';
    final id = body['id'] as String? ?? 'insp-${DateTime.now().millisecondsSinceEpoch}';
    return _driverRepo.saveInspection(VehicleInspection(
      id: id,
      driverId: ctx.driver.id,
      vehicleId: ctx.vehicle.id,
      inspectionDate: DateTime.now().toIso8601String().split('T').first,
      checks: checks,
      overallStatus: overall,
      notes: body['notes'] as String?,
    ));
  }

  Future<List<VehicleInspection>> listInspections(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    return _driverRepo.listInspections(driverId);
  }

  Future<DriverTripSession> startTrip(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final existing = await _driverRepo.activeTrip(ctx.driver.id);
    if (existing != null) throw StateError('Trip already in progress');
    final passengers = await _passengersForRoute(ctx.route.name);
    final log = passengers
        .map((p) => PassengerAttendance(
              studentId: p['studentId'] as String,
              studentName: p['studentName'] as String,
              status: 'SCHEDULED',
            ))
        .toList();
    final id = body['id'] as String? ?? 'dtrip-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    return _driverRepo.saveTrip(DriverTripSession(
      id: id,
      driverId: ctx.driver.id,
      routeName: ctx.route.name,
      vehiclePlate: ctx.vehicle.plateNumber,
      tripDate: now.toIso8601String().split('T').first,
      departureTime: body['departureTime'] as String? ?? '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      startingMileage: body['startingMileage'] as int? ?? 0,
      vehicleCondition: body['vehicleCondition'] as String? ?? 'GOOD',
      status: 'IN_PROGRESS',
      passengerLog: log,
    ));
  }

  Future<DriverTripSession> endTrip(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final active = await _driverRepo.activeTrip(ctx.driver.id);
    if (active == null) throw StateError('No active trip');
    final now = DateTime.now();
    return _driverRepo.saveTrip(active.copyWith(
      status: 'COMPLETED',
      arrivalTime: body['arrivalTime'] as String? ?? '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      endingMileage: body['endingMileage'] as int?,
      tripNotes: body['tripNotes'] as String?,
    ));
  }

  Future<DriverTripSession> markAttendance(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final active = await _driverRepo.activeTrip(ctx.driver.id);
    if (active == null) throw StateError('No active trip');
    final studentId = body['studentId'] as String? ?? '';
    final status = body['status'] as String? ?? 'PICKED_UP';
    final log = active.passengerLog.map((p) {
      if (p.studentId == studentId) {
        return PassengerAttendance(studentId: p.studentId, studentName: p.studentName, status: status);
      }
      return p;
    }).toList();
    return _driverRepo.saveTrip(active.copyWith(passengerLog: log));
  }

  Future<DriverTripSession?> activeTrip(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return null;
    return _driverRepo.activeTrip(driverId);
  }

  Future<List<DriverTripSession>> listTrips(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    return _driverRepo.listTrips(driverId);
  }

  Future<DriverFuelSubmission> submitFuel(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final id = body['id'] as String? ?? 'dfuel-${DateTime.now().millisecondsSinceEpoch}';
    return _driverRepo.saveFuel(DriverFuelSubmission(
      id: id,
      driverId: ctx.driver.id,
      vehiclePlate: ctx.vehicle.plateNumber,
      purchaseDate: body['purchaseDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      litres: (body['litres'] as num?)?.toDouble() ?? 0,
      costTzs: (body['costTzs'] as num?)?.toDouble() ?? 0,
      mileage: body['mileage'] as int? ?? 0,
      status: 'PENDING_APPROVAL',
    ));
  }

  Future<List<DriverFuelSubmission>> listFuel(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    return _driverRepo.listFuel(driverId);
  }

  Future<DriverIncidentReport> submitIncident(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final id = body['id'] as String? ?? 'dinc-${DateTime.now().millisecondsSinceEpoch}';
    final report = await _driverRepo.saveIncident(DriverIncidentReport(
      id: id,
      driverId: ctx.driver.id,
      incidentDate: body['incidentDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
      incidentTime: body['incidentTime'] as String? ?? '—',
      location: body['location'] as String? ?? '',
      incidentType: body['incidentType'] as String? ?? 'OTHER',
      description: body['description'] as String? ?? '',
      vehiclePlate: ctx.vehicle.plateNumber,
      photoUrls: (body['photoUrls'] as List<dynamic>? ?? []).cast<String>(),
    ));
    await _transportRepo.saveIncident(TransportIncident(
      id: id,
      incidentDate: report.incidentDate,
      incidentTime: report.incidentTime,
      vehiclePlate: report.vehiclePlate,
      driverName: ctx.driver.fullName,
      incidentType: report.incidentType,
      description: report.description,
      correctiveAction: 'Reported by driver — pending review',
    ));
    return report;
  }

  Future<List<DriverIncidentReport>> listIncidents(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    return _driverRepo.listIncidents(driverId);
  }

  Future<DriverMaintenanceRequest> submitMaintenanceRequest(String userId, Map<String, dynamic> body) async {
    final ctx = await _resolveContext(userId);
    if (ctx == null) throw StateError('No driver assignment');
    final id = body['id'] as String? ?? 'dmnt-${DateTime.now().millisecondsSinceEpoch}';
    return _driverRepo.saveMaintenanceRequest(DriverMaintenanceRequest(
      id: id,
      driverId: ctx.driver.id,
      vehicleId: ctx.vehicle.id,
      plateNumber: ctx.vehicle.plateNumber,
      reportedDate: DateTime.now().toIso8601String().split('T').first,
      issueType: body['issueType'] as String? ?? 'OTHER',
      description: body['description'] as String? ?? '',
      status: 'OPEN',
    ));
  }

  Future<List<DriverMaintenanceRequest>> listMaintenanceRequests(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    return _driverRepo.listMaintenanceRequests(driverId);
  }

  Future<List<DriverNotification>> listNotifications(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return [];
    final base = await _driverRepo.listNotifications(driverId);
    final ctx = await _resolveContext(userId);
    if (ctx == null) return base;
    final leaveAlerts = await _leaveNotificationsForDriver(ctx);
    return [...leaveAlerts, ...base];
  }

  Future<List<DriverNotification>> _leaveNotificationsForDriver(_DriverContext ctx) async {
    final leaveRepo = _leaveRepo;
    if (leaveRepo == null) return const [];
    final allLeaves = await leaveRepo.listAll();
    final assignments = await _transportRepo.listStudentAssignments();
    final routeStudentIds = {
      for (final a in assignments)
        if (a.routeName == ctx.route.name && a.status == 'ACTIVE') a.studentId,
    };
    final out = <DriverNotification>[];
    for (final l in allLeaves) {
      if (l.leaveMode != 'DAY_SCHOLAR') continue;
      if (l.status != 'APPROVED' && l.status != 'STUDENT_RELEASED') continue;
      final student = _students == null ? null : await _students!.getStudent(l.studentId);
      final matchesRoute = routeStudentIds.contains(l.studentId) ||
          (student != null &&
              student.transportRequired &&
              ((student.assignedTransportRoute ?? student.route ?? '').trim().toLowerCase() ==
                      ctx.route.name.trim().toLowerCase() ||
                  (student.assignedTransportDriver ?? '').trim().toLowerCase() ==
                      ctx.driver.fullName.trim().toLowerCase()));
      if (!matchesRoute) continue;
      final stop = (student?.assignedTransportPickupPoint ?? student?.pickupPoint ?? '').trim();
      final stopText = stop.isEmpty ? '' : ' · Stop: $stop';
      out.add(DriverNotification(
        id: 'leave-notif-${l.id}',
        category: 'STUDENT_LEAVE',
        title: 'Approved Leave: ${l.studentName} (${l.classLabel})',
        message: '${l.departureDate} → ${l.returnDate} · ${l.reason}$stopText · Route: ${ctx.route.name}',
        priority: 'HIGH',
        createdAt: l.approvedAt ?? l.createdAt ?? '',
      ));
    }
    return out;
  }

  Future<Map<String, dynamic>> personalReports(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return {};
    final trips = await _driverRepo.listTrips(driverId);
    final fuel = await _driverRepo.listFuel(driverId);
    final incidents = await _driverRepo.listIncidents(driverId);
    final ctx = await _resolveContext(userId);
    return {
      'tripHistory': trips.map((t) => t.toJson()).toList(),
      'fuelHistory': fuel.map((f) => f.toJson()).toList(),
      'incidentHistory': incidents.map((i) => i.toJson()).toList(),
      'assignedRoute': ctx?.route.toJson(),
      'vehicleUsage': trips
          .where((t) => t.distanceCovered != null)
          .map((t) => {
                'tripDate': t.tripDate,
                'distanceKm': t.distanceCovered,
                'routeName': t.routeName,
              })
          .toList(),
      'maintenanceHistory': (await _driverRepo.listMaintenanceRequests(driverId)).map((m) => m.toJson()).toList(),
    };
  }

  Future<List<Map<String, dynamic>>> _passengersForRoute(String routeName) async {
    final students = await _transportRepo.listStudentAssignments();
    final active = students.where((s) => s.routeName == routeName && s.status == 'ACTIVE');
    final leavesByStudent = <String, StudentLeaveRequest>{};
    if (_leaveRepo != null) {
      for (final l in await _leaveRepo!.listAll()) {
        if (l.leaveMode == 'DAY_SCHOLAR' && (l.status == 'APPROVED' || l.status == 'STUDENT_RELEASED')) {
          leavesByStudent[l.studentId] = l;
        }
      }
    }
    final out = <Map<String, dynamic>>[];
    for (final s in active) {
      final detail = await _driverRepo.passengerDetailFor(s.studentId);
      final leave = leavesByStudent[s.studentId];
      out.add({
        ...s.toJson(),
        'classLabel': detail['classLabel'],
        'emergencyContact': detail['emergencyContact'],
        if (leave != null) ...{
          'onApprovedLeave': true,
          'leaveDepartureDate': leave.departureDate,
          'leaveReturnDate': leave.returnDate,
          'leaveReason': leave.reason,
        },
      });
    }
    return out;
  }

  Future<_DriverContext?> _resolveContext(String userId) async {
    final driverId = await _driverRepo.driverIdForUser(userId);
    if (driverId == null) return null;
    final drivers = await _transportRepo.listDrivers();
    TransportDriver? driver;
    for (final d in drivers) {
      if (d.id == driverId) {
        driver = d;
        break;
      }
    }
    if (driver == null) return null;
    final routes = await _transportRepo.listRoutes();
    TransportRoute? route;
    for (final r in routes) {
      if (r.assignedDriverId == driverId) {
        route = r;
        break;
      }
    }
    if (route == null) return null;
    final vehicles = await _transportRepo.listVehicles();
    TransportVehicle? vehicle;
    for (final v in vehicles) {
      if (v.id == route.assignedVehicleId) {
        vehicle = v;
        break;
      }
    }
    if (vehicle == null) return null;
    return _DriverContext(driver: driver, route: route, vehicle: vehicle);
  }

  bool _isDateValid(String? dateStr) {
    if (dateStr == null) return false;
    final exp = DateTime.tryParse(dateStr);
    if (exp == null) return false;
    return exp.isAfter(DateTime.now());
  }
}

class _DriverContext {
  const _DriverContext({required this.driver, required this.route, required this.vehicle});
  final TransportDriver driver;
  final TransportRoute route;
  final TransportVehicle vehicle;
}
