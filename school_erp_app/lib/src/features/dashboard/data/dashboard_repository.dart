import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class DashboardRepository {
  const DashboardRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadAdminOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/admin');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadParentOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/parent');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadRoleOverview() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/role');
      final data = response.data ?? <String, dynamic>{};
      return (data['overview'] as Map<String, dynamic>?) ?? data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return <String, dynamic>{};
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> loadHrOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/hr/dashboard');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadAcademicMasterOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/academic-master');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadClassTeacherOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/class-teacher');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSubjectTeacherOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/subject-teacher');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadHeadDriverOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/head-driver');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadAccountsStaffOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/accounts');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadDriverOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/driver');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadHeadBoardingOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/head-boarding');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadBoardingGuardianOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/boarding-guardian');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadDisciplineOfficerOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/discipline-officer');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadHeadChefOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/head-chef');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSchoolDoctorOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/school-doctor');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSchoolNurseOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/school-nurse');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadHeadSecurityOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/head-security');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSecurityGuardOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/security-guard');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSchoolSecretaryOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/school-secretary');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadPrintingOfficerOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/printing-officer');
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> loadSchoolDirectorOverview() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/dashboard/school-director');
    return response.data ?? <String, dynamic>{};
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dioProvider)),
);
