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
        dueDate: json['dueDate']?.toString(),
        admissionNo: json['admissionNo']?.toString(),
        studentType: json['studentType']?.toString(),
        feeCategory: json['feeCategory']?.toString(),
        installmentLabel: json['installmentLabel']?.toString(),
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

  Future<Map<String, dynamic>> updateFeeStructure(String id, Map<String, dynamic> body) async {
    final response = await _dio.patch<Map<String, dynamic>>('/api/v1/finance/fee-structures/$id', data: body);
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

  Future<Map<String, dynamic>> upsertAccount(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/finance/accounts', data: body);
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> decideAdjustment(
    String adjustmentId, {
    required bool approve,
    String? reason,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/adjustments/$adjustmentId/decide',
      data: {'approve': approve, if (reason != null) 'reason': reason},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> exportReceiptPdf(
    String invoiceId, {
    String? paymentId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/finance/invoices/$invoiceId/receipt-pdf',
      queryParameters: {
        if (paymentId != null && paymentId.isNotEmpty) 'paymentId': paymentId,
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> getFinancialStatements() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/accounting/statements');
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> getConsolidatedStatements({String? schoolIds}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/accounting/consolidated',
      queryParameters: {
        if (schoolIds != null && schoolIds.trim().isNotEmpty) 'schoolIds': schoolIds.trim(),
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listBudgets() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/accounting/budgets');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> upsertBudget(Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>('/api/v1/accounting/budgets', data: body);
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listFiscalPeriods() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/accounting/periods');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> closeFiscalPeriod({
    required String periodKey,
    required String startDate,
    required String endDate,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/accounting/periods/close',
      data: {
        'periodKey': periodKey,
        'startDate': startDate,
        'endDate': endDate,
        if (notes != null) 'notes': notes,
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> reopenFiscalPeriod({
    required String periodKey,
    String? reason,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/accounting/periods/reopen',
      data: {'periodKey': periodKey, if (reason != null) 'reason': reason},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> getStatutoryReturns({String format = 'csv'}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/accounting/statutory-returns',
      queryParameters: {'format': format},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> getStatutoryEft({String format = 'csv'}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/accounting/statutory-eft',
      queryParameters: {'format': format},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> getArAgingReport({String? asOfDate}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/finance/ar-aging',
      queryParameters: {
        if (asOfDate != null && asOfDate.isNotEmpty) 'asOfDate': asOfDate,
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> sendOverdueReminders({String? asOfDate}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/ar-aging/remind',
      data: {if (asOfDate != null && asOfDate.isNotEmpty) 'asOfDate': asOfDate},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listCashCloseouts() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/cash-closeouts');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> submitCashCloseout({
    required double countedCashTzs,
    String? date,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/cash-closeouts',
      data: {
        'countedCashTzs': countedCashTzs,
        if (date != null && date.isNotEmpty) 'date': date,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> decideCashCloseout(
    String closeoutId, {
    required bool approve,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/cash-closeouts/$closeoutId/decide',
      data: {'approve': approve, if (notes != null) 'notes': notes},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<List<Map<String, dynamic>>> listCreditRefunds() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/finance/credits-refunds');
    return (response.data?['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> requestCreditRefund({
    required String studentId,
    required String creditType,
    required double amountTzs,
    required String reason,
    String? targetStudentId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/credits-refunds',
      data: {
        'studentId': studentId,
        'creditType': creditType,
        'amountTzs': amountTzs,
        'reason': reason,
        if (targetStudentId != null && targetStudentId.isNotEmpty) 'targetStudentId': targetStudentId,
      },
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> decideCreditRefund(
    String creditRefundId, {
    required bool approve,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/finance/credits-refunds/$creditRefundId/decide',
      data: {'approve': approve, if (notes != null) 'notes': notes},
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }

  Future<Map<String, dynamic>> disposeAsset(String assetId, Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/accounting/assets/$assetId/dispose',
      data: body,
    );
    return Map<String, dynamic>.from(response.data ?? {});
  }
}

final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => FinanceRepository(ref.watch(dioProvider)),
);
