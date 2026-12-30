import 'dart:convert';
import 'dart:math' as math;

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';

class FinanceService {
  FinanceService(this._repository, {StudentRepository? students}) : _students = students;
  final FinanceRepository _repository;
  final StudentRepository? _students;

  Future<List<InvoiceSummary>> listInvoices({String? parentUserId, String? schoolId}) {
    if (parentUserId != null && parentUserId.isNotEmpty) {
      return _repository.listInvoicesForParent(parentUserId);
    }
    if (schoolId != null && schoolId.isNotEmpty) {
      return _repository.listInvoicesForSchool(schoolId);
    }
    return _repository.listInvoices();
  }

  Future<List<Map<String, dynamic>>> listPaymentsForStudent(String studentId) =>
      _repository.listPaymentsForStudent(studentId);

  Future<List<Map<String, dynamic>>> listPaymentsForSchool(
    String schoolId, {
    String? date,
    String? method,
  }) =>
      _repository.listPaymentsForSchool(schoolId, date: date, method: method);

  Future<Map<String, dynamic>> dailyCashCollectionReport(String schoolId, {String? date}) =>
      _repository.dailyCashCollectionReport(schoolId, date: date);

  Future<Map<String, dynamic>> registerPayment({
    required String invoiceId,
    required double amount,
    required String method,
    required String receiverUserId,
    required String schoolId,
    required String actorUserId,
    String? restrictToParentUserId,
    String? controlNumber,
    String? bankReference,
  }) async {
    if (restrictToParentUserId != null && restrictToParentUserId.isNotEmpty) {
      final owned = await _repository.listInvoicesForParent(restrictToParentUserId);
      if (!owned.any((invoice) => invoice.id == invoiceId)) {
        throw StateError('Invoice not found or not accessible');
      }
    }
    return _repository.registerPayment(
      invoiceId: invoiceId,
      amount: amount,
      method: method,
      receiverUserId: receiverUserId,
      schoolId: schoolId,
      actorUserId: actorUserId,
      controlNumber: controlNumber,
      bankReference: bankReference,
    );
  }

  /// Pays an installment using the student's permanent bank control number, allocating across open invoices.
  Future<Map<String, dynamic>> payByControlNumber({
    required String schoolId,
    required String controlNumber,
    required double amount,
    required String receiverUserId,
    required String actorUserId,
    String method = 'BANK',
    String? bankReference,
  }) async {
    final trimmedCtrl = controlNumber.trim();
    if (trimmedCtrl.isEmpty) throw StateError('controlNumber is required');
    if (amount <= 0) throw StateError('amount must be positive');

    final trimmedRef = bankReference?.trim();
    if (trimmedRef != null &&
        trimmedRef.isNotEmpty &&
        await _repository.hasBankReference(schoolId, trimmedRef)) {
      throw StateError('Duplicate bank reference: $trimmedRef');
    }

    String? studentId;
    String studentName = '';
    String admissionNo = '';

    final student = await _students?.findStudentByControlNumber(schoolId, trimmedCtrl);
    if (student != null) {
      studentId = student.id;
      studentName = student.fullName;
      admissionNo = student.admissionNo;
    }

    final allInvoices = await _repository.listInvoicesForSchool(schoolId);
    if (studentId == null) {
      final byInvoiceCtrl = allInvoices
          .where((i) => (i.bankControlNumber ?? '').trim().toUpperCase() == trimmedCtrl.toUpperCase())
          .firstOrNull;
      if (byInvoiceCtrl != null) {
        studentId = byInvoiceCtrl.studentId;
        studentName = byInvoiceCtrl.studentName;
      }
    }

    if (studentId == null) {
      throw StateError('No student found for bank control number "$trimmedCtrl"');
    }

    final studentInvoices = allInvoices.where((i) => i.studentId == studentId).toList();
    if (studentInvoices.isEmpty) {
      throw StateError('Student $studentName has no fee invoice to credit');
    }

    final openInvoices = studentInvoices.where((i) => i.amountDue - i.amountPaid > 0.009).toList();
    final allocations = <Map<String, dynamic>>[];
    var remaining = amount;

    for (var i = 0; i < openInvoices.length && remaining > 0.009; i++) {
      final inv = openInvoices[i];
      final balance = math.max(0.0, inv.amountDue - inv.amountPaid);
      final isLastOpen = i == openInvoices.length - 1;
      final apply = isLastOpen ? remaining : math.min(remaining, balance);
      final refForSlot = (trimmedRef != null && trimmedRef.isNotEmpty)
          ? (openInvoices.length > 1 && i > 0 ? '$trimmedRef-${i + 1}' : trimmedRef)
          : null;
      final rec = await _repository.registerPayment(
        invoiceId: inv.id,
        amount: apply,
        method: method,
        receiverUserId: receiverUserId,
        schoolId: schoolId,
        actorUserId: actorUserId,
        controlNumber: trimmedCtrl,
        bankReference: refForSlot,
      );
      allocations.add(rec);
      remaining = double.parse((remaining - apply).toStringAsFixed(2));
    }

    if (allocations.isEmpty) {
      // All existing invoices already paid: credit the latest invoice so full installment is tracked.
      final target = studentInvoices.first;
      final rec = await _repository.registerPayment(
        invoiceId: target.id,
        amount: remaining,
        method: method,
        receiverUserId: receiverUserId,
        schoolId: schoolId,
        actorUserId: actorUserId,
        controlNumber: trimmedCtrl,
        bankReference: trimmedRef,
      );
      allocations.add(rec);
    }

    return {
      'studentId': studentId,
      'studentName': studentName,
      if (admissionNo.isNotEmpty) 'admissionNo': admissionNo,
      'controlNumber': trimmedCtrl,
      'totalAppliedTzs': amount,
      'method': method.trim().toUpperCase(),
      if (trimmedRef != null && trimmedRef.isNotEmpty) 'bankReference': trimmedRef,
      'allocations': allocations,
    };
  }

