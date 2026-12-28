import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/school_doctor_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class SchoolDoctorRoutes {
  SchoolDoctorRoutes({required this.service, required this.rbac, required this.resolveTenant, required this.writeJson});
  final SchoolDoctorService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/school-doctor')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) { writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'}); return true; }
    if (!rbac.canAccessSchoolDoctor(tenant.activeRole)) { writeJson(request.response, HttpStatus.forbidden, {'error': 'School doctor role required'}); return true; }

    if (path == '/api/v1/school-doctor/dashboard' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.dashboardOverview()); return true; }
    if (path == '/api/v1/school-doctor/profiles' && method == 'GET') { final items = await service.listProfiles(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    final profileMatch = RegExp(r'^/api/v1/school-doctor/profiles/([^/]+)$').firstMatch(path);
    if (profileMatch != null && method == 'GET') { writeJson(request.response, HttpStatus.ok, (await service.getProfile(profileMatch.group(1)!))?.toJson() ?? {}); return true; }
    if (path == '/api/v1/school-doctor/visits' && method == 'GET') { final items = await service.listVisits(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/visits/review' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.reviewVisit(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-doctor/sick-bay' && method == 'GET') { final items = await service.listSickBay(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/sick-bay' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.updateSickBay(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-doctor/medication/inventory' && method == 'GET') { final items = await service.listMedicationInventory(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/medication/administration' && method == 'GET') { final items = await service.listMedicationAdmin(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/emergencies' && method == 'GET') { final items = await service.listEmergencies(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/referrals' && method == 'GET') { final items = await service.listReferrals(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/referrals/approve' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.approveReferral(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-doctor/medical-leave' && method == 'GET') { final items = await service.listMedicalLeave(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/medical-leave/approve' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.approveMedicalLeave(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-doctor/screenings' && method == 'GET') { final items = await service.listScreenings(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/screenings' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.recordScreening(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-doctor/chronic-conditions' && method == 'GET') { final items = await service.listChronicConditions(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/sports-clearance' && method == 'GET') { final items = await service.listSportsClearance(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/sports-clearance/approve' && method == 'POST') { try { writeJson(request.response, HttpStatus.ok, (await service.approveSportsClearance(await _readBody(request))).toJson()); } on StateError catch (e) { writeJson(request.response, HttpStatus.badRequest, {'error': e.message}); } return true; }
    if (path == '/api/v1/school-doctor/communications' && method == 'GET') { final items = await service.listCommunications(); writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()}); return true; }
    if (path == '/api/v1/school-doctor/communications' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.sendCommunication(await _readBody(request))).toJson()); return true; }
    if (path == '/api/v1/school-doctor/reports' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.reports()); return true; }
    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
