import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolSecretaryRepository {
  const SchoolSecretaryRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listStudents() async => _items('/api/v1/school-secretary/students');
  Future<List<Map<String, dynamic>>> listStaff() async => _items('/api/v1/school-secretary/staff');
  Future<List<Map<String, dynamic>>> listCorrespondence() async => _items('/api/v1/school-secretary/correspondence');
  Future<List<Map<String, dynamic>>> listMeetings() async => _items('/api/v1/school-secretary/meetings');
  Future<List<Map<String, dynamic>>> listVisitors() async => _items('/api/v1/school-secretary/visitors');
  Future<List<Map<String, dynamic>>> listDocuments() async => _items('/api/v1/school-secretary/documents');
  Future<List<Map<String, dynamic>>> listCertificates() async => _items('/api/v1/school-secretary/certificates');
  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/school-secretary/communications');
  Future<List<Map<String, dynamic>>> listAdmissions() async => _items('/api/v1/school-secretary/admissions');

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-secretary/reports');
    return r.data ?? {};
  }

  Future<void> updateStudentContact(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/students/contact', data: body);
  }

  Future<void> recordCorrespondence(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/correspondence', data: body);
  }

  Future<void> scheduleMeeting(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/meetings', data: body);
  }

  Future<void> registerVisitor(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/visitors', data: body);
  }

  Future<void> exitVisitor(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/visitors/exit', data: body);
  }

  Future<void> uploadDocument(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/documents', data: body);
  }

  Future<void> createCertificate(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/certificates', data: body);
  }

  Future<void> submitCertificateForApproval(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/certificates/submit', data: body);
  }

  Future<void> sendCommunication(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/communications', data: body);
  }

  Future<void> updateAdmission(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/school-secretary/admissions', data: body);
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final schoolSecretaryRepositoryProvider = Provider<SchoolSecretaryRepository>(
  (ref) => SchoolSecretaryRepository(ref.watch(dioProvider)),
);
