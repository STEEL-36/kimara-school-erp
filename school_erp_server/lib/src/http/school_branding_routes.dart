import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

class SchoolBrandingRoutes {
  SchoolBrandingRoutes({
    required this.brandingService,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SchoolBrandingService brandingService;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();

    final logoMatch = RegExp(r'^/api/v1/schools/([^/]+)/branding/logo$').firstMatch(path);
    if (logoMatch != null && method == 'GET') {
      return _serveLogo(request, logoMatch.group(1)!);
    }

    final brandingMatch = RegExp(r'^/api/v1/schools/([^/]+)/branding$').firstMatch(path);
    final logoUploadMatch = RegExp(r'^/api/v1/schools/([^/]+)/branding/logo$').firstMatch(path);
    if (brandingMatch == null && logoUploadMatch == null) return false;

    final schoolId = (brandingMatch ?? logoUploadMatch)!.group(1)!;
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!_canAccess(tenant, schoolId)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'School branding access required'});
      return true;
    }

    try {
      if (brandingMatch != null && method == 'GET') {
        final branding = await brandingService.getBranding(schoolId);
        writeJson(request.response, HttpStatus.ok, branding?.toJson() ?? {});
        return true;
      }

      if (brandingMatch != null && method == 'PUT') {
        final branding = await brandingService.saveBranding(schoolId, await _body(request));
        writeJson(request.response, HttpStatus.ok, branding.toJson());
        return true;
      }

      if (logoUploadMatch != null && method == 'POST') {
        final body = await _body(request);
        final branding = await brandingService.uploadLogo(
          schoolId,
          fileName: body['fileName'] as String? ?? 'logo.png',
          mimeType: body['mimeType'] as String? ?? 'image/png',
          fileContent: body['fileContent'] as String? ?? '',
        );
        writeJson(request.response, HttpStatus.ok, branding.toJson());
        return true;
      }

      if (logoUploadMatch != null && method == 'DELETE') {
        final branding = await brandingService.removeLogo(schoolId);
        writeJson(request.response, HttpStatus.ok, branding.toJson());
        return true;
      }

      writeJson(request.response, HttpStatus.methodNotAllowed, {'error': 'Method not allowed'});
    } catch (e) {
      writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
    }
    return true;
  }

  Future<bool> _serveLogo(HttpRequest request, String schoolId) async {
    try {
      final logo = await brandingService.readLogoBytes(schoolId);
      if (logo == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Logo not found'});
        return true;
      }
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.contentType = ContentType.parse(logo.mimeType);
      request.response.headers.set('Cache-Control', 'public, max-age=3600');
      request.response.add(logo.bytes);
      await request.response.close();
    } catch (e) {
      writeJson(request.response, HttpStatus.internalServerError, {'error': _errorMessage(e)});
    }
    return true;
  }

  bool _canAccess(TenantContext tenant, String schoolId) {
    if (tenant.activeSchoolId.isNotEmpty && tenant.activeSchoolId != schoolId) return false;
    return rbac.canManageSchoolBranding(tenant.activeRole);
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
