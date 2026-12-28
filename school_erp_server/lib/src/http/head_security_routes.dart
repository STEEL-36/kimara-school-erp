import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/head_security_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class HeadSecurityRoutes {
  HeadSecurityRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final HeadSecurityService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/head-security')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessHeadSecurity(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Head of security role required'});
      return true;
    }

    if (path == '/api/v1/head-security/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview());
      return true;
    }
    if (path == '/api/v1/head-security/staff' && method == 'GET') {
      final items = await service.listStaff();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/staff' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.assignStaff(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/rosters' && method == 'GET') {
      final items = await service.listRosters();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/rosters' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createRoster(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/access-logs' && method == 'GET') {
      final items = await service.listAccessLogs();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/access-logs' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordAccessLog(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/visitors' && method == 'GET') {
      final items = await service.listVisitors();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/visitors' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.registerVisitor(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/visitors/approve' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.approveVisitor(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/visitors/exit' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.exitVisitor(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/vehicles' && method == 'GET') {
      final items = await service.listVehicles();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/vehicles' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordVehicle(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/incidents' && method == 'GET') {
      final items = await service.listIncidents();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/incidents' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createIncident(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/incidents/status' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.updateIncidentStatus(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/incidents/investigation-notes' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.addInvestigationNote(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/emergencies' && method == 'GET') {
      final items = await service.listEmergencies();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/emergencies' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordEmergency(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/drills' && method == 'GET') {
      final items = await service.listDrills();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/drills' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordDrill(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/cctv' && method == 'GET') {
      final items = await service.listCctv();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/patrols' && method == 'GET') {
      final items = await service.listPatrols();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/patrols' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordPatrol(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/lost-found' && method == 'GET') {
      final items = await service.listLostFound();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/lost-found' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordLostFound(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/equipment' && method == 'GET') {
      final items = await service.listEquipment();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/communications' && method == 'GET') {
      final items = await service.listCommunications();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-security/communications' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.sendCommunication(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-security/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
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
