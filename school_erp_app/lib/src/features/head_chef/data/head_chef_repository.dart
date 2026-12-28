import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadChefRepository {
  const HeadChefRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-chef/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listMealPlans() async => _items('/api/v1/head-chef/meal-plans');
  Future<void> createMealPlan(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/meal-plans', data: body);

  Future<List<Map<String, dynamic>>> listMenus() async => _items('/api/v1/head-chef/menus');
  Future<void> createMenu(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/menus', data: body);

  Future<Map<String, dynamic>> loadMealAllocation() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-chef/meal-allocation');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listSpecialDiets() async => _items('/api/v1/head-chef/special-diets');
  Future<void> createSpecialDiet(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/special-diets', data: body);

  Future<List<Map<String, dynamic>>> listInventory() async => _items('/api/v1/head-chef/inventory');
  Future<List<Map<String, dynamic>>> listUsage() async => _items('/api/v1/head-chef/inventory/usage');
  Future<void> recordUsage(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/inventory/usage', data: body);

  Future<List<Map<String, dynamic>>> listStockRequests() async => _items('/api/v1/head-chef/stock-requests');
  Future<void> createStockRequest(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/stock-requests', data: body);

  Future<List<Map<String, dynamic>>> listStaff() async => _items('/api/v1/head-chef/staff');
  Future<void> assignDuty(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/staff/duties', data: body);

  Future<List<Map<String, dynamic>>> listPreparation() async => _items('/api/v1/head-chef/preparation');
  Future<void> recordPreparation(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/preparation', data: body);

  Future<List<Map<String, dynamic>>> listHygiene() async => _items('/api/v1/head-chef/hygiene');
  Future<void> recordHygiene(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/hygiene', data: body);

  Future<List<Map<String, dynamic>>> listEquipment() async => _items('/api/v1/head-chef/equipment');
  Future<void> reportMaintenance(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/equipment/maintenance', data: body);

  Future<List<Map<String, dynamic>>> listMealService() async => _items('/api/v1/head-chef/meal-service');
  Future<void> recordMealService(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/meal-service', data: body);

  Future<List<Map<String, dynamic>>> listWastage() async => _items('/api/v1/head-chef/wastage');
  Future<void> recordWastage(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/wastage', data: body);

  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/head-chef/communications');
  Future<void> sendCommunication(Map<String, dynamic> body) async => _dio.post('/api/v1/head-chef/communications', data: body);

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-chef/reports');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headChefRepositoryProvider = Provider<HeadChefRepository>((ref) => HeadChefRepository(ref.watch(dioProvider)));
