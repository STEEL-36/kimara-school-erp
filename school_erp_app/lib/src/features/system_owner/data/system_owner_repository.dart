import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SystemOwnerRepository {
  const SystemOwnerRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listStructureTypes() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/system/structure-types');
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<Map<String, dynamic>> previewStructure(
    String structureType, {
    bool boardingEnabled = false,
    bool transportEnabled = false,
    bool healthEnabled = true,
    bool disciplineEnabled = true,
    bool libraryEnabled = false,
    bool securityEnabled = false,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/system/structure-preview',
      queryParameters: {
        'structureType': structureType,
        'boardingEnabled': boardingEnabled.toString(),
        'transportEnabled': transportEnabled.toString(),
        'healthEnabled': healthEnabled.toString(),
        'disciplineEnabled': disciplineEnabled.toString(),
        'libraryEnabled': libraryEnabled.toString(),
        'securityEnabled': securityEnabled.toString(),
      },
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> loadPlatformAnalytics() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/system/analytics');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateSchoolStructure(
    String schoolId, {
    bool? prePrimaryEnabled,
    bool? primaryEnabled,
    bool? secondaryEnabled,
    bool? aLevelEnabled,
    required bool boardingEnabled,
    required bool transportEnabled,
    required bool healthEnabled,
    required bool disciplineEnabled,
    required bool libraryEnabled,
    required bool securityEnabled,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/system/schools/$schoolId/structure',
      data: {
        if (prePrimaryEnabled != null) 'prePrimaryEnabled': prePrimaryEnabled,
        if (primaryEnabled != null) 'primaryEnabled': primaryEnabled,
        if (secondaryEnabled != null) 'secondaryEnabled': secondaryEnabled,
        if (aLevelEnabled != null) 'aLevelEnabled': aLevelEnabled,
        'boardingEnabled': boardingEnabled,
        'transportEnabled': transportEnabled,
        'healthEnabled': healthEnabled,
        'disciplineEnabled': disciplineEnabled,
        'libraryEnabled': libraryEnabled,
        'securityEnabled': securityEnabled,
      },
    );
    return response.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listSchools() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/system/schools');
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<Map<String, dynamic>> getSchool(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/system/schools/$schoolId');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> createSchool(Map<String, dynamic> payload) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/system/schools', data: payload);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateSchool(String schoolId, Map<String, dynamic> payload) async {
    final response = await _dio.put<Map<String, dynamic>>('/api/v1/system/schools/$schoolId', data: payload);
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> suspendSchool(String schoolId) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/suspend');
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> activateSchool(String schoolId) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/system/schools/$schoolId/activate');
    return response.data ?? {};
  }

  Future<void> deleteSchool(String schoolId, {bool force = false}) async {
    await _dio.delete<Map<String, dynamic>>(
      '/api/v1/system/schools/$schoolId',
      queryParameters: force ? {'force': 'true'} : null,
    );
  }

  Future<Map<String, dynamic>> setModuleEnabled({
    required String schoolId,
    required String moduleCode,
    required bool enabled,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/system/schools/$schoolId/modules/$moduleCode',
      data: {'enabled': enabled},
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>?> getSchoolAdministrator(String schoolId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/system/schools/$schoolId/administrator',
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> provisionSchoolAdministrator(
    String schoolId, {
    required String email,
    required String fullName,
    String? temporaryPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/system/schools/$schoolId/administrator',
      data: {
        'email': email,
        'adminFullName': fullName,
        if (temporaryPassword != null && temporaryPassword.isNotEmpty)
          'temporaryPassword': temporaryPassword,
      },
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> resetSchoolAdministratorPassword(
    String schoolId, {
    String? temporaryPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/system/schools/$schoolId/administrator/reset-password',
      data: {
        if (temporaryPassword != null && temporaryPassword.trim().isNotEmpty)
          'temporaryPassword': temporaryPassword.trim(),
      },
    );
    return response.data ?? {};
  }
}

class SchoolRuntimeRepository {
  const SchoolRuntimeRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> getRuntimeConfig({String? schoolId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/schools/runtime-config',
      queryParameters: schoolId != null ? {'schoolId': schoolId} : null,
    );
    return response.data ?? {};
  }
}

final systemOwnerRepositoryProvider = Provider<SystemOwnerRepository>(
  (ref) => SystemOwnerRepository(ref.watch(dioProvider)),
);

final schoolRuntimeRepositoryProvider = Provider<SchoolRuntimeRepository>(
  (ref) => SchoolRuntimeRepository(ref.watch(dioProvider)),
);
