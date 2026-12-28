import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolDoctorRepository {
  const SchoolDoctorRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listProfiles() async => _items('/api/v1/school-doctor/profiles');
  Future<List<Map<String, dynamic>>> listVisits() async => _items('/api/v1/school-doctor/visits');
  Future<void> reviewVisit(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/visits/review', data: body);
  Future<List<Map<String, dynamic>>> listSickBay() async => _items('/api/v1/school-doctor/sick-bay');
  Future<void> updateSickBay(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/sick-bay', data: body);
  Future<List<Map<String, dynamic>>> listReferrals() async => _items('/api/v1/school-doctor/referrals');
  Future<void> approveReferral(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/referrals/approve', data: body);
  Future<List<Map<String, dynamic>>> listMedicalLeave() async => _items('/api/v1/school-doctor/medical-leave');
  Future<void> approveMedicalLeave(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/medical-leave/approve', data: body);
  Future<List<Map<String, dynamic>>> listMedicationInventory() async => _items('/api/v1/school-doctor/medication/inventory');
  Future<List<Map<String, dynamic>>> listMedicationAdmin() async => _items('/api/v1/school-doctor/medication/administration');
  Future<List<Map<String, dynamic>>> listEmergencies() async => _items('/api/v1/school-doctor/emergencies');
  Future<List<Map<String, dynamic>>> listScreenings() async => _items('/api/v1/school-doctor/screenings');
  Future<void> recordScreening(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/screenings', data: body);
  Future<List<Map<String, dynamic>>> listChronicConditions() async => _items('/api/v1/school-doctor/chronic-conditions');
  Future<List<Map<String, dynamic>>> listSportsClearance() async => _items('/api/v1/school-doctor/sports-clearance');
  Future<void> approveSportsClearance(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/sports-clearance/approve', data: body);
  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/school-doctor/communications');
  Future<void> sendCommunication(Map<String, dynamic> body) async => _dio.post('/api/v1/school-doctor/communications', data: body);
  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-doctor/reports');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final schoolDoctorRepositoryProvider = Provider<SchoolDoctorRepository>((ref) => SchoolDoctorRepository(ref.watch(dioProvider)));