  Future<List<Map<String, dynamic>>> listStatementImports(String schoolId) =>
      _repository.listStatementImports(schoolId);

  Future<Map<String, dynamic>> importBankStatementInstallments({
    required String schoolId,
    required String actorUserId,
    String fileName = 'statement.csv',
    String? fileBase64,
    List<Map<String, dynamic>>? lines,
  }) async {
    final rows = lines != null && lines.isNotEmpty
        ? lines
        : _parseStatementFile(fileName: fileName, fileBase64: fileBase64 ?? '');
    if (rows.isEmpty) {
      throw ArgumentError('No statement rows found in upload');
    }

    var postedCount = 0;
    var duplicateCount = 0;
    var unmatchedCount = 0;
    var totalPostedTzs = 0.0;
    final items = <Map<String, dynamic>>[];

    for (var i = 0; i < rows.length; i++) {
      final raw = rows[i];
      final ctrl = _pickString(raw, const [
        'controlNumber',
        'control_number',
        'controlNo',
        'control_no',
        'bankControlNumber',
        'account',
      ]);
      final amt = _pickDouble(raw, const ['amountTzs', 'amount_tzs', 'amount', 'credit', 'paid']);
      final ref = _pickString(raw, const [
        'bankReference',
        'bank_reference',
        'reference',
        'ref',
        'txnRef',
        'txn_ref',
        'receipt',
      ]);
      final method = _pickString(raw, const ['method', 'channel']) ?? 'BANK';

      if (ctrl == null || ctrl.isEmpty || amt <= 0) {
        unmatchedCount++;
        items.add({
          'row': i + 1,
          'controlNumber': ctrl ?? '',
          'amountTzs': amt,
          'bankReference': ref ?? '',
          'status': 'UNMATCHED',
          'reason': 'Missing control number or positive amount',
        });
        continue;
      }

      if (ref != null && ref.isNotEmpty && await _repository.hasBankReference(schoolId, ref)) {
        duplicateCount++;
        items.add({
          'row': i + 1,
          'controlNumber': ctrl,
          'amountTzs': amt,
          'bankReference': ref,
          'status': 'DUPLICATE_SKIPPED',
          'reason': 'Bank reference already posted',
        });
        continue;
      }

      try {
        final applied = await payByControlNumber(
          schoolId: schoolId,
          controlNumber: ctrl,
          amount: amt,
          method: method,
          bankReference: ref,
          receiverUserId: actorUserId,
          actorUserId: actorUserId,
        );
        postedCount++;
        totalPostedTzs += amt;
        items.add({
          'row': i + 1,
          'controlNumber': ctrl,
          'studentId': applied['studentId'],
          'studentName': applied['studentName'],
          'amountTzs': amt,
          'bankReference': ref ?? '',
          'status': 'POSTED',
        });
      } on StateError catch (e) {
        unmatchedCount++;
        items.add({
          'row': i + 1,
          'controlNumber': ctrl,
          'amountTzs': amt,
          'bankReference': ref ?? '',
          'status': 'UNMATCHED',
          'reason': e.message,
        });
      }
    }

    return _repository.recordStatementImport({
      'schoolId': schoolId,
      'importedBy': actorUserId,
      'fileName': fileName,
      'totalRows': rows.length,
      'postedCount': postedCount,
      'duplicateCount': duplicateCount,
      'unmatchedCount': unmatchedCount,
      'totalPostedTzs': totalPostedTzs,
      'items': items,
    });
  }

