import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/campus_repository.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_context_service.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

class SchoolContextRoutes {
  SchoolContextRoutes({
    required this.contextService,
    required this.runtimeService,
    required this.setupService,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    this.campusRepository,
  });

  final SchoolContextService contextService;
  final SchoolRuntimeService runtimeService;
  final SchoolSetupService setupService;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final CampusRepository? campusRepository;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/schools/')) return false;

    final method = request.method.toUpperCase();

    if (path == '/api/v1/schools/context' && method == 'GET') {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      try {
        final ctx = await contextService.getContext(tenant.activeSchoolId);
        writeJson(request.response, HttpStatus.ok, ctx.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    final campusesMatch = RegExp(r'^/api/v1/schools/([^/]+)/campuses$').firstMatch(path);
    if (campusesMatch != null && method == 'GET') {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = campusesMatch.group(1)!;
      if (!_canViewSchool(tenant, schoolId)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Forbidden'});
        return true;
      }
      final repo = campusRepository;
      final items = repo == null
          ? [
              {'id': 'main', 'schoolId': schoolId, 'name': 'Main Campus', 'isMain': true},
            ]
          : await repo.listForSchool(schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    final profileMatch = RegExp(r'^/api/v1/schools/([^/]+)/profile$').firstMatch(path);
    if (profileMatch != null && method == 'PUT') {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = profileMatch.group(1)!;
      if (!_canManageSchool(tenant, schoolId)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'School settings access required'});
        return true;
      }
      try {
        final body = Map<String, dynamic>.from(await _body(request));
        body.remove('isActive');
        body.remove('structureType');
        final config = await setupService.updateSchool(schoolId, body);
        writeJson(request.response, HttpStatus.ok, config.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    final structureMatch = RegExp(r'^/api/v1/schools/([^/]+)/structure$').firstMatch(path);
    if (structureMatch != null) {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = structureMatch.group(1)!;
      if (!_canViewSchool(tenant, schoolId)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Forbidden'});
        return true;
      }

      if (method == 'GET') {
        try {
          final data = await contextService.getSchoolStructure(schoolId);
          writeJson(request.response, HttpStatus.ok, data ?? {});
        } catch (e) {
          writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
        }
        return true;
      }

      if (method == 'PUT') {
        if (!_canManageSchool(tenant, schoolId)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'School settings access required'});
          return true;
        }
        try {
          final updated = await setupService.updateSchoolStructure(schoolId, await _body(request));
          final config = await runtimeService.getRuntimeConfig(schoolId);
          writeJson(
            request.response,
            HttpStatus.ok,
            {
              'structure': updated.toJson(),
              ...config.toJson(),
            },
          );
        } catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
        }
        return true;
      }
    }

    final levelsMatch = RegExp(r'^/api/v1/schools/([^/]+)/levels$').firstMatch(path);
    if (levelsMatch != null && method == 'GET') {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = levelsMatch.group(1)!;
      if (!_canViewSchool(tenant, schoolId)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Forbidden'});
        return true;
      }
      try {
        final items = await contextService.getEnabledLevels(schoolId);
        writeJson(request.response, HttpStatus.ok, {'items': items});
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    final modulesMatch = RegExp(r'^/api/v1/schools/([^/]+)/enabled-modules$').firstMatch(path);
    if (modulesMatch != null && method == 'GET') {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = modulesMatch.group(1)!;
      if (!_canViewSchool(tenant, schoolId)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Forbidden'});
        return true;
      }
      try {
        final items = await contextService.getEnabledModules(schoolId);
        writeJson(request.response, HttpStatus.ok, {'items': items});
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    return false;
  }

  bool _canViewSchool(TenantContext tenant, String schoolId) {
    if (tenant.activeRole == ErpRole.superAdmin) return true;
    return tenant.activeSchoolId == schoolId && rbac.canViewSchoolRuntimeConfig(tenant.activeRole);
  }

  bool _canManageSchool(TenantContext tenant, String schoolId) {
    if (tenant.activeSchoolId.isNotEmpty && tenant.activeSchoolId != schoolId) return false;
    return rbac.canManageSchoolSettings(tenant.activeRole);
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
