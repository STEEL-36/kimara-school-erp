import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

typedef AuditRecorder =
    Future<void> Function({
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

class _CatalogEndpoint {
  const _CatalogEndpoint({
    required this.path,
    required this.resource,
    required this.canAccess,
    required this.canManage,
  });

  final String path;
  final String resource;
  final bool Function(RbacService, ErpRole) canAccess;
  final bool Function(RbacService, ErpRole) canManage;
}

class CatalogCrudRoutes {
  CatalogCrudRoutes({
    required this.modules,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    required this.auditRecorder,
  });

  final ErpModulesService modules;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final AuditRecorder auditRecorder;

  static final _endpoints = <_CatalogEndpoint>[
    _CatalogEndpoint(
      path: '/api/v1/boarding/dormitories',
      resource: 'dormitories',
      canAccess: (r, role) => r.canAccessBoarding(role),
      canManage: (r, role) => r.canManageBoarding(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/boarding/allocations',
      resource: 'allocations',
      canAccess: (r, role) => r.canAccessBoarding(role),
      canManage: (r, role) => r.canManageBoarding(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/health/records',
      resource: 'medical-records',
      canAccess: (r, role) => r.canAccessHealth(role),
      canManage: (r, role) => r.canManageHealth(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/health/visits',
      resource: 'clinic-visits',
      canAccess: (r, role) => r.canAccessHealth(role),
      canManage: (r, role) => r.canManageHealth(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/security/gate-passes',
      resource: 'gate-passes',
      canAccess: (r, role) => r.canAccessSecurity(role),
      canManage: (r, role) => r.canManageSecurity(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/security/visitors',
      resource: 'visitors',
      canAccess: (r, role) => r.canAccessSecurity(role),
      canManage: (r, role) => r.canManageSecurity(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/discipline/cases',
      resource: 'discipline-cases',
      canAccess: (r, role) => r.canAccessDiscipline(role),
      canManage: (r, role) => r.canManageDiscipline(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/transport/vehicles',
      resource: 'vehicles',
      canAccess: (r, role) => r.canAccessTransport(role),
      canManage: (r, role) => r.canManageTransport(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/transport/routes',
      resource: 'routes',
      canAccess: (r, role) => r.canAccessTransport(role),
      canManage: (r, role) => r.canManageTransport(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/kitchen/meals',
      resource: 'meals',
      canAccess: (r, role) => r.canAccessKitchen(role),
      canManage: (r, role) => r.canManageKitchen(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/kitchen/inventory',
      resource: 'inventory',
      canAccess: (r, role) => r.canAccessKitchen(role),
      canManage: (r, role) => r.canManageKitchen(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/notifications',
      resource: 'notifications',
      canAccess: (r, role) => true,
      canManage: (r, role) => r.canManageNotifications(role),
    ),
    _CatalogEndpoint(
      path: '/api/v1/parents',
      resource: 'parents',
      canAccess: (r, role) => r.canManageParents(role),
      canManage: (r, role) => r.canManageParents(role),
    ),
  ];

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();

    for (final endpoint in _endpoints) {
      if (path == endpoint.path || path.startsWith('${endpoint.path}/')) {
        return _handleEndpoint(request, endpoint, path, method);
      }
    }
    return false;
  }

  Future<bool> _handleEndpoint(
    HttpRequest request,
    _CatalogEndpoint endpoint,
    String path,
    String method,
  ) async {
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    final role = tenant.activeRole;

    if (!endpoint.canAccess(rbac, role)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
      return true;
    }

    final base = endpoint.path;
    if (path == base && method == 'GET') {
      final items = endpoint.resource == 'notifications'
          ? await modules.notificationsInbox(role)
          : _filterByTenant(tenant, await modules.listResource(endpoint.resource));
      writeJson(request.response, HttpStatus.ok, {
        'items': items.map((e) => e.toJson()).toList(),
      });
      return true;
    }

    if (path == base && method == 'POST') {
      if (!endpoint.canManage(rbac, role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      data.putIfAbsent('schoolId', () => tenant.activeSchoolId);
      final record = await modules.createResource(endpoint.resource, data);
      await auditRecorder(
        actorUserId: tenant.userId,
        actorRole: role.name,
        action: 'CREATE',
        resourceType: endpoint.resource,
        resourceId: record.id,
        schoolId: tenant.activeSchoolId,
        afterData: record.toJson(),
        metadata: {'path': path, 'schoolId': tenant.activeSchoolId},
      );
      writeJson(request.response, HttpStatus.created, record.toJson());
      return true;
    }

    if (path.startsWith('$base/') && path.length > base.length + 1) {
      final id = path.substring(base.length + 1);
      if (method == 'PUT') {
        if (!endpoint.canManage(rbac, role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        final before = await _findById(endpoint.resource, id);
        final updated = await modules.updateResource(endpoint.resource, id, data);
        if (updated == null) {
          writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
          return true;
        }
        await auditRecorder(
          actorUserId: tenant.userId,
          actorRole: role.name,
          action: 'UPDATE',
          resourceType: endpoint.resource,
          resourceId: id,
          schoolId: tenant.activeSchoolId,
          beforeData: before,
          afterData: updated.toJson(),
          metadata: {'path': path, 'schoolId': tenant.activeSchoolId},
        );
        writeJson(request.response, HttpStatus.ok, updated.toJson());
        return true;
      }
      if (method == 'DELETE') {
        if (!endpoint.canManage(rbac, role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final before = await _findById(endpoint.resource, id);
        final deleted = await modules.deleteResource(endpoint.resource, id);
        if (!deleted) {
          writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
          return true;
        }
        await auditRecorder(
          actorUserId: tenant.userId,
          actorRole: role.name,
          action: 'DELETE',
          resourceType: endpoint.resource,
          resourceId: id,
          schoolId: tenant.activeSchoolId,
          beforeData: before,
          metadata: {'path': path, 'schoolId': tenant.activeSchoolId},
        );
        writeJson(request.response, HttpStatus.ok, {'status': 'deleted', 'id': id});
        return true;
      }
    }

    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }

  Future<Map<String, dynamic>?> _findById(String resource, String id) async {
    final items = await modules.listResource(resource);
    for (final item in items) {
      if (item.id == id) return item.toJson();
    }
    return null;
  }

  List<ErpRecord> _filterByTenant(TenantContext tenant, List<ErpRecord> items) {
    if (tenant.user.roleCodes.contains('superAdmin')) return items;
    final schoolId = tenant.activeSchoolId;
    return items.where((r) {
      final sid = r.fields['schoolId'] ?? r.fields['school_id'];
      if (sid == null || sid.toString().isEmpty) return true;
      return sid.toString() == schoolId;
    }).toList();
  }
}
