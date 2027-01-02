import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/services/headmaster_student_adapter.dart';
import 'package:school_erp_server/src/services/headmaster_support_service.dart';
import 'package:school_erp_server/src/services/headmaster_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

typedef AuditRecorder = Future<void> Function({
  required String actorUserId,
  required String actorRole,
  required String action,
  required String resourceType,
  String? resourceId,
  String? schoolId,
  Map<String, dynamic>? beforeData,
  Map<String, dynamic>? afterData,
  Map<String, dynamic>? metadata,
});

class HeadmasterRoutes {
  HeadmasterRoutes({
    required this.service,
    required this.supportService,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    required this.auditRecorder,
  });

  final HeadmasterService service;
  final HeadmasterSupportService supportService;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final AuditRecorder auditRecorder;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/headmaster')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessHeadmaster(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Headmaster role required'});
      return true;
    }

    final actor = _actor(tenant);

    if (path == '/api/v1/headmaster/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/statistics' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.schoolStatistics(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/support/staff' && method == 'GET') {
      final role = request.uri.queryParameters['role']?.trim() ?? '';
      if (role.isEmpty) {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'role query parameter is required'});
        return true;
      }
      if (role == 'parent') {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'Parent accounts are not available for support'});
        return true;
      }
      final items = await supportService.listStaffForRole(
        schoolId: tenant.activeSchoolId,
        roleCode: role,
        academicUnit: listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }
    if (path == '/api/v1/headmaster/admissions' && method == 'GET') {
      final items = await service.listAdmissions(tenant.activeSchoolId);
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': items
              .map((e) => admissionApplicationJson(e, studentId: e.id.startsWith('st-') ? e.id : null))
              .toList(),
        },
      );
      return true;
    }
    if (path == '/api/v1/headmaster/admissions/register' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final result = await service.registerStudent(await _body(request), actor: actor);
      await _audit(tenant, 'HEADMASTER_ADMISSION_REGISTER', 'admission', result['id']?.toString() ?? '', after: result, path: path);
      writeJson(request.response, HttpStatus.created, result);
      return true;
    }
    if (path == '/api/v1/headmaster/admissions/review' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final updated = await service.reviewAdmission(await _body(request), actor: actor);
      await _audit(tenant, 'HEADMASTER_ADMISSION_REVIEW', 'admission', updated.id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/headmaster/students' && method == 'GET') {
      final q = request.uri.queryParameters;
      final items = await service.listStudents(
        schoolId: tenant.activeSchoolId,
        className: q['class'],
        stream: q['stream'],
        status: q['status'],
        academicUnit: listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/headmaster/students/action' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final updated = await service.studentAction(await _body(request), actor: actor);
      await _audit(tenant, 'HEADMASTER_STUDENT_ACTION', 'student', updated.id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/headmaster/academics' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.academicsOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/staff' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.staffOverview(
          tenant.activeSchoolId,
          academicUnit: listFilterAcademicUnit(tenant),
        ),
      );
      return true;
    }
    if (path == '/api/v1/headmaster/discipline' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.disciplineOverview(tenant.activeSchoolId));
      return true;
    }
    final expDecideMatch = RegExp(r'^/api/v1/headmaster/discipline/expulsions/([^/]+)/decide$').firstMatch(path);
    if (expDecideMatch != null && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final data = await _body(request);
      try {
        final updated = await service.decideExpulsion(
          tenant.activeSchoolId,
          expulsionId: expDecideMatch.group(1)!,
          approve: data['approve'] == true,
          actor: actor,
          notes: data['notes']?.toString(),
        );
        await _audit(
          tenant,
          data['approve'] == true ? 'HEADMASTER_EXPULSION_APPROVE' : 'HEADMASTER_EXPULSION_REJECT',
          'discipline_expulsion',
          expDecideMatch.group(1)!,
          after: updated,
          path: path,
        );
        writeJson(request.response, HttpStatus.ok, updated);
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/headmaster/communications' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final result = await service.sendCommunication(await _body(request), actor: actor);
      await _audit(tenant, 'HEADMASTER_COMMUNICATION_SEND', 'communication', '', after: result, path: path);
      writeJson(request.response, HttpStatus.created, result);
      return true;
    }
    if (path == '/api/v1/headmaster/hostel' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.hostelOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/security' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.securityOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/health' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.healthOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/transport' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.transportOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/kitchen' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.kitchenOverview(tenant.activeSchoolId));
      return true;
    }
    if (path == '/api/v1/headmaster/approvals' && method == 'GET') {
      final items = await service.listApprovals();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/headmaster/approvals/decide' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      final updated = await service.decideApproval(await _body(request), actor: actor);
      await _audit(tenant, 'HEADMASTER_APPROVAL_DECIDE', 'headmaster_approval', updated.id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/headmaster/report-cards/pending' && method == 'GET') {
      final items = await service.listPendingReportCards();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/headmaster/report-cards/approve-all' && method == 'POST') {
      if (!_requireManageHeadmaster(request, tenant)) return true;
      try {
        final data = await _body(request);
        final items = await service.approveAllPendingReportCards(
          className: data['className'] as String?,
          term: data['term'] as String?,
          actor: actor,
        );
        await _audit(
          tenant,
          'REPORT_CARD_APPROVE_ALL',
          'report_card',
          '',
          after: {'count': items.length},
          path: path,
        );
        writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/headmaster/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
      return true;
    }
    if (path == '/api/v1/headmaster/reports/export' && method == 'GET') {
      final reportType = request.uri.queryParameters['type'] ?? 'enrollment';
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportReport(schoolId: tenant.activeSchoolId, reportType: reportType, format: format),
      );
      return true;
    }
    if (path == '/api/v1/headmaster/audit-logs' && method == 'GET') {
      final items = await service.listAuditLogs();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  bool _requireManageHeadmaster(HttpRequest request, TenantContext tenant) {
    if (rbac.canManageHeadmaster(tenant.activeRole)) return true;
    writeJson(request.response, HttpStatus.forbidden, {'error': 'Headmaster write access required'});
    return false;
  }

  HeadmasterActor _actor(TenantContext tenant) => HeadmasterActor(
        userId: tenant.userId,
        displayName: tenant.user.fullName.isNotEmpty ? tenant.user.fullName : tenant.user.email,
      );

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final body = await request.toList();
    if (body.isEmpty) return {};
    return jsonDecode(utf8.decode(body.expand((e) => e).toList())) as Map<String, dynamic>;
  }

  Future<void> _audit(
    TenantContext tenant,
    String action,
    String resourceType,
    String resourceId, {
    Map<String, dynamic>? after,
    String? path,
  }) =>
      auditRecorder(
        actorUserId: tenant.userId,
        actorRole: tenant.activeRole.name,
        action: action,
        resourceType: resourceType,
        resourceId: resourceId.isEmpty ? null : resourceId,
        schoolId: tenant.activeSchoolId,
        afterData: after,
        metadata: path == null ? null : {'path': path},
      );
}
