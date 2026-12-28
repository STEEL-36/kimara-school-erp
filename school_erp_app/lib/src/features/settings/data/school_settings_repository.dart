import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolSettingsRepository {
  const SchoolSettingsRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> updateProfile(String schoolId, Map<String, dynamic> payload) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/schools/$schoolId/profile',
      data: payload,
    );
    return response.data ?? {};
  }

  Future<Map<String, dynamic>> updateStructure(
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
      '/api/v1/schools/$schoolId/structure',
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
}

final schoolSettingsRepositoryProvider = Provider<SchoolSettingsRepository>(
  (ref) => SchoolSettingsRepository(ref.watch(dioProvider)),
);
