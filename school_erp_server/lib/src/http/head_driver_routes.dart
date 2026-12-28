import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/head_driver_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class HeadDriverRoutes {
  HeadDriverRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final HeadDriverService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/head-driver')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessHeadDriver(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Head driver role required'});
      return true;
    }

    if (path == '/api/v1/head-driver/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview());
      return true;
    }
    if (path == '/api/v1/head-driver/vehicles' && method == 'GET') {
      final items = await service.listVehicles();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/maintenance' && method == 'GET') {
      final items = await service.listMaintenance();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/maintenance' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createMaintenance(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/drivers' && method == 'GET') {
      final items = await service.listDrivers();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/drivers/assign' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final result = await service.assignDriver(data);
        writeJson(request.response, HttpStatus.ok, result.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/head-driver/routes' && method == 'GET') {
      final items = await service.listRoutes();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/routes' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveRoute(data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/students' && method == 'GET') {
      final items = await service.listStudentAssignments();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/students' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.assignStudent(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/trips' && method == 'GET') {
      final items = await service.listTrips();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/trips' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveTrip(data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/fuel' && method == 'GET') {
      final items = await service.listFuel();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/fuel' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveFuel(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/incidents' && method == 'GET') {
      final items = await service.listIncidents();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/incidents' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveIncident(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-driver/compliance' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.complianceStatus());
      return true;
    }
    if (path == '/api/v1/head-driver/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
      return true;
    }
    if (path == '/api/v1/head-driver/notices' && method == 'GET') {
      final items = await service.listNotices();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-driver/notices' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendNotice(data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
      return true;
    }

    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
