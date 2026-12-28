import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolBrandingRepository {
  const SchoolBrandingRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> getBranding(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/schools/$schoolId/branding');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> saveBranding(String schoolId, Map<String, dynamic> body) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/branding',
      data: body,
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> uploadLogo(
    String schoolId, {
    required String fileName,
    required String mimeType,
    required String fileContent,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/branding/logo',
      data: {
        'fileName': fileName,
        'mimeType': mimeType,
        'fileContent': fileContent,
      },
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> removeLogo(String schoolId) async {
    final response = await _dio.delete<Map<String, dynamic>>('/api/v1/schools/$schoolId/branding/logo');
    return response.data ?? {};
  }
}

final schoolBrandingRepositoryProvider = Provider<SchoolBrandingRepository>(
  (ref) => SchoolBrandingRepository(ref.watch(dioProvider)),
);
