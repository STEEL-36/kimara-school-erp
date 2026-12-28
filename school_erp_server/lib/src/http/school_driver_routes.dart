import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_driver_service.dart';


class SchoolDriverRoutes {
  SchoolDriverRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SchoolDriverService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/driver')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessDriver(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Driver role required'});
      return true;
    }

    final userId = tenant.userId;

    if (path == '/api/v1/driver/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(userId));
      return true;
    }
    if (path == '/api/v1/driver/vehicle' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.assignedVehicle(userId));
      return true;
    }
    if (path == '/api/v1/driver/route' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.assignedRoute(userId));
      return true;
    }
    if (path == '/api/v1/driver/passengers' && method == 'GET') {
      final items = await service.passengerList(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }
    if (path == '/api/v1/driver/inspections' && method == 'GET') {
      final items = await service.listInspections(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/inspections' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.submitInspection(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/trips/active' && method == 'GET') {
      final trip = await service.activeTrip(userId);
      writeJson(request.response, HttpStatus.ok, {'trip': trip?.toJson()});
      return true;
    }
    if (path == '/api/v1/driver/trips' && method == 'GET') {
      final items = await service.listTrips(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/trips/start' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.startTrip(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/trips/end' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.endTrip(userId, data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/trips/attendance' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.markAttendance(userId, data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/fuel' && method == 'GET') {
      final items = await service.listFuel(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/fuel' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.submitFuel(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/incidents' && method == 'GET') {
      final items = await service.listIncidents(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/incidents' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.submitIncident(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/maintenance' && method == 'GET') {
      final items = await service.listMaintenanceRequests(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/maintenance' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.submitMaintenanceRequest(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/driver/notifications' && method == 'GET') {
      final items = await service.listNotifications(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/driver/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.personalReports(userId));
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final content = await utf8.decodeStream(request);
    if (content.isEmpty) return {};
    return jsonDecode(content) as Map<String, dynamic>;
  }
}
