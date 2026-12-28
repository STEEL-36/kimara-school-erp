import 'package:school_erp_server/src/models/head_chef.dart';
import 'package:school_erp_server/src/repositories/head_chef_repository.dart';

class HeadChefService {
  HeadChefService(this._repo);
  final HeadChefRepository _repo;

  Future<Map<String, dynamic>> dashboardOverview() async {
    final mealPlans = await _repo.listMealPlans();
    final inventory = await _repo.listInventory();
    final specialDiets = await _repo.listSpecialDiets();
    final staff = await _repo.listStaff();
    final stockRequests = await _repo.listStockRequests();
    final equipment = await _repo.listEquipment();

    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final todayMeals = mealPlans.where((m) => m.mealDate == today).length;
    final lowStock = inventory.where((i) => i.status == 'LOW_STOCK').length;
    final outOfStock = inventory.where((i) => i.status == 'OUT_OF_STOCK').length;
    final expiring = inventory.where((i) => i.status == 'EXPIRING').length;
    final activeStaff = staff.where((s) => s.status == 'ON_DUTY').length;
    final pendingRequests = stockRequests.where((r) => r.status == 'PENDING').length;
    final maintenanceDue = equipment.where((e) => e.status == 'MAINTENANCE_DUE' || e.status == 'FAULT').length;

    final alerts = <Map<String, dynamic>>[];
    if (outOfStock > 0) alerts.add({'title': '$outOfStock item(s) out of stock', 'type': 'OUT_OF_STOCK', 'priority': 'HIGH'});
    if (expiring > 0) alerts.add({'title': '$expiring food item(s) expiring soon', 'type': 'FOOD_EXPIRY', 'priority': 'HIGH'});
    if (maintenanceDue > 0) alerts.add({'title': '$maintenanceDue equipment maintenance alert(s)', 'type': 'EQUIPMENT', 'priority': 'MEDIUM'});
    if (specialDiets.isNotEmpty) alerts.add({'title': '${specialDiets.length} special dietary request(s)', 'type': 'SPECIAL_DIET', 'priority': 'MEDIUM'});
    if (pendingRequests > 0) alerts.add({'title': '$pendingRequests pending stock request(s)', 'type': 'DELIVERY', 'priority': 'MEDIUM'});

    return {
      'kitchenOverview': {
        'mealsScheduledToday': todayMeals,
        'studentsToServe': 420,
        'staffToServe': 45,
        'specialDietStudents': specialDiets.length,
        'activeKitchenStaff': activeStaff,
      },
      'inventorySummary': {
        'lowStockItems': lowStock,
        'outOfStockItems': outOfStock,
        'expiringFoodItems': expiring,
        'recentDeliveries': 2,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<MealPlanEntry>> listMealPlans() => _repo.listMealPlans();
  Future<MealPlanEntry> createMealPlan(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'mp-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMealPlan(MealPlanEntry.fromJson({...body, 'id': id, 'status': body['status'] ?? 'SCHEDULED'}));
  }

  Future<List<KitchenMenu>> listMenus() => _repo.listMenus();
  Future<KitchenMenu> createMenu(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'menu-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMenu(KitchenMenu.fromJson({...body, 'id': id}));
  }

  Future<Map<String, dynamic>> mealAllocation() async {
    return {
      'boardingStudents': 380,
      'dayScholarsEligible': 40,
      'staffMeals': 45,
      'expectedMealsToday': 465,
      'mealsServedToday': 415,
      'specialDiets': (await _repo.listSpecialDiets()).map((d) => d.toJson()).toList(),
    };
  }

  Future<List<SpecialDietRecord>> listSpecialDiets() => _repo.listSpecialDiets();
  Future<SpecialDietRecord> createSpecialDiet(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sd-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveSpecialDiet(SpecialDietRecord.fromJson({...body, 'id': id, 'status': 'ACTIVE'}));
  }

  Future<List<KitchenInventoryItem>> listInventory() => _repo.listInventory();
  Future<List<IngredientUsageRecord>> listUsage() => _repo.listUsage();
  Future<IngredientUsageRecord> recordUsage(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'use-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveUsage(IngredientUsageRecord.fromJson({
      ...body,
      'id': id,
      'usageDate': body['usageDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<KitchenStockRequest>> listStockRequests() => _repo.listStockRequests();
  Future<KitchenStockRequest> createStockRequest(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sr-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveStockRequest(KitchenStockRequest.fromJson({
      ...body,
      'id': id,
      'status': 'PENDING',
      'requestDate': body['requestDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<KitchenStaffMember>> listStaff() => _repo.listStaff();
  Future<KitchenStaffMember> assignDuty(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ks-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveStaffDuty(KitchenStaffMember.fromJson({...body, 'id': id, 'status': body['status'] ?? 'ON_DUTY'}));
  }

  Future<List<FoodPreparationRecord>> listPreparation() => _repo.listPreparation();
  Future<FoodPreparationRecord> recordPreparation(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'prep-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.savePreparation(FoodPreparationRecord.fromJson({...body, 'id': id, 'status': body['status'] ?? 'IN_PROGRESS'}));
  }

  Future<List<HygieneInspectionRecord>> listHygiene() => _repo.listHygiene();
  Future<HygieneInspectionRecord> recordHygiene(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'hy-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveHygiene(HygieneInspectionRecord.fromJson({
      ...body,
      'id': id,
      'inspectionDate': body['inspectionDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'complianceStatus': body['complianceStatus'] ?? 'COMPLIANT',
    }));
  }

  Future<List<KitchenEquipment>> listEquipment() => _repo.listEquipment();
  Future<KitchenEquipment> reportMaintenance(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listEquipment();
    final current = items.firstWhere((e) => e.id == id, orElse: () => KitchenEquipment.fromJson(body));
    return _repo.saveEquipmentMaintenance(KitchenEquipment(
      id: current.id.isEmpty ? 'eq-${DateTime.now().millisecondsSinceEpoch}' : current.id,
      name: body['name'] as String? ?? current.name,
      equipmentType: body['equipmentType'] as String? ?? current.equipmentType,
      status: body['status'] as String? ?? 'MAINTENANCE_DUE',
      lastMaintenanceDate: body['lastMaintenanceDate'] as String? ?? DateTime.now().toIso8601String().split('T').first,
    ));
  }

  Future<List<MealServiceRecord>> listMealService() => _repo.listMealService();
  Future<MealServiceRecord> recordMealService(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'ms-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMealService(MealServiceRecord.fromJson({
      ...body,
      'id': id,
      'serviceDate': body['serviceDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<WastageRecord>> listWastage() => _repo.listWastage();
  Future<WastageRecord> recordWastage(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'wst-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveWastage(WastageRecord.fromJson({
      ...body,
      'id': id,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<KitchenCommunication>> listCommunications() => _repo.listCommunications();
  Future<KitchenCommunication> sendCommunication(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'kc-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCommunication(KitchenCommunication.fromJson({
      ...body,
      'id': id,
      'sentDate': body['sentDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<Map<String, dynamic>> reports() async {
    final mealPlans = await _repo.listMealPlans();
    final inventory = await _repo.listInventory();
    final usage = await _repo.listUsage();
    final wastage = await _repo.listWastage();
    final hygiene = await _repo.listHygiene();
    final staff = await _repo.listStaff();
    final mealService = await _repo.listMealService();
    return {
      'dailyMealReport': mealPlans.map((m) => m.toJson()).toList(),
      'weeklyMealReport': {'totalMealsPlanned': mealPlans.length},
      'monthlyMealReport': {'totalMealsPlanned': mealPlans.length},
      'stockUsageReport': usage.map((u) => u.toJson()).toList(),
      'foodConsumptionReport': mealService.map((m) => m.toJson()).toList(),
      'lowStockReport': inventory.where((i) => i.status == 'LOW_STOCK' || i.status == 'OUT_OF_STOCK').map((i) => i.toJson()).toList(),
      'staffDutyReport': staff.map((s) => s.toJson()).toList(),
      'hygieneInspectionReport': hygiene.map((h) => h.toJson()).toList(),
      'foodSafetyComplianceReport': {'compliantInspections': hygiene.where((h) => h.complianceStatus == 'COMPLIANT').length},
      'wastageReport': wastage.map((w) => w.toJson()).toList(),
    };
  }
}
