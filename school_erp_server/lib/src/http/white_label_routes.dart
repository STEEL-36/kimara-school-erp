import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';


/// Public tenant resolution + branding, and system-owner white-label management.
class WhiteLabelRoutes {
  WhiteLabelRoutes({
    required this.whiteLabelService,
    required this.tenantResolution,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final WhiteLabelService whiteLabelService;
  final TenantResolutionService tenantResolution;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();

    if (path == '/api/v1/tenant/resolve' && method == 'GET') {
      final host = request.uri.queryParameters['host'] ??
          request.headers.value('x-forwarded-host') ??
          request.headers.value('host') ??
          '';
      final resolved = await tenantResolution.resolveByHostname(host);
      if (resolved == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'No school mapped to host'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, resolved);
      return true;
    }

    if (path == '/api/v1/tenant/branding' && method == 'GET') {
      final schoolId = request.uri.queryParameters['schoolId'] ??
          request.headers.value('x-school-id') ??
          '';
      if (schoolId.isEmpty) {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'schoolId required'});
        return true;
      }
      final config = await whiteLabelService.getConfiguration(schoolId);
      writeJson(request.response, HttpStatus.ok, config.toJson());
      return true;
    }

    if (!path.startsWith('/api/v1/system/schools/')) return false;

    final brandingMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/branding$').firstMatch(path);
    final themeMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/theme$').firstMatch(path);
    final deploymentMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/deployment$').firstMatch(path);
    final upgradeMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/deployment/upgrade$').firstMatch(path);
    final whiteLabelMatch = RegExp(r'^/api/v1/system/schools/([^/]+)/white-label$').firstMatch(path);

    if (brandingMatch == null &&
        themeMatch == null &&
        deploymentMatch == null &&
        upgradeMatch == null &&
        whiteLabelMatch == null) {
      return false;
    }

    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canManagePlatformSchools(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'System owner access required'});
      return true;
    }

    final schoolId = (brandingMatch ?? themeMatch ?? deploymentMatch ?? upgradeMatch ?? whiteLabelMatch)!
        .group(1)!;

    try {
      if (whiteLabelMatch != null && method == 'GET') {
        final config = await whiteLabelService.getConfiguration(schoolId);
        writeJson(request.response, HttpStatus.ok, config.toJson());
        return true;
      }

      if (brandingMatch != null && method == 'PUT') {
        final branding = await whiteLabelService.saveBranding(schoolId, await _body(request));
        writeJson(request.response, HttpStatus.ok, branding.toJson());
        return true;
      }

      if (themeMatch != null && method == 'PUT') {
        final theme = await whiteLabelService.saveTheme(schoolId, await _body(request));
        writeJson(request.response, HttpStatus.ok, theme.toJson());
        return true;
      }

      if (deploymentMatch != null && method == 'PUT') {
        final deployment = await whiteLabelService.saveDeployment(schoolId, await _body(request));
        writeJson(request.response, HttpStatus.ok, deployment.toJson());
        return true;
      }

      if (upgradeMatch != null && method == 'POST') {
        final deployment = await whiteLabelService.upgradeDeploymentTier(schoolId);
        writeJson(request.response, HttpStatus.ok, deployment.toJson());
        return true;
      }

      writeJson(request.response, HttpStatus.methodNotAllowed, {'error': 'Method not allowed'});
    } catch (e) {
      writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
    }
    return true;
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }
}
