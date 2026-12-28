import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';


class StudentLeaveRoutes {
  StudentLeaveRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final StudentLeaveService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  
  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/student-leave')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    if (path == '/api/v1/student-leave/dashboard-counts' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardCounts(tenant.activeRole));
      return true;
    }

    if (path == '/api/v1/student-leave' && method == 'POST') {
      if (tenant.activeRole != ErpRole.parent) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Only parents can create leave requests'});
        return true;
      }
      try {
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.createLeave(
              tenant.userId,
              data,
              schoolId: tenant.activeSchoolId,
            ));
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path == '/api/v1/student-leave/reports' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.reports(
          schoolId: tenant.activeSchoolId,
          reportType: request.uri.queryParameters['type'],
        ),
      );
      return true;
    }

    if (path == '/api/v1/student-leave/gate-passes' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listGatePasses(
            schoolId: tenant.activeSchoolId,
            status: request.uri.queryParameters['status'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/student-leave' && method == 'GET') {
      final schoolId = tenant.activeSchoolId;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listForSchool(
            schoolId,
            status: request.uri.queryParameters['status'],
            leaveMode: request.uri.queryParameters['leaveMode'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/student-leave/pending' && method == 'GET') {
      if (!rbac.canReviewWorkflow(tenant.activeRole) && tenant.activeRole != ErpRole.parent) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Not authorized'});
        return true;
      }
      if (tenant.activeRole == ErpRole.parent) {
        writeJson(request.response, HttpStatus.ok, {
          'items': await service.listForParent(tenant.userId, schoolId: tenant.activeSchoolId),
        });
        return true;
      }
      writeJson(request.response, HttpStatus.ok, {
        'items': await service.listPendingForRole(tenant.activeRole, schoolId: tenant.activeSchoolId),
      });
      return true;
    }

    final idMatch = RegExp(r'^/api/v1/student-leave/([^/]+)(/.*)?$').firstMatch(path);
    if (idMatch != null) {
      final leaveId = idMatch.group(1)!;
      final sub = idMatch.group(2) ?? '';

      if (sub.isEmpty && method == 'GET') {
        try {
          writeJson(request.response, HttpStatus.ok, await service.getLeave(leaveId));
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.notFound, {'error': e.message});
        }
        return true;
      }

      if (sub == '/review' && method == 'POST') {
        if (!rbac.canReviewWorkflow(tenant.activeRole) && tenant.activeRole != ErpRole.headmaster) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Not authorized to review leave'});
          return true;
        }
        final data = await _readBody(request);
        final result = await service.reviewLeave(
          leaveId: leaveId,
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole,
          actionType: data['actionType'] as String? ?? 'REVIEW',
          notes: data['notes'] as String?,
        );
        writeJson(request.response, HttpStatus.ok, result);
        return true;
      }

      if (sub == '/medical-review' && method == 'POST') {
        if (tenant.activeRole != ErpRole.schoolDoctor && tenant.activeRole != ErpRole.schoolNurse) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Doctor role required'});
          return true;
        }
        try {
          final data = await _readBody(request);
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.submitMedicalReview(
              leaveId: leaveId,
              doctorUserId: tenant.userId,
              body: data,
            ),
          );
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }

      if (sub == '/gate-pass/export' && method == 'GET') {
        try {
          writeJson(request.response, HttpStatus.ok, await service.exportGatePass(leaveId));
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }

      if (sub == '/gate-exit' && method == 'POST') {
        try {
          final data = await _readBody(request);
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.recordGateExit(
              leaveId: leaveId,
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole,
              guardianVerified: data['guardianVerified'] as String?,
            ),
          );
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }

      if (sub == '/close' && method == 'POST') {
        try {
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.closeDayScholarLeave(
              leaveId: leaveId,
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole,
            ),
          );
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }

      if (sub == '/return' && method == 'POST') {
        try {
          writeJson(request.response, HttpStatus.ok, await service.recordReturn(
                leaveId: leaveId,
                actorRole: tenant.activeRole,
                actorUserId: tenant.userId,
              ));
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
