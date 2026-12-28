import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class WhiteLabelRepository {
  const WhiteLabelRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>?> resolveTenant(String hostname) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/tenant/resolve',
        queryParameters: {'host': hostname},
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBranding({required String schoolId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/tenant/branding',
      queryParameters: {'schoolId': schoolId},
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> getWhiteLabel(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/white-label');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateBranding(String schoolId, Map<String, dynamic> body) async {
    final response = await _dio.put<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/branding', data: body);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateTheme(String schoolId, Map<String, dynamic> body) async {
    final response = await _dio.put<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/theme', data: body);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateDeployment(String schoolId, Map<String, dynamic> body) async {
    final response = await _dio.put<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/deployment', data: body);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> upgradeDeployment(String schoolId) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/deployment/upgrade');
    return response.data ?? {};
  }
}

final whiteLabelRepositoryProvider = Provider<WhiteLabelRepository>(
  (ref) => WhiteLabelRepository(ref.watch(baseDioProvider)),
);
