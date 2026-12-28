import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class AutomationRepository {
  const AutomationRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> dashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/automation/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> catalog() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/automation/catalog');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listRules({bool? enabled}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/automation/rules',
      queryParameters: enabled != null ? {'enabled': '$enabled'} : null,
    );
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getRule(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/automation/rules/$id');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> createRule(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/automation/rules', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateRule(String id, Map<String, dynamic> body) async {
    final r = await _dio.patch<Map<String, dynamic>>('/api/v1/automation/rules/$id', data: body);
    return r.data ?? {};
  }

  Future<void> deleteRule(String id) async {
    await _dio.delete<void>('/api/v1/automation/rules/$id');
  }

  Future<Map<String, dynamic>> executeRule(String id, {Map<String, dynamic>? context}) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/automation/rules/$id/execute', data: {'context': context ?? {}});
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listExecutions({String? status, int limit = 50}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/automation/executions',
      queryParameters: {'limit': '$limit', if (status != null) 'status': status},
    );
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listAudit() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/automation/audit');
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> runScheduler(String scheduleType) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/automation/scheduler/run', data: {'scheduleType': scheduleType});
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }
}

final automationRepositoryProvider = Provider<AutomationRepository>((ref) => AutomationRepository(ref.watch(dioProvider)));
