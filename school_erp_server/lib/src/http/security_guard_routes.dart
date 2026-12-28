import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/security_guard_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class SecurityGuardRoutes {
  SecurityGuardRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SecurityGuardService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/security-guard')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessSecurityGuard(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Security guard role required'});
      return true;
    }

    final userId = tenant.userId;

    if (path == '/api/v1/security-guard/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(userId));
      return true;
    }
    if (path == '/api/v1/security-guard/duty' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dutyAssignment(userId));
      return true;
    }
    if (path == '/api/v1/security-guard/rosters' && method == 'GET') {
      final items = await service.listRosters(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/visitors' && method == 'GET') {
      final items = await service.listVisitors(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/visitors' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.registerVisitor(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/visitors/exit' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.exitVisitor(userId, data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/student-exits' && method == 'GET') {
      final items = await service.listStudentExits(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/student-exits' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordStudentExit(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/student-exits/return' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.recordStudentReturn(userId, data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/vehicles' && method == 'GET') {
      final items = await service.listVehicles(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/vehicles' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordVehicleEntry(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/vehicles/exit' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.recordVehicleExit(userId, data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/patrols' && method == 'GET') {
      final items = await service.listPatrols(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/patrols' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordPatrol(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/incidents' && method == 'GET') {
      final items = await service.listIncidents(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/incidents' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.reportIncident(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/emergencies' && method == 'GET') {
      final items = await service.listEmergencies(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/emergencies' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.respondEmergency(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/missing-students' && method == 'GET') {
      final items = await service.missingStudentAlerts(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/lost-found' && method == 'GET') {
      final items = await service.listLostFound(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/lost-found' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordLostFound(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/lost-found/return' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.returnLostFound(userId, data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/equipment' && method == 'GET') {
      final items = await service.listEquipment(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/equipment/report' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.reportEquipmentIssue(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/communications' && method == 'GET') {
      final items = await service.listCommunications(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/security-guard/communications' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.sendAlert(userId, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/security-guard/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.personalReports(userId));
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await request.toList();
    if (body.isEmpty) return {};
    return jsonDecode(utf8.decode(body.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
