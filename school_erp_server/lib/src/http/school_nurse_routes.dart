import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/school_nurse_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class SchoolNurseRoutes {
  SchoolNurseRoutes({required this.service, required this.rbac, required this.resolveTenant, required this.writeJson});
  final SchoolNurseService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/school-nurse')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) { writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'}); return true; }
    if (!rbac.canAccessSchoolNurse(tenant.activeRole)) { writeJson(request.response, HttpStatus.forbidden, {'error': 'School nurse role required'}); return true; }

    if (path == '/api/v1/school-nurse/dashboard' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.dashboardOverview()); return true; }
    if (path == '/api/v1/school-nurse/profiles' && method == 'GET') { final items = await service.listProfiles(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    final profileMatch = RegExp(r'^/api/v1/school-nurse/profiles/([^/]+)$').firstMatch(path);
    if (profileMatch != null && method == 'GET') { writeJson(request.response, HttpStatus.ok, (await service.getProfile(profileMatch.group(1)!))?.toJson() ?? {}); return true; }
    if (path == '/api/v1/school-nurse/visits' && method == 'GET') { final items = await service.listVisits(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/visits' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.registerVisit(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/visits/close' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.closeMinorCase(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-nurse/sick-bay' && method == 'GET') { final items = await service.listSickBay(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/sick-bay' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.admitSickBay(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/medication/inventory' && method == 'GET') { final items = await service.listMedicationInventory(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/medication/administration' && method == 'GET') { final items = await service.listMedicationAdmin(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/medication/administration' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.administerMedication(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/chronic-conditions' && method == 'GET') { final items = await service.listChronicConditions(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/referrals' && method == 'GET') { final items = await service.listReferrals(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/referrals' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.draftReferral(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/medical-leave' && method == 'GET') { final items = await service.listMedicalLeave(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/medical-leave' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.draftMedicalLeave(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/emergencies' && method == 'GET') { final items = await service.listEmergencies(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/emergencies' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.recordEmergency(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/communications' && method == 'GET') { final items = await service.listCommunications(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-nurse/communications' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.notifyParent(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-nurse/daily-log' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.dailyLog()); return true; }
    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
