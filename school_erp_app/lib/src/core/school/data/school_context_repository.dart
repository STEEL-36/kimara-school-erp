import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/domain/school_context.dart';
import 'package:school_erp_app/src/core/school/domain/school_structure.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolContextRepository {
  const SchoolContextRepository(this._dio);
  final Dio _dio;

  Future<SchoolContext> fetchContext({String? schoolId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/schools/context',
      queryParameters: schoolId != null ? {'schoolId': schoolId} : null,
    );
    return SchoolContext.fromJson(response.data ?? {});
  }

  Future<SchoolStructure?> fetchStructure(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/schools/$schoolId/structure');
    final data = response.data;
    if (data == null || data.isEmpty) return null;
    return SchoolStructure.fromJson(data);
  }

  Future<List<AcademicLevel>> fetchEnabledLevels(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/schools/$schoolId/levels');
    return (response.data?['items'] as List<dynamic>? ?? [])
        .map((e) => AcademicLevel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<String>> fetchEnabledModules(String schoolId) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/schools/$schoolId/enabled-modules');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
  }
}

final schoolContextRepositoryProvider = Provider<SchoolContextRepository>(
  (ref) => SchoolContextRepository(ref.watch(dioProvider)),
);
