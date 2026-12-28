import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class ClassTeacherRepository {
  const ClassTeacherRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/dashboard');
    return response.data ?? {};
  }

  Future<ClassTeacherAssignment?> fetchAssignment() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/assignment');
    final data = response.data;
    if (data == null || data.isEmpty) return null;
    return ClassTeacherAssignment.fromJson(data);
  }

  Future<List<ClassStudent>> listStudents() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/students');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => ClassStudent.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> saveAttendance(Map<String, String> marks) async {
    await _dio.post('/api/v1/class-teacher/attendance', data: {'marks': marks});
  }

  Future<List<ClassDisciplineRecord>> listDiscipline() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/discipline');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => ClassDisciplineRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ClassDisciplineRecord> createDiscipline(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/class-teacher/discipline', data: body);
    return ClassDisciplineRecord.fromJson(response.data ?? {});
  }

  Future<List<ReportCardRemark>> listRemarks() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/remarks');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => ReportCardRemark.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ReportCardRemark> saveRemark(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/class-teacher/remarks', data: body);
    return ReportCardRemark.fromJson(response.data ?? {});
  }

  Future<void> submitRemarksForApproval() async {
    await _dio.post('/api/v1/class-teacher/remarks/submit');
  }

  Future<List<PromotionRecommendation>> listPromotions() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/promotions');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => PromotionRecommendation.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<PromotionRecommendation> createPromotion(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/class-teacher/promotions', data: body);
    return PromotionRecommendation.fromJson(response.data ?? {});
  }

  Future<List<ParentNotice>> listNotices() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/notices');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => ParentNotice.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ParentNotice> sendNotice(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/class-teacher/notices', data: body);
    return ParentNotice.fromJson(response.data ?? {});
  }

  Future<List<WelfareCase>> listWelfare() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/welfare');
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => WelfareCase.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<WelfareCase> createWelfare(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/class-teacher/welfare', data: body);
    return WelfareCase.fromJson(response.data ?? {});
  }

  Future<Map<String, dynamic>> loadAnalytics() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/class-teacher/analytics');
    return response.data ?? {};
  }
}

final classTeacherRepositoryProvider = Provider<ClassTeacherRepository>(
  (ref) => ClassTeacherRepository(ref.watch(dioProvider)),
);
