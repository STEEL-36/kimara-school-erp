import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/head_chef_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class HeadChefRoutes {
  HeadChefRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final HeadChefService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/head-chef')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessHeadChef(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Head chef role required'});
      return true;
    }

    if (path == '/api/v1/head-chef/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview());
      return true;
    }
    if (path == '/api/v1/head-chef/meal-plans' && method == 'GET') {
      final items = await service.listMealPlans();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/meal-plans' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createMealPlan(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/menus' && method == 'GET') {
      final items = await service.listMenus();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/menus' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createMenu(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/meal-allocation' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.mealAllocation());
      return true;
    }
    if (path == '/api/v1/head-chef/special-diets' && method == 'GET') {
      final items = await service.listSpecialDiets();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/special-diets' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createSpecialDiet(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/inventory' && method == 'GET') {
      final items = await service.listInventory();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/inventory/usage' && method == 'GET') {
      final items = await service.listUsage();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/inventory/usage' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordUsage(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/stock-requests' && method == 'GET') {
      final items = await service.listStockRequests();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/stock-requests' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createStockRequest(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/staff' && method == 'GET') {
      final items = await service.listStaff();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/staff/duties' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.assignDuty(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/preparation' && method == 'GET') {
      final items = await service.listPreparation();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/preparation' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordPreparation(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/hygiene' && method == 'GET') {
      final items = await service.listHygiene();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/hygiene' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordHygiene(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/equipment' && method == 'GET') {
      final items = await service.listEquipment();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/equipment/maintenance' && method == 'POST') {
      final data = await _readBody(request);
      final updated = await service.reportMaintenance(data);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/meal-service' && method == 'GET') {
      final items = await service.listMealService();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/meal-service' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordMealService(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/wastage' && method == 'GET') {
      final items = await service.listWastage();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/wastage' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordWastage(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/communications' && method == 'GET') {
      final items = await service.listCommunications();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-chef/communications' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendCommunication(data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
      return true;
    }
    if (path == '/api/v1/head-chef/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
      return true;
    }

    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
