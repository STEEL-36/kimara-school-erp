import 'dart:io';

import 'package:school_erp_server/src/repositories/security_audit_repository.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

typedef WriteJson = void Function(HttpResponse response, int statusCode, Map<String, dynamic> payload);

/// Shared authenticated route entry: resolves tenant once, maps 401/403 consistently.
abstract class TenantRouteHandler {
  TenantRouteHandler({
    required this.resolveTenant,
    required this.writeJson,
    this.securityAudit,
  });

  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final SecurityAuditRepository? securityAudit;

  Future<bool> handle(HttpRequest request);

  Future<TenantContext?> requireTenant(HttpRequest request) async {
    try {
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return null;
      }
      return tenant;
    } on TenantAccessDenied catch (e) {
      await securityAudit?.record(
        userId: 'unknown',
        schoolId: null,
        action: 'TENANT_FORBIDDEN',
        resourceType: 'http',
        detail: e.message,
        ipAddress: request.connectionInfo?.remoteAddress.address,
        success: false,
      );
      writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      return null;
    }
  }

  String schoolId(TenantContext tenant) => tenant.activeSchoolId;
}
