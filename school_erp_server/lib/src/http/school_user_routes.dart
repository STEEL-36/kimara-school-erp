import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

class SchoolUserRoutes {
  SchoolUserRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SchoolUserManagementService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/school/users') &&
        !path.startsWith('/api/v1/school/employees/') &&
        !path.startsWith('/api/v1/school/administration/')) {
      return false;
    }

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!_canManageSchoolUsers(tenant)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'School administrator access required'});
      return true;
    }

    final schoolId = tenant.activeSchoolId;
    if (schoolId.isEmpty) {
      writeJson(request.response, HttpStatus.badRequest, {'error': 'Active school context required'});
      return true;
    }

    if (path == '/api/v1/school/users' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.listSchoolUsers(schoolId)});
      return true;
    }

    if (path == '/api/v1/school/users/roles' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': SchoolUserManagementService.assignableRoles
              .map((r) => {'code': r.$1, 'label': r.$2})
              .toList(),
        },
      );
      return true;
    }

    if (path == '/api/v1/school/users/extra-access-options' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, service.extraAccessOptions());
      return true;
    }

    if (path == '/api/v1/school/administration/overview' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.administrationOverview(schoolId));
      return true;
    }

    if (path == '/api/v1/school/users' && method == 'POST') {
      try {
        final created = await service.createStaffUser(schoolId, await _body(request));
        writeJson(request.response, HttpStatus.created, created);
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (path == '/api/v1/school/employees/pending-profiles' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.listEmployeesPendingProfile(schoolId)});
      return true;
    }

    final userMatch = RegExp(r'^/api/v1/school/users/([^/]+)$').firstMatch(path);
    if (userMatch != null && method == 'GET') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.getSchoolUser(schoolId, userMatch.group(1)!),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (userMatch != null && method == 'DELETE') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.deleteSchoolStaffAccount(
            schoolId,
            userMatch.group(1)!,
            actorUserId: tenant.userId,
          ),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (userMatch != null && method == 'PATCH') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.updateSchoolStaffAccount(
            schoolId,
            userMatch.group(1)!,
            await _body(request),
          ),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    final accessMatch = RegExp(r'^/api/v1/school/users/([^/]+)/access$').firstMatch(path);
    if (accessMatch != null && method == 'PATCH') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.updateUserAccess(schoolId, accessMatch.group(1)!, await _body(request)),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    final assignMatch = RegExp(r'^/api/v1/school/employees/([^/]+)/assign-profile$').firstMatch(path);
    if (assignMatch != null && method == 'POST') {
      try {
        final result = await service.assignEmployeeProfile(
          schoolId,
          assignMatch.group(1)!,
          await _body(request),
        );
        writeJson(request.response, HttpStatus.ok, result);
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  bool _canManageSchoolUsers(TenantContext tenant) {
    if (tenant.user.roleCodes.contains(ErpRole.superAdmin.name)) return true;
    if (tenant.roles.any(rbac.canManageSchoolStaffAccounts)) return true;
    return rbac.canManageSchoolStaffAccounts(tenant.activeRole);
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }
}

String _errorMessage(Object error) {
  if (error is ArgumentError) return error.message ?? error.toString();
  final text = error.toString();
  if (text.startsWith('Invalid argument(s): ')) return text.substring('Invalid argument(s): '.length);
  if (text.startsWith('StateError: ')) return text.substring('StateError: '.length);
  return text;
}
