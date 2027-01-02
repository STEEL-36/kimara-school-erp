import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/simple_pdf.dart';

class FinanceService {
  FinanceService(this._repository, {StudentRepository? students}) : _students = students;
  final FinanceRepository _repository;
  final StudentRepository? _students;
  Future<void> Function(String schoolId, String isoDate)? _assertOpenPeriod;
  MessageDeliveryService? _messageDelivery;
  SchoolBrandingService? _branding;

  void bindFiscalPeriodGuard(Future<void> Function(String schoolId, String isoDate)? guard) {
    _assertOpenPeriod = guard;
  }

  void bindMessageDelivery(MessageDeliveryService? service) {
    _messageDelivery = service;
  }

  void bindBrandingService(SchoolBrandingService? service) {
    _branding = service;
  }

  Future<void> _checkOpenPeriod(String schoolId, [String? isoDate]) async {
    if (_assertOpenPeriod == null) return;
    final day = (isoDate ?? '').trim().isNotEmpty
        ? isoDate!.trim()
        : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    await _assertOpenPeriod!(schoolId, day);
  }

  Future<List<InvoiceSummary>> listInvoices({
    String? parentUserId,
    String? schoolId,
    String? query,
  }) async {
    final List<InvoiceSummary> raw;
    if (parentUserId != null && parentUserId.isNotEmpty) {
      raw = await _repository.listInvoicesForParent(parentUserId);
    } else if (schoolId != null && schoolId.isNotEmpty) {
      raw = await _repository.listInvoicesForSchool(schoolId);
    } else {
      raw = await _repository.listInvoices();
    }

    final enriched = <InvoiceSummary>[];
    final studentCache = <String, dynamic>{};
    for (final inv in raw) {
      var item = inv;
      final needsEnrich = (item.admissionNo == null || item.admissionNo!.isEmpty) ||
          (item.studentType == null || item.studentType!.isEmpty) ||
          (item.bankControlNumber == null || item.bankControlNumber!.isEmpty);
      if (needsEnrich && _students != null && item.studentId.isNotEmpty) {
        final student = studentCache.containsKey(item.studentId)
            ? studentCache[item.studentId]
            : (studentCache[item.studentId] = await _students.getStudent(item.studentId));
        if (student != null) {
          item = item.copyWith(
            admissionNo: (item.admissionNo?.isNotEmpty == true) ? item.admissionNo : student.admissionNo,
            studentType: (item.studentType?.isNotEmpty == true) ? item.studentType : student.studentType,
            bankControlNumber: (item.bankControlNumber?.isNotEmpty == true)
                ? item.bankControlNumber
                : student.bankControlNumber,
          );
        }
      }
      enriched.add(item);
    }

    final q = (query ?? '').trim().toLowerCase();
    if (q.isEmpty) return enriched;
    return enriched.where((inv) {
      return inv.studentName.toLowerCase().contains(q) ||
          (inv.admissionNo ?? '').toLowerCase().contains(q) ||
          inv.invoiceNo.toLowerCase().contains(q) ||
          (inv.bankControlNumber ?? '').toLowerCase().contains(q) ||
          (inv.installmentLabel ?? '').toLowerCase().contains(q) ||
          (inv.feeCategory ?? '').toLowerCase().contains(q);
    }).toList();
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
    String? paymentDate,
  }) async {
    await _checkOpenPeriod(schoolId, paymentDate);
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
    String? paymentDate,
  }) async {
    await _checkOpenPeriod(schoolId, paymentDate);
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
    String? statementDate,
  }) async {
    await _checkOpenPeriod(schoolId, statementDate);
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
  }) async {
    await _checkOpenPeriod(schoolId);
    return _repository.decidePaymentVoid(
      paymentId: paymentId,
      schoolId: schoolId,
      actorUserId: actorUserId,
      approve: approve,
      reason: reason,
    );
  }

  Future<List<Map<String, dynamic>>> listAccounts(String schoolId) =>
      _repository.listAccounts(schoolId);

  Future<Map<String, dynamic>> upsertAccount({
    required String schoolId,
    required String code,
    required String name,
    required String type,
    required String normalBalance,
    bool isActive = true,
  }) =>
      _repository.upsertAccount(
        schoolId: schoolId,
        code: code,
        name: name,
        type: type,
        normalBalance: normalBalance,
        isActive: isActive,
      );

  Future<Map<String, dynamic>> arAgingReport(String schoolId, {String? asOfDate}) async {
    final todayStr = (asOfDate ?? '').trim().isNotEmpty
        ? asOfDate!.trim().substring(0, 10)
        : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final refDate = DateTime.tryParse(todayStr) ?? DateTime.now().toUtc();
    final invoices = await _repository.listInvoicesForSchool(schoolId);

    var currentTzs = 0.0;
    var days1to30Tzs = 0.0;
    var days31to60Tzs = 0.0;
    var days61to90Tzs = 0.0;
    var days90PlusTzs = 0.0;
    var overdueCount = 0;
    final items = <Map<String, dynamic>>[];

    for (final inv in invoices) {
      final balance = double.parse(math.max(0.0, inv.amountDue - inv.amountPaid).toStringAsFixed(2));
      if (balance <= 0.01) continue;
      final parsedDue = inv.dueDate != null && inv.dueDate!.isNotEmpty
          ? DateTime.tryParse(inv.dueDate!.substring(0, math.min(10, inv.dueDate!.length)))
          : null;
      final daysOverdue = parsedDue == null ? 0 : math.max(0, refDate.difference(parsedDue).inDays);
      String bucket;
      if (daysOverdue <= 0) {
        bucket = 'current';
        currentTzs += balance;
      } else if (daysOverdue <= 30) {
        bucket = 'days1to30';
        days1to30Tzs += balance;
        overdueCount++;
      } else if (daysOverdue <= 60) {
        bucket = 'days31to60';
        days31to60Tzs += balance;
        overdueCount++;
      } else if (daysOverdue <= 90) {
        bucket = 'days61to90';
        days61to90Tzs += balance;
        overdueCount++;
      } else {
        bucket = 'days90Plus';
        days90PlusTzs += balance;
        overdueCount++;
      }
      items.add({
        'invoiceId': inv.id,
        'invoiceNo': inv.invoiceNo,
        'studentId': inv.studentId,
        'studentName': inv.studentName,
        'amountDueTzs': inv.amountDue,
        'amountPaidTzs': inv.amountPaid,
        'balanceTzs': balance,
        'dueDate': inv.dueDate ?? '',
        'daysOverdue': daysOverdue,
        'bucket': bucket,
        if (inv.bankControlNumber != null) 'bankControlNumber': inv.bankControlNumber,
      });
    }

    items.sort((a, b) => (b['daysOverdue'] as int).compareTo(a['daysOverdue'] as int));
    final totalOutstanding = currentTzs + days1to30Tzs + days31to60Tzs + days61to90Tzs + days90PlusTzs;
    return {
      'schoolId': schoolId,
      'asOfDate': todayStr,
      'totalOutstandingTzs': double.parse(totalOutstanding.toStringAsFixed(2)),
      'openInvoicesCount': items.length,
      'overdueCount': overdueCount,
      'buckets': {
        'current': double.parse(currentTzs.toStringAsFixed(2)),
        'days1to30': double.parse(days1to30Tzs.toStringAsFixed(2)),
        'days31to60': double.parse(days31to60Tzs.toStringAsFixed(2)),
        'days61to90': double.parse(days61to90Tzs.toStringAsFixed(2)),
        'days90Plus': double.parse(days90PlusTzs.toStringAsFixed(2)),
      },
      'items': items,
    };
  }

  Future<Map<String, dynamic>> sendOverdueReminders(
    String schoolId, {
    required String actorUserId,
    String? asOfDate,
  }) async {
    final aging = await arAgingReport(schoolId, asOfDate: asOfDate);
    final overdueItems = ((aging['items'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((i) => (i['daysOverdue'] as int? ?? 0) > 0)
        .toList();

    var remindedCount = 0;
    var failedCount = 0;
    final dispatches = <Map<String, dynamic>>[];

    for (final item in overdueItems) {
      final studentId = '${item['studentId'] ?? ''}';
      final student = await _students?.getStudent(studentId);
      final phone = (student?.guardianPhone ?? student?.motherPhone ?? student?.fatherPhone ?? '').trim();
      final email = (student?.guardianEmail ?? student?.motherEmail ?? student?.fatherEmail ?? '').trim();
      final recipient = phone.isNotEmpty ? phone : (email.isNotEmpty ? email : 'guardian:$studentId');
      final channel = phone.isNotEmpty ? 'SMS' : (email.isNotEmpty ? 'EMAIL' : 'SMS');
      final subject = 'Overdue School Fee Reminder (${item['invoiceNo']})';
      final body = 'Dear Parent/Guardian of ${item['studentName']}, fee invoice ${item['invoiceNo']} '
          'has an overdue balance of TZS ${(item['balanceTzs'] as num).toStringAsFixed(0)} '
          '(${item['daysOverdue']} days overdue).'
          '${item['bankControlNumber'] != null ? ' Control No: ${item['bankControlNumber']}.' : ''}';

      if (_messageDelivery != null) {
        final delivery = await _messageDelivery!.send(
          schoolId: schoolId,
          channel: channel,
          recipient: recipient,
          subject: subject,
          body: body,
          data: {'studentId': studentId, 'invoiceId': item['invoiceId']},
        );
        if (delivery['status'] == 'FAILED') {
          failedCount++;
        } else {
          remindedCount++;
        }
        dispatches.add({
          'studentId': studentId,
          'studentName': item['studentName'],
          'invoiceNo': item['invoiceNo'],
          'channel': channel,
          'recipient': recipient,
          'status': delivery['status'],
        });
      } else {
        remindedCount++;
        dispatches.add({
          'studentId': studentId,
          'studentName': item['studentName'],
          'invoiceNo': item['invoiceNo'],
          'channel': channel,
          'recipient': recipient,
          'status': 'QUEUED',
        });
      }
    }

    return {
      'schoolId': schoolId,
      'triggeredBy': actorUserId,
      'overdueCount': overdueItems.length,
      'remindedCount': remindedCount,
      'failedCount': failedCount,
      'reminders': dispatches,
    };
  }

  Future<Map<String, dynamic>> submitCashCloseout({
    required String schoolId,
    required String cashierId,
    required double countedCashTzs,
    String? date,
    String? notes,
  }) async {
    await _checkOpenPeriod(schoolId, date);
    return _repository.submitCashCloseout(
      schoolId: schoolId,
      cashierId: cashierId,
      countedCashTzs: countedCashTzs,
      date: date,
      notes: notes,
    );
  }

  Future<List<Map<String, dynamic>>> listCashCloseouts(String schoolId) =>
      _repository.listCashCloseouts(schoolId);

  Future<Map<String, dynamic>> decideCashCloseout({
    required String schoolId,
    required String closeoutId,
    required String actorUserId,
    required bool approve,
    String? notes,
  }) async {
    await _checkOpenPeriod(schoolId);
    return _repository.decideCashCloseout(
      schoolId: schoolId,
      closeoutId: closeoutId,
      actorUserId: actorUserId,
      approve: approve,
      notes: notes,
    );
  }

  Future<Map<String, dynamic>> requestCreditRefund({
    required String schoolId,
    required String studentId,
    required String creditType,
    required double amountTzs,
    required String reason,
    required String actorUserId,
    String? targetStudentId,
  }) =>
      _repository.requestCreditRefund(
        schoolId: schoolId,
        studentId: studentId,
        creditType: creditType,
        amountTzs: amountTzs,
        reason: reason,
        actorUserId: actorUserId,
        targetStudentId: targetStudentId,
      );

  Future<List<Map<String, dynamic>>> listCreditRefunds(String schoolId) =>
      _repository.listCreditRefunds(schoolId);

  Future<Map<String, dynamic>> decideCreditRefund({
    required String schoolId,
    required String creditRefundId,
    required String actorUserId,
    required bool approve,
    String? notes,
  }) async {
    await _checkOpenPeriod(schoolId);
    return _repository.decideCreditRefund(
      schoolId: schoolId,
      creditRefundId: creditRefundId,
      actorUserId: actorUserId,
      approve: approve,
      notes: notes,
    );
  }

  Future<Map<String, dynamic>> exportReceiptPdf({
    required String schoolId,
    required String invoiceId,
    String? paymentId,
  }) async {
    final invoices = await _repository.listInvoicesForSchool(schoolId);
    final invoice = invoices.where((i) => i.id == invoiceId).firstOrNull;
    if (invoice == null) throw StateError('Invoice not found: $invoiceId');

    Map<String, dynamic>? payment;
    if (paymentId != null && paymentId.trim().isNotEmpty) {
      payment = await _repository.findPaymentById(schoolId, paymentId.trim());
    }
    if (payment == null) {
      final studentPayments = await _repository.listPaymentsForStudent(invoice.studentId);
      payment = studentPayments
          .where((p) => p['invoiceId'] == invoiceId && '${p['status'] ?? 'POSTED'}' != 'VOIDED')
          .firstOrNull;
    }

    final letterhead = _branding != null
        ? await _branding!.buildLetterhead(schoolId)
        : ExportLetterhead.defaults(schoolName: Institution.genericSchoolFallback);

    final receiptNo = payment?['id']?.toString() ?? 'RCPT-${invoice.invoiceNo}';
    final paidAmt = ((payment?['amount'] as num?)?.toDouble()) ?? invoice.amountPaid;
    final balance = math.max(0.0, invoice.amountDue - invoice.amountPaid);

    final pdfBytes = SimplePdf(
      title: 'OFFICIAL FEE RECEIPT',
      letterhead: letterhead,
      lines: [
        'Receipt No: $receiptNo',
        'Invoice No: ${invoice.invoiceNo}',
        'Student Name: ${invoice.studentName}',
        'Student ID: ${invoice.studentId}',
        'Control Number: ${payment?['controlNumber'] ?? invoice.bankControlNumber ?? 'N/A'}',
        'Payment Method: ${payment?['method'] ?? 'CASH'}',
        'Reference No: ${payment?['referenceNo'] ?? payment?['bankReference'] ?? 'N/A'}',
        'Amount Paid Now: TZS ${paidAmt.toStringAsFixed(2)}',
        'Total Invoice Amount: TZS ${invoice.amountDue.toStringAsFixed(2)}',
        'Total Paid to Date: TZS ${invoice.amountPaid.toStringAsFixed(2)}',
        'Remaining Balance: TZS ${balance.toStringAsFixed(2)}',
        'Invoice Status: ${invoice.status}',
        'Date Issued: ${payment?['paidAt'] ?? payment?['createdAt'] ?? DateTime.now().toUtc().toIso8601String()}',
      ],
    ).build();

    return {
      'fileName': 'fee_receipt_${invoice.invoiceNo}.pdf',
      'mimeType': 'application/pdf',
      'base64': base64Encode(Uint8List.fromList(pdfBytes)),
      'invoiceId': invoice.id,
      'receiptNo': receiptNo,
    };
  }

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
