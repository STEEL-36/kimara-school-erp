import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class FinanceRepository {
  const FinanceRepository(this._dio);
  final Dio _dio;

  Future<List<Invoice>> listInvoices() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/invoices');
    final raw = (response.data?['items'] as List<dynamic>? ?? []);
    return raw.map((item) {
      final json = item as Map<String, dynamic>;
      return Invoice(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        invoiceNo: json['invoiceNo'] as String? ?? '',
        amountDue: ((json['amountDue'] as num?) ?? 0).toDouble(),
        amountPaid: ((json['amountPaid'] as num?) ?? 0).toDouble(),
        status: json['status'] as String? ?? '',
        bankControlNumber: json['bankControlNumber']?.toString(),
      );
    }).toList();
  }

  Future<Map<String, dynamic>> payByControlNumber({
    required String controlNumber,
    required double amount,
    String method = 'BANK',
    String? bankReference,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/payments/by-control-number',
      data: {
        'controlNumber': controlNumber.trim(),
        'amount': amount,
        'method': method,
        if (bankReference != null && bankReference.trim().isNotEmpty)
          'bankReference': bankReference.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> importBankStatement({
    required String fileName,
    required String fileBase64,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/bank-statements/import',
      data: {'fileName': fileName, 'fileBase64': fileBase64},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> assignStudentControlNumber({
    required String studentId,
    required String bankControlNumber,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/students/$studentId/control-number',
      data: {'bankControlNumber': bankControlNumber.trim()},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listFeeStructures() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/fee-structures');
    final raw = response.data?['items'] as List<dynamic>? ?? response.data?['feeStructures'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createFeeStructure(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/finance/fee-structures', data: body);
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> registerPayment({
    required String invoiceId,
    required double amount,
    required String method,
    String? controlNumber,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/payments',
      data: {
        'invoiceId': invoiceId,
        'amount': amount,
        'method': method,
        if (controlNumber != null && controlNumber.trim().isNotEmpty) 'controlNumber': controlNumber.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listAdjustments() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/adjustments');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> saveAdjustment(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/finance/adjustments', data: body);
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listJournalEntries() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/journal-entries');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> listBillingRuns() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/billing-runs');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> listAccounts() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/accounts');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> runBillingRun(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/finance/billing-runs', data: body);
    return Map<String, dynamic>.from(response.data ?? {});
  }
}

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(dioProvider)),
);