  List<Map<String, dynamic>> _parseStatementFile({
    required String fileName,
    required String fileBase64,
  }) {
    final trimmed = fileBase64.trim();
    if (trimmed.isEmpty) return const [];
    final bytes = base64Decode(trimmed);
    if (fileName.toLowerCase().endsWith('.xlsx')) {
      final book = Excel.decodeBytes(bytes);
      final sheet = book.tables.values.first;
      if (sheet.rows.isEmpty) return const [];
      final headers = sheet.rows.first.map((c) => _normalizeKey(c?.value?.toString() ?? '')).toList();
      final out = <Map<String, dynamic>>[];
      for (var r = 1; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        final map = <String, dynamic>{};
        for (var c = 0; c < headers.length && c < row.length; c++) {
          if (headers[c].isEmpty) continue;
          map[headers[c]] = row[c]?.value?.toString().trim() ?? '';
        }
        if (map.values.any((v) => '$v'.isNotEmpty)) out.add(map);
      }
      return out;
    }

    final text = utf8.decode(bytes, allowMalformed: true);
    final rawLines = text.split(RegExp(r'\r?\n')).where((l) => l.trim().isNotEmpty).toList();
    if (rawLines.length < 2) return const [];
    final headers = rawLines.first.split(',').map((h) => _normalizeKey(h.replaceAll('"', ''))).toList();
    final out = <Map<String, dynamic>>[];
    for (var i = 1; i < rawLines.length; i++) {
      final cols = rawLines[i].split(',').map((v) => v.replaceAll('"', '').trim()).toList();
      final map = <String, dynamic>{};
      for (var c = 0; c < headers.length && c < cols.length; c++) {
        if (headers[c].isEmpty) continue;
        map[headers[c]] = cols[c];
      }
      if (map.values.any((v) => '$v'.isNotEmpty)) out.add(map);
    }
    return out;
  }

  String _normalizeKey(String key) => key.trim().replaceAll(RegExp(r'[\s\-_]+'), '').toLowerCase();

  String? _pickString(Map<String, dynamic> map, List<String> candidates) {
    final normalized = <String, dynamic>{
      for (final e in map.entries) _normalizeKey(e.key): e.value,
    };
    for (final c in candidates) {
      final v = normalized[_normalizeKey(c)]?.toString().trim();
      if (v != null && v.isNotEmpty) return v;
    }
    return null;
  }

  double _pickDouble(Map<String, dynamic> map, List<String> candidates) {
    final raw = _pickString(map, candidates) ?? '';
    final cleaned = raw.replaceAll(',', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  Future<Map<String, dynamic>> requestPaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required String reason,
  }) =>
      _repository.requestPaymentVoid(
        paymentId: paymentId,
        schoolId: schoolId,
        actorUserId: actorUserId,
        reason: reason,
      );

  Future<Map<String, dynamic>> decidePaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required bool approve,
    String? reason,
  }) =>
      _repository.decidePaymentVoid(
        paymentId: paymentId,
        schoolId: schoolId,
        actorUserId: actorUserId,
        approve: approve,
        reason: reason,
      );

  Future<List<Map<String, dynamic>>> listAccounts(String schoolId) =>
      _repository.listAccounts(schoolId);

  Future<Map<String, dynamic>> postPayrollJournal({
    required String schoolId,
    required String payrollRunId,
    required String periodLabel,
    required double totalGross,
    required double totalNet,
    required String actorUserId,
  }) =>
      _repository.postPayrollJournal(
        schoolId: schoolId,
        payrollRunId: payrollRunId,
        periodLabel: periodLabel,
        totalGross: totalGross,
        totalNet: totalNet,
        actorUserId: actorUserId,
      );

  Future<List<Map<String, dynamic>>> listJournalEntries(String schoolId) =>
      _repository.listJournalEntries(schoolId);
}
