import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/head_chef/data/head_chef_repository.dart';

final headChefMealPlansProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listMealPlans());
final headChefMenusProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listMenus());
final headChefMealAllocationProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headChefRepositoryProvider).loadMealAllocation());
final headChefSpecialDietsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listSpecialDiets());
final headChefInventoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listInventory());
final headChefUsageProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listUsage());
final headChefStockRequestsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listStockRequests());
final headChefStaffProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listStaff());
final headChefPreparationProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listPreparation());
final headChefHygieneProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listHygiene());
final headChefEquipmentProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listEquipment());
final headChefMealServiceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listMealService());
final headChefWastageProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listWastage());
final headChefCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(headChefRepositoryProvider).listCommunications());
final headChefReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(headChefRepositoryProvider).loadReports());
