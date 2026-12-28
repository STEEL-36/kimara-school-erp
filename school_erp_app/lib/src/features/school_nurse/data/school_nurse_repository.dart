import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolNurseRepository {
  const SchoolNurseRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listProfiles() async => _items('/api/v1/school-nurse/profiles');
  Future<List<Map<String, dynamic>>> listVisits() async => _items('/api/v1/school-nurse/visits');
  Future<void> registerVisit(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/visits', data: body);
  Future<void> closeVisit(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/visits/close', data: body);
  Future<List<Map<String, dynamic>>> listSickBay() async => _items('/api/v1/school-nurse/sick-bay');
  Future<void> admitSickBay(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/sick-bay', data: body);
  Future<List<Map<String, dynamic>>> listMedicationInventory() async => _items('/api/v1/school-nurse/medication/inventory');
  Future<List<Map<String, dynamic>>> listMedicationAdmin() async => _items('/api/v1/school-nurse/medication/administration');
  Future<void> administerMedication(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/medication/administration', data: body);
  Future<List<Map<String, dynamic>>> listChronicConditions() async => _items('/api/v1/school-nurse/chronic-conditions');
  Future<List<Map<String, dynamic>>> listReferrals() async => _items('/api/v1/school-nurse/referrals');
  Future<void> draftReferral(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/referrals', data: body);
  Future<List<Map<String, dynamic>>> listMedicalLeave() async => _items('/api/v1/school-nurse/medical-leave');
  Future<void> draftMedicalLeave(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/medical-leave', data: body);
  Future<List<Map<String, dynamic>>> listEmergencies() async => _items('/api/v1/school-nurse/emergencies');
  Future<void> recordEmergency(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/emergencies', data: body);
  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/school-nurse/communications');
  Future<void> notifyParent(Map<String, dynamic> body) async => _dio.post('/api/v1/school-nurse/communications', data: body);
  Future<Map<String, dynamic>> loadDailyLog() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-nurse/daily-log');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final schoolNurseRepositoryProvider = Provider<SchoolNurseRepository>((ref) => SchoolNurseRepository(ref.watch(dioProvider)));
