import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class PrintingOfficerRepository {
  const PrintingOfficerRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listJobs({String? status}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/printing-officer/jobs',
      queryParameters: status != null ? {'status': status} : null,
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listPrinters() async => _items('/api/v1/printing-officer/printers');
  Future<List<Map<String, dynamic>>> listInventory() async => _items('/api/v1/printing-officer/inventory');
  Future<List<Map<String, dynamic>>> listScans() async => _items('/api/v1/printing-officer/scans');
  Future<List<Map<String, dynamic>>> listLogs() async => _items('/api/v1/printing-officer/logs');

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/printing-officer/reports');
    return r.data ?? {};
  }

  Future<void> completeJob(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/printing-officer/jobs/complete', data: body);
  }

  Future<void> markJobFailed(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/printing-officer/jobs/fail', data: body);
  }

  Future<void> archiveScan(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/printing-officer/scans', data: body);
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final printingOfficerRepositoryProvider = Provider<PrintingOfficerRepository>(
  (ref) => PrintingOfficerRepository(ref.watch(dioProvider)),
);
