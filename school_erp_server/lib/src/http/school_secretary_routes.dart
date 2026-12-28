import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/school_secretary_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class SchoolSecretaryRoutes {
  SchoolSecretaryRoutes({required this.service, required this.rbac, required this.resolveTenant, required this.writeJson});
  final SchoolSecretaryService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/school-secretary')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) { writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'}); return true; }
    if (!rbac.canAccessSchoolSecretary(tenant.activeRole)) { writeJson(request.response, HttpStatus.forbidden, {'error': 'School secretary role required'}); return true; }

    Future<void> items(Future<List<dynamic>> f) async => writeJson(request.response, HttpStatus.ok, {'items': (await f).map((e) => (e as dynamic).toJson()).toList()});

    if (path == '/api/v1/school-secretary/dashboard' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.dashboardOverview()); return true; }
    if (path == '/api/v1/school-secretary/students' && method == 'GET') { await items(service.listStudents()); return true; }
    if (path == '/api/v1/school-secretary/students/contact' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.updateStudentContact(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/staff' && method == 'GET') { await items(service.listStaff()); return true; }
    if (path == '/api/v1/school-secretary/correspondence' && method == 'GET') { await items(service.listCorrespondence()); return true; }
    if (path == '/api/v1/school-secretary/correspondence' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.recordCorrespondence(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/meetings' && method == 'GET') { await items(service.listMeetings()); return true; }
    if (path == '/api/v1/school-secretary/meetings' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.scheduleMeeting(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/visitors' && method == 'GET') { await items(service.listVisitors()); return true; }
    if (path == '/api/v1/school-secretary/visitors' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.registerVisitor(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/visitors/exit' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.exitVisitor(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/documents' && method == 'GET') { await items(service.listDocuments()); return true; }
    if (path == '/api/v1/school-secretary/documents' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.uploadDocument(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/certificates' && method == 'GET') { await items(service.listCertificates()); return true; }
    if (path == '/api/v1/school-secretary/certificates' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.createCertificate(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/certificates/submit' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.submitCertificateForApproval(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/transfers' && method == 'GET') { await items(service.listTransfers()); return true; }
    if (path == '/api/v1/school-secretary/transfers' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.processTransfer(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/communications' && method == 'GET') { await items(service.listCommunications()); return true; }
    if (path == '/api/v1/school-secretary/communications' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.sendCommunication(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/admissions' && method == 'GET') { await items(service.listAdmissions()); return true; }
    if (path == '/api/v1/school-secretary/admissions' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.updateAdmission(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/school-secretary/reports' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.reports()); return true; }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final body = await request.toList();
    if (body.isEmpty) return {};
    return jsonDecode(utf8.decode(body.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
