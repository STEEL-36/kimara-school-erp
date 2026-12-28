import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class ModuleRoutes {
  ModuleRoutes({
    required this.modules,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final ErpModulesService modules;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();
    if (method != 'GET' || !path.startsWith('/api/v1/')) return false;

    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    final role = tenant.activeRole;

    if (path == '/api/v1/academics/summary') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('academics')).toJson());
      return true;
    }
    if (path == '/api/v1/boarding/summary') {
      if (!rbac.canAccessBoarding(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('boarding')).toJson());
      return true;
    }
    if (path == '/api/v1/health/summary') {
      if (!rbac.canAccessHealth(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('health')).toJson());
      return true;
    }
    if (path == '/api/v1/security/summary') {
      if (!rbac.canAccessSecurity(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('security')).toJson());
      return true;
    }
    if (path == '/api/v1/discipline/summary') {
      if (!rbac.canAccessDiscipline(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('discipline')).toJson());
      return true;
    }
    if (path == '/api/v1/transport/summary') {
      if (!rbac.canAccessTransport(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('transport')).toJson());
      return true;
    }
    if (path == '/api/v1/kitchen/summary') {
      if (!rbac.canAccessKitchen(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('kitchen')).toJson());
      return true;
    }
    if (path == '/api/v1/notifications/summary') {
      writeJson(request.response, HttpStatus.ok, (await modules.notificationsSummary(role)).toJson());
      return true;
    }
    if (path == '/api/v1/parents/summary') {
      if (!rbac.canManageParents(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, (await modules.summary('parents')).toJson());
      return true;
    }
    return false;
  }
}
