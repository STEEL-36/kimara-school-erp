import 'package:school_erp_server/src/models/head_chef.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/head_chef_repository.dart';

class CatalogHeadChefRepository implements HeadChefRepository {
  CatalogHeadChefRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryHeadChefRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<MealPlanEntry>> listMealPlans() => catalogList(
        store: _r('kitchen-meal-plans'),
        schoolId: schoolId,
        fallback: _mem.listMealPlans,
        fromJson: MealPlanEntry.fromJson,
      );

  @override
  Future<MealPlanEntry> saveMealPlan(MealPlanEntry record) => catalogSave(
        store: _r('kitchen-meal-plans'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenMenu>> listMenus() => catalogList(
        store: _r('kitchen-menus'),
        schoolId: schoolId,
        fallback: _mem.listMenus,
        fromJson: KitchenMenu.fromJson,
      );

  @override
  Future<KitchenMenu> saveMenu(KitchenMenu record) => catalogSave(
        store: _r('kitchen-menus'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SpecialDietRecord>> listSpecialDiets() => catalogList(
        store: _r('kitchen-special-diets'),
        schoolId: schoolId,
        fallback: _mem.listSpecialDiets,
        fromJson: SpecialDietRecord.fromJson,
      );

  @override
  Future<SpecialDietRecord> saveSpecialDiet(SpecialDietRecord record) => catalogSave(
        store: _r('kitchen-special-diets'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenInventoryItem>> listInventory() => catalogList(
        store: _r('kitchen-inventory'),
        schoolId: schoolId,
        fallback: _mem.listInventory,
        fromJson: KitchenInventoryItem.fromJson,
      );

  @override
  Future<List<IngredientUsageRecord>> listUsage() => catalogList(
        store: _r('kitchen-usage'),
        schoolId: schoolId,
        fallback: _mem.listUsage,
        fromJson: IngredientUsageRecord.fromJson,
      );

  @override
  Future<IngredientUsageRecord> saveUsage(IngredientUsageRecord record) => catalogSave(
        store: _r('kitchen-usage'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenStockRequest>> listStockRequests() => catalogList(
        store: _r('kitchen-stock-requests'),
        schoolId: schoolId,
        fallback: _mem.listStockRequests,
        fromJson: KitchenStockRequest.fromJson,
      );

  @override
  Future<KitchenStockRequest> saveStockRequest(KitchenStockRequest record) => catalogSave(
        store: _r('kitchen-stock-requests'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenStaffMember>> listStaff() => catalogList(
        store: _r('kitchen-staff'),
        schoolId: schoolId,
        fallback: _mem.listStaff,
        fromJson: KitchenStaffMember.fromJson,
      );

  @override
  Future<KitchenStaffMember> saveStaffDuty(KitchenStaffMember record) => catalogSave(
        store: _r('kitchen-staff'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<FoodPreparationRecord>> listPreparation() => catalogList(
        store: _r('kitchen-preparation'),
        schoolId: schoolId,
        fallback: _mem.listPreparation,
        fromJson: FoodPreparationRecord.fromJson,
      );

  @override
  Future<FoodPreparationRecord> savePreparation(FoodPreparationRecord record) => catalogSave(
        store: _r('kitchen-preparation'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HygieneInspectionRecord>> listHygiene() => catalogList(
        store: _r('kitchen-hygiene'),
        schoolId: schoolId,
        fallback: _mem.listHygiene,
        fromJson: HygieneInspectionRecord.fromJson,
      );

  @override
  Future<HygieneInspectionRecord> saveHygiene(HygieneInspectionRecord record) => catalogSave(
        store: _r('kitchen-hygiene'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenEquipment>> listEquipment() => catalogList(
        store: _r('kitchen-equipment'),
        schoolId: schoolId,
        fallback: _mem.listEquipment,
        fromJson: KitchenEquipment.fromJson,
      );

  @override
  Future<KitchenEquipment> saveEquipmentMaintenance(KitchenEquipment record) => catalogSave(
        store: _r('kitchen-equipment'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<MealServiceRecord>> listMealService() => catalogList(
        store: _r('kitchen-meal-service'),
        schoolId: schoolId,
        fallback: _mem.listMealService,
        fromJson: MealServiceRecord.fromJson,
      );

  @override
  Future<MealServiceRecord> saveMealService(MealServiceRecord record) => catalogSave(
        store: _r('kitchen-meal-service'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<WastageRecord>> listWastage() => catalogList(
        store: _r('kitchen-wastage'),
        schoolId: schoolId,
        fallback: _mem.listWastage,
        fromJson: WastageRecord.fromJson,
      );

  @override
  Future<WastageRecord> saveWastage(WastageRecord record) => catalogSave(
        store: _r('kitchen-wastage'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<KitchenCommunication>> listCommunications() => catalogList(
        store: _r('kitchen-communications'),
        schoolId: schoolId,
        fallback: _mem.listCommunications,
        fromJson: KitchenCommunication.fromJson,
      );

  @override
  Future<KitchenCommunication> saveCommunication(KitchenCommunication record) => catalogSave(
        store: _r('kitchen-communications'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );
}
