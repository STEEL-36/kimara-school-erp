import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/models/single_school_mode.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_admin_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_analytics_service.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';


class SystemOwnerRoutes {
  SystemOwnerRoutes({
    required this.setupService,
    required this.runtimeService,
    required this.whiteLabelService,
    required this.schoolAdminProvisioning,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SchoolSetupService setupService;
  final SchoolRuntimeService runtimeService;
  final WhiteLabelService whiteLabelService;
  final SchoolAdminProvisioningService schoolAdminProvisioning;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  SchoolAnalyticsService? _analytics;

  void bindAnalytics(SchoolAnalyticsService analytics) => _analytics = analytics;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/system')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canManagePlatformSchools(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'System owner access required'});
      return true;
    }

    if (path == '/api/v1/system/structure-types' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': setupService.listStructureTypes()});
      return true;
    }

    if (path == '/api/v1/system/structure-preview' && method == 'GET') {
      final type = SchoolStructureType.fromCode(request.uri.queryParameters['structureType']);
      if (type == null) {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'structureType query param required'});
        return true;
      }
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        setupService.previewSetup(
          type: type,
          boardingEnabled: q['boardingEnabled'] == 'true',
          transportEnabled: q['transportEnabled'] == 'true',
          healthEnabled: q['healthEnabled'] != 'false',
          disciplineEnabled: q['disciplineEnabled'] != 'false',
          libraryEnabled: q['libraryEnabled'] == 'true',
          securityEnabled: q['securityEnabled'] == 'true',
        ),
      );
      return true;
    }

    if (path == '/api/v1/system/analytics' && method == 'GET') {
      final schools = SingleSchoolMode.enabled
          ? [SingleSchoolMode.institutionJson()]
          : await whiteLabelService.listPlatformSchools();
      final analytics = _analytics;
      if (analytics == null) {
        writeJson(request.response, HttpStatus.ok, {
          'platformSummary': {'totalSchools': schools.length},
          'schoolBreakdown': schools,
        });
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await analytics.platformAnalyticsOverview(schools));
      return true;
    }

    if (path == '/api/v1/system/schools' && method == 'GET') {
      if (SingleSchoolMode.enabled) {
        writeJson(request.response, HttpStatus.ok, {'items': [SingleSchoolMode.institutionJson()]});
        return true;
      }
      final items = await whiteLabelService.listPlatformSchools();
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    if (path == '/api/v1/system/schools' && method == 'POST') {
      if (SingleSchoolMode.enabled) {
        writeJson(request.response, HttpStatus.forbidden, {
          'error': 'Single institution mode — creating additional schools is disabled',
        });
        return true;
      }
      try {
        final created = await setupService.onboardSchool(await _body(request));
        writeJson(request.response, HttpStatus.created, created.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final schoolMatch = RegExp(r'^/api/v1/system/schools/([^/]+)$').firstMatch(path);
    if (schoolMatch != null && method == 'GET') {
      try {
        final config = await runtimeService.getRuntimeConfig(schoolMatch.group(1)!);
        writeJson(request.response, HttpStatus.ok, config.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    if (schoolMatch != null && method == 'PUT') {
      try {
        final updated = await setupService.updateSchool(schoolMatch.group(1)!, await _body(request));
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
      }
      return true;
    }

    if (schoolMatch != null && method == 'DELETE') {
      if (SingleSchoolMode.enabled) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Single institution mode'});
        return true;
      }
      try {
        final force = request.uri.queryParameters['force'] == 'true';
        await setupService.deleteSchool(schoolMatch.group(1)!, force: force);
        writeJson(request.response, HttpStatus.ok, {'status': 'deleted'});
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final suspendMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/suspend$').firstMatch(path);
    if (suspendMatch != null && method == 'POST') {
      try {
        final updated = await setupService.setSchoolStatus(suspendMatch.group(1)!, isActive: false);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final activateMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/activate$').firstMatch(path);
    if (activateMatch != null && method == 'POST') {
      try {
        final updated = await setupService.setSchoolStatus(activateMatch.group(1)!, isActive: true);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final classesMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/classes$').firstMatch(path);
    if (classesMatch != null && method == 'GET') {
      try {
        final config = await runtimeService.getRuntimeConfig(classesMatch.group(1)!);
        writeJson(request.response, HttpStatus.ok, {'items': config.classes.map((e) => e.toJson()).toList()});
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    final modulesMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/modules$').firstMatch(path);
    if (modulesMatch != null && method == 'GET') {
      try {
        final config = await runtimeService.getRuntimeConfig(modulesMatch.group(1)!);
        writeJson(request.response, HttpStatus.ok, {'items': config.modules.map((e) => e.toJson()).toList()});
      } catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
      }
      return true;
    }

    final structureMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/structure$').firstMatch(path);
    if (structureMatch != null && method == 'PUT') {
      try {
        final updated = await setupService.updateSchoolStructure(
          structureMatch.group(1)!,
          await _body(request),
        );
        final config = await runtimeService.getRuntimeConfig(structureMatch.group(1)!);
        writeJson(
          request.response,
          HttpStatus.ok,
          {
            'structure': updated.toJson(),
            ...config.toJson(),
          },
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
      }
      return true;
    }

    final adminMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/administrator$').firstMatch(path);
    if (adminMatch != null && method == 'GET') {
      try {
        final admin = await schoolAdminProvisioning.getSchoolAdministrator(adminMatch.group(1)!);
        if (admin == null) {
          writeJson(request.response, HttpStatus.notFound, {'error': 'No school administrator linked to this school'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, admin);
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    if (adminMatch != null && method == 'POST') {
      try {
        final body = await _body(request);
        final result = await schoolAdminProvisioning.provision(
          schoolId: adminMatch.group(1)!,
          email: body['email'] as String? ?? '',
          fullName: body['adminFullName'] as String? ?? body['fullName'] as String? ?? '',
          temporaryPassword: body['temporaryPassword'] as String? ?? body['adminTemporaryPassword'] as String?,
        );
        writeJson(request.response, HttpStatus.created, result);
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final resetAdminMatch =
        RegExp(r'^/api/v1/system/schools/([^/]+)/administrator/reset-password$').firstMatch(path);
    if (resetAdminMatch != null && method == 'POST') {
      try {
        final body = await _body(request);
        final result = await schoolAdminProvisioning.resetSchoolAdministratorPassword(
          resetAdminMatch.group(1)!,
          temporaryPassword: body['temporaryPassword'] as String?,
        );
        writeJson(request.response, HttpStatus.ok, result);
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': clientErrorMessage(e)});
      }
      return true;
    }

    final moduleToggleMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/modules/([^/]+)$').firstMatch(path);
    if (moduleToggleMatch != null && method == 'PUT') {
      try {
        final body = await _body(request);
        final updated = await setupService.setModuleEnabled(
          schoolId: moduleToggleMatch.group(1)!,
          moduleCode: moduleToggleMatch.group(2)!,
          enabled: body['enabled'] as bool? ?? true,
        );
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
      }
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }
}

String clientErrorMessage(Object error) {
  if (error is ArgumentError) {
    final message = error.message;
    if (message != null && message.isNotEmpty) return message;
  }
  final text = error.toString();
  const prefixes = ['Invalid argument(s): ', 'ArgumentError: ', 'StateError: '];
  for (final prefix in prefixes) {
    if (text.startsWith(prefix)) return text.substring(prefix.length);
  }
  return text;
}

class SchoolRuntimeRoutes {
  SchoolRuntimeRoutes({
    required this.runtimeService,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SchoolRuntimeService runtimeService;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  
  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (path != '/api/v1/schools/runtime-config') return false;
    if (request.method.toUpperCase() != 'GET') return false;

    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    try {
      final config = await runtimeService.getRuntimeConfig(tenant.activeSchoolId);
      writeJson(request.response, HttpStatus.ok, config.toJson());
    } catch (e) {
      writeJson(request.response, HttpStatus.notFound, {'error': e.toString()});
    }
    return true;
  }
}
