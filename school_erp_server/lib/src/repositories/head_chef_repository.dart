import 'package:school_erp_server/src/models/head_chef.dart';

abstract class HeadChefRepository {
  Future<List<MealPlanEntry>> listMealPlans();
  Future<MealPlanEntry> saveMealPlan(MealPlanEntry record);
  Future<List<KitchenMenu>> listMenus();
  Future<KitchenMenu> saveMenu(KitchenMenu record);
  Future<List<SpecialDietRecord>> listSpecialDiets();
  Future<SpecialDietRecord> saveSpecialDiet(SpecialDietRecord record);
  Future<List<KitchenInventoryItem>> listInventory();
  Future<List<IngredientUsageRecord>> listUsage();
  Future<IngredientUsageRecord> saveUsage(IngredientUsageRecord record);
  Future<List<KitchenStockRequest>> listStockRequests();
  Future<KitchenStockRequest> saveStockRequest(KitchenStockRequest record);
  Future<List<KitchenStaffMember>> listStaff();
  Future<KitchenStaffMember> saveStaffDuty(KitchenStaffMember record);
  Future<List<FoodPreparationRecord>> listPreparation();
  Future<FoodPreparationRecord> savePreparation(FoodPreparationRecord record);
  Future<List<HygieneInspectionRecord>> listHygiene();
  Future<HygieneInspectionRecord> saveHygiene(HygieneInspectionRecord record);
  Future<List<KitchenEquipment>> listEquipment();
  Future<KitchenEquipment> saveEquipmentMaintenance(KitchenEquipment record);
  Future<List<MealServiceRecord>> listMealService();
  Future<MealServiceRecord> saveMealService(MealServiceRecord record);
  Future<List<WastageRecord>> listWastage();
  Future<WastageRecord> saveWastage(WastageRecord record);
  Future<List<KitchenCommunication>> listCommunications();
  Future<KitchenCommunication> saveCommunication(KitchenCommunication record);
}

class InMemoryHeadChefRepository implements HeadChefRepository {
  static final shared = InMemoryHeadChefRepository();

  static final _mealPlans = <MealPlanEntry>[];

  static final _menus = <KitchenMenu>[];

  static final _specialDiets = <SpecialDietRecord>[];

  static final _inventory = <KitchenInventoryItem>[];

  static final _usage = <IngredientUsageRecord>[];

  static final _stockRequests = <KitchenStockRequest>[];

  static final _staff = <KitchenStaffMember>[];

  static final _preparation = <FoodPreparationRecord>[];

  static final _hygiene = <HygieneInspectionRecord>[];

  static final _equipment = <KitchenEquipment>[];

  static final _mealService = <MealServiceRecord>[];

  static final _wastage = <WastageRecord>[];

  static final _communications = <KitchenCommunication>[];

  @override
  Future<List<MealPlanEntry>> listMealPlans() async => List.from(_mealPlans);
  @override
  Future<MealPlanEntry> saveMealPlan(MealPlanEntry record) async { _mealPlans.add(record); return record; }

  @override
  Future<List<KitchenMenu>> listMenus() async => List.from(_menus);
  @override
  Future<KitchenMenu> saveMenu(KitchenMenu record) async { _menus.add(record); return record; }

  @override
  Future<List<SpecialDietRecord>> listSpecialDiets() async => List.from(_specialDiets);
  @override
  Future<SpecialDietRecord> saveSpecialDiet(SpecialDietRecord record) async { _specialDiets.add(record); return record; }

  @override
  Future<List<KitchenInventoryItem>> listInventory() async => List.from(_inventory);
  @override
  Future<List<IngredientUsageRecord>> listUsage() async => List.from(_usage);
  @override
  Future<IngredientUsageRecord> saveUsage(IngredientUsageRecord record) async { _usage.add(record); return record; }

  @override
  Future<List<KitchenStockRequest>> listStockRequests() async => List.from(_stockRequests);
  @override
  Future<KitchenStockRequest> saveStockRequest(KitchenStockRequest record) async { _stockRequests.add(record); return record; }

  @override
  Future<List<KitchenStaffMember>> listStaff() async => List.from(_staff);
  @override
  Future<KitchenStaffMember> saveStaffDuty(KitchenStaffMember record) async {
    final i = _staff.indexWhere((s) => s.id == record.id);
    if (i >= 0) _staff[i] = record; else _staff.add(record);
    return record;
  }

  @override
  Future<List<FoodPreparationRecord>> listPreparation() async => List.from(_preparation);
  @override
  Future<FoodPreparationRecord> savePreparation(FoodPreparationRecord record) async { _preparation.add(record); return record; }

  @override
  Future<List<HygieneInspectionRecord>> listHygiene() async => List.from(_hygiene);
  @override
  Future<HygieneInspectionRecord> saveHygiene(HygieneInspectionRecord record) async { _hygiene.add(record); return record; }

  @override
  Future<List<KitchenEquipment>> listEquipment() async => List.from(_equipment);
  @override
  Future<KitchenEquipment> saveEquipmentMaintenance(KitchenEquipment record) async {
    final i = _equipment.indexWhere((e) => e.id == record.id);
    if (i >= 0) _equipment[i] = record; else _equipment.add(record);
    return record;
  }

  @override
  Future<List<MealServiceRecord>> listMealService() async => List.from(_mealService);
  @override
  Future<MealServiceRecord> saveMealService(MealServiceRecord record) async { _mealService.add(record); return record; }

  @override
  Future<List<WastageRecord>> listWastage() async => List.from(_wastage);
  @override
  Future<WastageRecord> saveWastage(WastageRecord record) async { _wastage.add(record); return record; }

  @override
  Future<List<KitchenCommunication>> listCommunications() async => List.from(_communications);
  @override
  Future<KitchenCommunication> saveCommunication(KitchenCommunication record) async { _communications.add(record); return record; }
}
