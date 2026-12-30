import 'package:school_erp_server/src/data/school_chart_of_accounts.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:uuid/uuid.dart';

abstract class FinanceRepository {
  Future<List<InvoiceSummary>> listInvoices();
  Future<List<InvoiceSummary>> listInvoicesForSchool(String schoolId);
  Future<List<InvoiceSummary>> listInvoicesForParent(String parentUserId);
  Future<List<Map<String, dynamic>>> listPaymentsForStudent(String studentId);
  Future<List<Map<String, dynamic>>> listPaymentsForSchool(
    String schoolId, {
    String? date,
    String? method,
  });
  Future<Map<String, dynamic>> dailyCashCollectionReport(
    String schoolId, {
    String? date,
  });
  Future<Map<String, dynamic>> registerPayment({
    required String invoiceId,
    required double amount,
    required String method,
    required String receiverUserId,
    required String schoolId,
    required String actorUserId,
    String? controlNumber,
  });
  Future<Map<String, dynamic>> requestPaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required String reason,
  });
  Future<Map<String, dynamic>> decidePaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required bool approve,
    String? reason,
  });

  Future<List<Map<String, dynamic>>> listAccounts(String schoolId);

  /// Posts payroll to the school ledger (salary expense + statutory liabilities + net pay).
  Future<Map<String, dynamic>> postPayrollJournal({
    required String schoolId,
    required String payrollRunId,
    required String periodLabel,
    required double totalGross,
    required double totalNet,
    required String actorUserId,
  });

  Future<List<Map<String, dynamic>>> listJournalEntries(String schoolId);
}

class InMemoryFinanceRepository implements FinanceRepository {
  final List<Map<String, dynamic>> _payments = [];
  final List<Map<String, dynamic>> _journalEntries = [];
  final Map<String, List<Map<String, dynamic>>> _accountsBySchool = {};
  static const _uuid = Uuid();

  static final _invoices = <InvoiceSummary>[];

  static void seedInvoices(List<InvoiceSummary> invoices) {
    _invoices
      ..clear()
      ..addAll(invoices);
  }

  static void mergeInvoices(List<InvoiceSummary> invoices) {
    for (final inv in invoices) {
      final idx = _invoices.indexWhere((i) => i.id == inv.id);
      if (idx >= 0) {
        _invoices[idx] = inv;
      } else {
        _invoices.add(inv);
      }
    }
  }

  @override
  Future<List<InvoiceSummary>> listInvoices() async => List<InvoiceSummary>.from(_invoices);

  @override
  Future<List<InvoiceSummary>> listInvoicesForSchool(String schoolId) async =>
      List<InvoiceSummary>.from(_invoices);

  @override
  Future<List<InvoiceSummary>> listInvoicesForParent(String parentUserId) async {
    final studentIds = InMemoryStudentRepository.linkedStudentIds(parentUserId);
    return _invoices.where((i) => studentIds.contains(i.studentId)).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> listPaymentsForStudent(String studentId) async {
    final invoiceIds = _invoices.where((i) => i.studentId == studentId).map((i) => i.id).toSet();
    return _payments
        .where((p) => invoiceIds.contains(p['invoiceId']))
        .map((p) => Map<String, dynamic>.from(p))
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> listPaymentsForSchool(
    String schoolId, {
    String? date,
    String? method,
  }) async {
    return _payments.where((p) {
      if ((p['schoolId'] ?? '') != schoolId) return false;
      if (date != null && date.isNotEmpty) {
        final created = '${p['createdAt'] ?? ''}';
        if (!created.startsWith(date)) return false;
      }
      if (method != null && method.isNotEmpty && p['method'] != method) return false;
      return true;
    }).map((p) => Map<String, dynamic>.from(p)).toList();
  }

  @override
  Future<Map<String, dynamic>> dailyCashCollectionReport(
    String schoolId, {
    String? date,
  }) async {
    final targetDate = (date ?? '').trim().isNotEmpty
        ? date!.trim()
        : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final items = await listPaymentsForSchool(schoolId, date: targetDate);
    final byMethod = <String, double>{};
    var totalPosted = 0.0;
    var totalVoided = 0.0;
    var postedCount = 0;
    var voidedCount = 0;
    for (final p in items) {
      final status = '${p['status'] ?? 'POSTED'}';
      final amt = ((p['amount'] as num?) ?? 0).toDouble();
      final m = '${p['method'] ?? 'CASH'}';
      if (status == 'VOIDED') {
        totalVoided += amt;
        voidedCount++;
      } else {
        totalPosted += amt;
        postedCount++;
        byMethod[m] = (byMethod[m] ?? 0) + amt;
      }
    }
    return {
      'schoolId': schoolId,
      'date': targetDate,
      'totalCollectedTzs': totalPosted,
      'totalVoidedTzs': totalVoided,
      'postedCount': postedCount,
      'voidedCount': voidedCount,
      'byMethodTzs': byMethod,
      'receipts': items,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> listAccounts(String schoolId) async {
    await _ensureAccounts(schoolId);
    return List<Map<String, dynamic>>.from(_accountsBySchool[schoolId] ?? []);
  }

  Future<void> _ensureAccounts(String schoolId) async {
    if (_accountsBySchool.containsKey(schoolId)) return;
    _accountsBySchool[schoolId] = SchoolChartOfAccounts.seed
        .map(
          (a) => {
            'schoolId': schoolId,
            'code': a['code'],
            'name': a['name'],
            'type': a['type'],
            'normalBalance': a['normalBalance'],
            'isActive': true,
          },
        )
        .toList();
  }

  @override
  Future<Map<String, dynamic>> registerPayment({
    required String invoiceId,
    required double amount,
    required String method,
    required String receiverUserId,
    required String schoolId,
    required String actorUserId,
    String? controlNumber,
  }) async {
    if (invoiceId.isEmpty) throw StateError('invoiceId is required');
    if (amount <= 0) throw StateError('amount must be positive');
    final invoice = _invoices.where((i) => i.id == invoiceId).firstOrNull;
    if (invoice == null) throw StateError('Invoice not found');

    final normalizedMethod = method.trim().toUpperCase();
    final paymentId = 'pay-${_uuid.v4()}';
    final payment = <String, dynamic>{
      'id': paymentId,
      'schoolId': schoolId,
      'invoiceId': invoiceId,
      'invoiceNo': invoice.invoiceNo,
      'studentId': invoice.studentId,
      'studentName': invoice.studentName,
      'amount': amount,
      'method': normalizedMethod,
      'controlNumber': controlNumber?.trim().isNotEmpty == true ? controlNumber!.trim() : null,
      'status': 'POSTED',
      'receiverUserId': receiverUserId,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _payments.add(payment);

    final idx = _invoices.indexWhere((i) => i.id == invoiceId);
    if (idx >= 0) {
      final inv = _invoices[idx];
      final newPaid = inv.amountPaid + amount;
      final status = newPaid >= inv.amountDue ? 'PAID' : (newPaid > 0 ? 'PARTIAL' : inv.status);
      _invoices[idx] = InvoiceSummary(
        id: inv.id,
        studentId: inv.studentId,
        studentName: inv.studentName,
        invoiceNo: inv.invoiceNo,
        amountDue: inv.amountDue,
        amountPaid: newPaid,
        status: status,
      );
    }

    await _ensureAccounts(schoolId);
    final cashAccount = SchoolChartOfAccounts.cashAccountForMethod(normalizedMethod);
    final journal = await _postJournalEntry(
      schoolId: schoolId,
      entryId: 'je-payment-$paymentId',
      referenceType: 'PAYMENT',
      referenceId: paymentId,
      description: 'Fee payment ${invoice.invoiceNo}',
      actorUserId: actorUserId,
      lines: [
        {'account': cashAccount, 'debit': amount, 'credit': 0.0},
        {'account': SchoolChartOfAccounts.feeIncomeAccount, 'debit': 0.0, 'credit': amount},
      ],
    );

    return {...payment, 'journalEntry': journal};
  }

  @override
  Future<Map<String, dynamic>> requestPaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) throw StateError('Void reason is required');
    final idx = _payments.indexWhere((p) => p['id'] == paymentId && p['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Payment receipt not found');
    final payment = _payments[idx];
    if (payment['status'] == 'VOIDED') throw StateError('Receipt is already voided');
    final updated = {
      ...payment,
      'status': 'VOID_REQUESTED',
      'voidRequestedBy': actorUserId,
      'voidRequestedAt': DateTime.now().toUtc().toIso8601String(),
      'voidReason': reason.trim(),
    };
    _payments[idx] = updated;
    return updated;
  }

  @override
  Future<Map<String, dynamic>> decidePaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required bool approve,
    String? reason,
  }) async {
    final idx = _payments.indexWhere((p) => p['id'] == paymentId && p['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Payment receipt not found');
    final payment = _payments[idx];
    if (payment['status'] == 'VOIDED') throw StateError('Receipt is already voided');
    if (payment['voidRequestedBy'] == actorUserId) {
      throw StateError('Segregation of Duties violation: requestor cannot approve own receipt void');
    }
    if (!approve) {
      final updated = {
        ...payment,
        'status': 'VOID_REJECTED',
        'voidApprovedBy': actorUserId,
        'voidApprovedAt': DateTime.now().toUtc().toIso8601String(),
        if (reason != null && reason.trim().isNotEmpty) 'voidDecisionReason': reason.trim(),
      };
      _payments[idx] = updated;
      return updated;
    }

    final amount = ((payment['amount'] as num?) ?? 0).toDouble();
    final invoiceId = '${payment['invoiceId'] ?? ''}';
    final invIdx = _invoices.indexWhere((i) => i.id == invoiceId);
    if (invIdx >= 0) {
      final inv = _invoices[invIdx];
      final newPaid = (inv.amountPaid - amount).clamp(0.0, inv.amountDue);
      final status = newPaid >= inv.amountDue
          ? 'PAID'
          : (newPaid > 0 ? 'PARTIAL' : 'PENDING');
      _invoices[invIdx] = InvoiceSummary(
        id: inv.id,
        studentId: inv.studentId,
        studentName: inv.studentName,
        invoiceNo: inv.invoiceNo,
        amountDue: inv.amountDue,
        amountPaid: newPaid,
        status: status,
      );
    }

    final cashAccount = SchoolChartOfAccounts.cashAccountForMethod('${payment['method'] ?? 'CASH'}');
    final reversal = await _postJournalEntry(
      schoolId: schoolId,
      entryId: 'je-void-$paymentId',
      referenceType: 'PAYMENT_VOID',
      referenceId: paymentId,
      description: 'Reversal of voided receipt $paymentId (${reason ?? payment['voidReason'] ?? 'Approved void'})',
      actorUserId: actorUserId,
      lines: [
        {'account': SchoolChartOfAccounts.feeIncomeAccount, 'debit': amount, 'credit': 0.0},
        {'account': cashAccount, 'debit': 0.0, 'credit': amount},
      ],
    );

    final updated = {
      ...payment,
      'status': 'VOIDED',
      'voidApprovedBy': actorUserId,
      'voidApprovedAt': DateTime.now().toUtc().toIso8601String(),
      if (reason != null && reason.trim().isNotEmpty) 'voidReason': reason.trim(),
      'reversalJournalEntry': reversal,
    };
    _payments[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> _postJournalEntry({
    required String schoolId,
    required String entryId,
    required String referenceType,
    required String referenceId,
    required String description,
    required String actorUserId,
    required List<Map<String, dynamic>> lines,
  }) async {
    final entry = <String, dynamic>{
      'id': entryId,
      'schoolId': schoolId,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'periodLabel': description,
      'status': 'POSTED',
      'postedAt': DateTime.now().toUtc().toIso8601String(),
      'postedByUserId': actorUserId,
      'lines': lines,
    };
    _journalEntries.add(entry);
    return entry;
  }

  @override
  Future<Map<String, dynamic>> postPayrollJournal({
    required String schoolId,
    required String payrollRunId,
    required String periodLabel,
    required double totalGross,
    required double totalNet,
    required String actorUserId,
  }) async {
    await _ensureAccounts(schoolId);
    final statutory = totalGross - totalNet;
    final entry = await _postJournalEntry(
      schoolId: schoolId,
      entryId: 'je-payroll-$payrollRunId',
      referenceType: 'PAYROLL',
      referenceId: payrollRunId,
      description: periodLabel,
      actorUserId: actorUserId,
      lines: [
        {'account': SchoolChartOfAccounts.salaryExpenseAccount, 'debit': totalGross, 'credit': 0.0},
        {'account': SchoolChartOfAccounts.statutoryPayableAccount, 'debit': 0.0, 'credit': statutory},
        {'account': SchoolChartOfAccounts.bankAccount, 'debit': 0.0, 'credit': totalNet},
      ],
    );
    return {...entry, 'payrollRunId': payrollRunId, 'totalGross': totalGross, 'totalNet': totalNet};
  }

  @override
  Future<List<Map<String, dynamic>>> listJournalEntries(String schoolId) async {
    return _journalEntries
        .where((e) => e['schoolId'] == schoolId)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}

class MysqlFinanceRepository implements FinanceRepository {
  MysqlFinanceRepository(this._db);
  final MysqlDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<List<Map<String, dynamic>>> listAccounts(String schoolId) async {
    await _ensureAccountsSeeded(schoolId);
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT account_code AS code, account_name AS name, account_type AS type,
             normal_balance AS normalBalance, is_active AS isActive
      FROM finance_accounts
      WHERE school_id = :schoolId AND is_active = 1
      ORDER BY account_code
      ''',
      {'schoolId': schoolId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      return {
        'schoolId': schoolId,
        'code': data['code'] ?? '',
        'name': data['name'] ?? '',
        'type': data['type'] ?? '',
        'normalBalance': data['normalBalance'] ?? '',
        'isActive': (data['isActive'] ?? '1') == '1' || data['isActive'] == 1,
      };
    }).toList();
  }

  Future<void> _ensureAccountsSeeded(String schoolId) async {
    final conn = await _db.connection();
    final existing = await conn.execute(
      'SELECT COUNT(*) AS cnt FROM finance_accounts WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    final count = int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0;
    if (count > 0) return;
    for (final acct in SchoolChartOfAccounts.seed) {
      await conn.execute(
        '''
        INSERT INTO finance_accounts (school_id, account_code, account_name, account_type, normal_balance)
        VALUES (:schoolId, :code, :name, :type, :normalBalance)
        ON DUPLICATE KEY UPDATE account_name = VALUES(account_name)
        ''',
        {
          'schoolId': schoolId,
          'code': acct['code'],
          'name': acct['name'],
          'type': acct['type'],
          'normalBalance': acct['normalBalance'],
        },
      );
    }
  }

  @override
  Future<List<InvoiceSummary>> listInvoicesForSchool(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT i.id, i.student_id, i.invoice_no, i.amount_due, i.amount_paid, i.status,
             CONCAT(s.first_name, ' ', s.last_name) AS student_name
      FROM invoices i
      JOIN students s ON s.id = i.student_id
      WHERE s.school_id = :schoolId
      ORDER BY i.created_at DESC
      ''',
      {'schoolId': schoolId},
    );
    return _mapInvoiceRows(result);
  }

  @override
  Future<List<InvoiceSummary>> listInvoices() async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT i.id, i.student_id, i.invoice_no, i.amount_due, i.amount_paid, i.status,
             CONCAT(s.first_name, ' ', s.last_name) AS student_name
      FROM invoices i
      JOIN students s ON s.id = i.student_id
      ORDER BY i.created_at DESC
      ''',
    );
    return _mapInvoiceRows(result);
  }

  List<InvoiceSummary> _mapInvoiceRows(dynamic result) {
    return result.rows.map<InvoiceSummary>((row) {
      final data = row.assoc();
      return InvoiceSummary(
        id: data['id'] ?? '',
        studentId: data['student_id'] ?? '',
        studentName: data['student_name'] ?? '',
        invoiceNo: data['invoice_no'] ?? '',
        amountDue: double.tryParse(data['amount_due'] ?? '0') ?? 0,
        amountPaid: double.tryParse(data['amount_paid'] ?? '0') ?? 0,
        status: data['status'] ?? 'PENDING',
      );
    }).toList();
  }

  @override
  Future<List<InvoiceSummary>> listInvoicesForParent(String parentUserId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT i.id, i.student_id, i.invoice_no, i.amount_due, i.amount_paid, i.status,
             CONCAT(s.first_name, ' ', s.last_name) AS student_name
      FROM invoices i
      JOIN students s ON s.id = i.student_id
      JOIN student_parents sp ON sp.student_id = s.id
      JOIN parents p ON p.id = sp.parent_id
      WHERE p.user_id = :userId
      ORDER BY i.created_at DESC
      ''',
      {'userId': parentUserId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      return InvoiceSummary(
        id: data['id'] ?? '',
        studentId: data['student_id'] ?? '',
        studentName: data['student_name'] ?? '',
        invoiceNo: data['invoice_no'] ?? '',
        amountDue: double.tryParse(data['amount_due'] ?? '0') ?? 0,
        amountPaid: double.tryParse(data['amount_paid'] ?? '0') ?? 0,
        status: data['status'] ?? 'PENDING',
      );
    }).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> listPaymentsForStudent(String studentId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT p.id, p.invoice_id, p.amount, p.method, p.control_number, p.status,
             p.paid_at, p.reference_no, p.void_reason, i.invoice_no
      FROM payments p
      JOIN invoices i ON i.id = p.invoice_id
      WHERE i.student_id = :studentId
      ORDER BY p.paid_at DESC
      ''',
      {'studentId': studentId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      return {
        'id': data['id'] ?? '',
        'invoiceId': data['invoice_id'] ?? '',
        'invoiceNo': data['invoice_no'] ?? '',
        'amount': double.tryParse(data['amount'] ?? '0') ?? 0,
        'method': data['method'] ?? '',
        'controlNumber': data['control_number'],
        'status': data['status'] ?? 'POSTED',
        'voidReason': data['void_reason'],
        'paidAt': data['paid_at']?.toString() ?? '',
        'referenceNo': data['reference_no'],
      };
    }).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> listPaymentsForSchool(
    String schoolId, {
    String? date,
    String? method,
  }) async {
    final conn = await _db.connection();
    final buffer = StringBuffer('''
      SELECT p.id, p.invoice_id, p.amount, p.method, p.control_number, p.status,
             p.paid_at, p.reference_no, p.received_by_user_id,
             p.void_requested_by, p.void_approved_by, p.void_reason,
             i.invoice_no, s.id AS student_id,
             CONCAT_WS(' ', s.first_name, s.last_name) AS student_name
      FROM payments p
      JOIN invoices i ON i.id = p.invoice_id
      JOIN students s ON s.id = i.student_id
      WHERE s.school_id = :schoolId
    ''');
    final params = <String, dynamic>{'schoolId': schoolId};
    if (date != null && date.trim().isNotEmpty) {
      buffer.write(' AND DATE(p.paid_at) = :paidDate');
      params['paidDate'] = date.trim();
    }
    if (method != null && method.trim().isNotEmpty) {
      buffer.write(' AND p.method = :method');
      params['method'] = method.trim().toUpperCase();
    }
    buffer.write(' ORDER BY p.paid_at DESC LIMIT 200');
    final result = await conn.execute(buffer.toString(), params);
    return result.rows.map((row) {
      final d = row.assoc();
      return {
        'id': d['id'] ?? '',
        'schoolId': schoolId,
        'invoiceId': d['invoice_id'] ?? '',
        'invoiceNo': d['invoice_no'] ?? '',
        'studentId': d['student_id'] ?? '',
        'studentName': d['student_name'] ?? '',
        'amount': double.tryParse(d['amount'] ?? '0') ?? 0,
        'method': d['method'] ?? 'CASH',
        'controlNumber': d['control_number'],
        'status': d['status'] ?? 'POSTED',
        'receiverUserId': d['received_by_user_id'] ?? '',
        'voidRequestedBy': d['void_requested_by'],
        'voidApprovedBy': d['void_approved_by'],
        'voidReason': d['void_reason'],
        'paidAt': d['paid_at']?.toString() ?? '',
        'createdAt': d['paid_at']?.toString() ?? '',
      };
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> dailyCashCollectionReport(
    String schoolId, {
    String? date,
  }) async {
    final targetDate = (date ?? '').trim().isNotEmpty
        ? date!.trim()
        : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final items = await listPaymentsForSchool(schoolId, date: targetDate);
    final byMethod = <String, double>{};
    var totalPosted = 0.0;
    var totalVoided = 0.0;
    var postedCount = 0;
    var voidedCount = 0;
    for (final p in items) {
      final status = '${p['status'] ?? 'POSTED'}';
      final amt = ((p['amount'] as num?) ?? 0).toDouble();
      final m = '${p['method'] ?? 'CASH'}';
      if (status == 'VOIDED') {
        totalVoided += amt;
        voidedCount++;
      } else {
        totalPosted += amt;
        postedCount++;
        byMethod[m] = (byMethod[m] ?? 0) + amt;
      }
    }
    return {
      'schoolId': schoolId,
      'date': targetDate,
      'totalCollectedTzs': totalPosted,
      'totalVoidedTzs': totalVoided,
      'postedCount': postedCount,
      'voidedCount': voidedCount,
      'byMethodTzs': byMethod,
      'receipts': items,
    };
  }

  @override
  Future<Map<String, dynamic>> registerPayment({
    required String invoiceId,
    required double amount,
    required String method,
    required String receiverUserId,
    required String schoolId,
    required String actorUserId,
    String? controlNumber,
  }) async {
    if (invoiceId.isEmpty) throw StateError('invoiceId is required');
    if (amount <= 0) throw StateError('amount must be positive');

    final normalizedMethod = method.trim().toUpperCase();
    final conn = await _db.connection();
    final invoiceRow = await conn.execute(
      '''
      SELECT i.id, i.invoice_no, s.school_id
      FROM invoices i
      JOIN students s ON s.id = i.student_id
      WHERE i.id = :invoiceId
      LIMIT 1
      ''',
      {'invoiceId': invoiceId},
    );
    if (invoiceRow.rows.isEmpty) throw StateError('Invoice not found');
    final invoiceData = invoiceRow.rows.first.assoc();
    final resolvedSchoolId = invoiceData['school_id']?.toString() ?? schoolId;
    final invoiceNo = invoiceData['invoice_no']?.toString() ?? invoiceId;

    final paymentId = _uuid.v4();
    await conn.execute(
      '''
      INSERT INTO payments (id, invoice_id, amount, method, control_number, status, paid_at, received_by_user_id)
      VALUES (:id, :invoiceId, :amount, :method, :controlNumber, 'POSTED', NOW(), :receiver)
      ''',
      {
        'id': paymentId,
        'invoiceId': invoiceId,
        'amount': amount.toStringAsFixed(2),
        'method': normalizedMethod,
        'controlNumber': controlNumber?.trim().isNotEmpty == true ? controlNumber!.trim() : null,
        'receiver': receiverUserId,
      },
    );
    await conn.execute(
      '''
      UPDATE invoices
      SET amount_paid = amount_paid + :amount,
          status = CASE
            WHEN amount_paid + :amount >= amount_due THEN 'PAID'
            WHEN amount_paid + :amount > 0 THEN 'PARTIAL'
            ELSE status
          END
      WHERE id = :invoiceId
      ''',
      {'amount': amount.toStringAsFixed(2), 'invoiceId': invoiceId},
    );

    await _ensureAccountsSeeded(resolvedSchoolId);
    final cashAccount = SchoolChartOfAccounts.cashAccountForMethod(normalizedMethod);
    final journal = await _postJournalEntry(
      conn: conn,
      schoolId: resolvedSchoolId,
      entryId: 'je-payment-$paymentId',
      referenceType: 'PAYMENT',
      referenceId: paymentId,
      description: 'Fee payment $invoiceNo',
      actorUserId: actorUserId,
      lines: [
        {'account': cashAccount, 'debit': amount, 'credit': 0.0},
        {'account': SchoolChartOfAccounts.feeIncomeAccount, 'debit': 0.0, 'credit': amount},
      ],
    );

    return {
      'id': paymentId,
      'status': 'POSTED',
      'invoiceId': invoiceId,
      'amount': amount,
      'method': normalizedMethod,
      if (controlNumber != null && controlNumber.trim().isNotEmpty) 'controlNumber': controlNumber.trim(),
      'journalEntry': journal,
    };
  }

  @override
  Future<Map<String, dynamic>> requestPaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) throw StateError('Void reason is required');
    final conn = await _db.connection();
    final res = await conn.execute(
      '''
      SELECT p.id, p.status
      FROM payments p
      JOIN invoices i ON i.id = p.invoice_id
      JOIN students s ON s.id = i.student_id
      WHERE p.id = :id AND s.school_id = :schoolId
      LIMIT 1
      ''',
      {'id': paymentId, 'schoolId': schoolId},
    );
    if (res.rows.isEmpty) throw StateError('Payment receipt not found');
    final status = res.rows.first.assoc()['status'] ?? 'POSTED';
    if (status == 'VOIDED') throw StateError('Receipt is already voided');
    await conn.execute(
      '''
      UPDATE payments
      SET status = 'VOID_REQUESTED',
          void_requested_by = :actor,
          void_requested_at = NOW(),
          void_reason = :reason
      WHERE id = :id
      ''',
      {'id': paymentId, 'actor': actorUserId, 'reason': reason.trim()},
    );
    return {'id': paymentId, 'status': 'VOID_REQUESTED', 'voidRequestedBy': actorUserId, 'voidReason': reason.trim()};
  }

  @override
  Future<Map<String, dynamic>> decidePaymentVoid({
    required String paymentId,
    required String schoolId,
    required String actorUserId,
    required bool approve,
    String? reason,
  }) async {
    final conn = await _db.connection();
    final res = await conn.execute(
      '''
      SELECT p.id, p.invoice_id, p.amount, p.method, p.status, p.void_requested_by, p.void_reason
      FROM payments p
      JOIN invoices i ON i.id = p.invoice_id
      JOIN students s ON s.id = i.student_id
      WHERE p.id = :id AND s.school_id = :schoolId
      LIMIT 1
      ''',
      {'id': paymentId, 'schoolId': schoolId},
    );
    if (res.rows.isEmpty) throw StateError('Payment receipt not found');
    final row = res.rows.first.assoc();
    if (row['status'] == 'VOIDED') throw StateError('Receipt is already voided');
    if (row['void_requested_by'] == actorUserId) {
      throw StateError('Segregation of Duties violation: requestor cannot approve own receipt void');
    }
    if (!approve) {
      await conn.execute(
        '''
        UPDATE payments
        SET status = 'VOID_REJECTED',
            void_approved_by = :actor,
            void_approved_at = NOW(),
            void_reason = COALESCE(:reason, void_reason)
        WHERE id = :id
        ''',
        {'id': paymentId, 'actor': actorUserId, 'reason': reason?.trim().isEmpty == true ? null : reason?.trim()},
      );
      return {'id': paymentId, 'status': 'VOID_REJECTED', 'voidApprovedBy': actorUserId};
    }

    final amount = double.tryParse(row['amount'] ?? '0') ?? 0;
    final invoiceId = row['invoice_id'] ?? '';
    await conn.execute(
      '''
      UPDATE payments
      SET status = 'VOIDED',
          void_approved_by = :actor,
          void_approved_at = NOW(),
          void_reason = COALESCE(:reason, void_reason)
      WHERE id = :id
      ''',
      {'id': paymentId, 'actor': actorUserId, 'reason': reason?.trim().isEmpty == true ? null : reason?.trim()},
    );
    await conn.execute(
      '''
      UPDATE invoices
      SET amount_paid = GREATEST(0, amount_paid - :amount),
          status = CASE
            WHEN GREATEST(0, amount_paid - :amount) >= amount_due THEN 'PAID'
            WHEN GREATEST(0, amount_paid - :amount) > 0 THEN 'PARTIAL'
            ELSE 'PENDING'
          END
      WHERE id = :invoiceId
      ''',
      {'amount': amount.toStringAsFixed(2), 'invoiceId': invoiceId},
    );

    await _ensureAccountsSeeded(schoolId);
    final cashAccount = SchoolChartOfAccounts.cashAccountForMethod(row['method'] ?? 'CASH');
    final reversal = await _postJournalEntry(
      conn: conn,
      schoolId: schoolId,
      entryId: 'je-void-$paymentId',
      referenceType: 'PAYMENT_VOID',
      referenceId: paymentId,
      description: 'Reversal of voided receipt $paymentId (${reason ?? row['void_reason'] ?? 'Approved void'})',
      actorUserId: actorUserId,
      lines: [
        {'account': SchoolChartOfAccounts.feeIncomeAccount, 'debit': amount, 'credit': 0.0},
        {'account': cashAccount, 'debit': 0.0, 'credit': amount},
      ],
    );

    return {'id': paymentId, 'status': 'VOIDED', 'voidApprovedBy': actorUserId, 'reversalJournalEntry': reversal};
  }

  Future<Map<String, dynamic>> _postJournalEntry({
    required dynamic conn,
    required String schoolId,
    required String entryId,
    required String referenceType,
    required String referenceId,
    required String description,
    required String actorUserId,
    required List<Map<String, dynamic>> lines,
  }) async {
    await conn.execute(
      '''
      INSERT INTO finance_journal_entries (id, school_id, reference_type, reference_id, description, status, posted_by_user_id, posted_at)
      VALUES (:id, :schoolId, :refType, :refId, :label, 'POSTED', :actor, NOW())
      ''',
      {
        'id': entryId,
        'schoolId': schoolId,
        'refType': referenceType,
        'refId': referenceId,
        'label': description,
        'actor': actorUserId,
      },
    );
    for (final line in lines) {
      await conn.execute(
        '''
        INSERT INTO finance_journal_lines (journal_entry_id, account_code, debit, credit)
        VALUES (:entryId, :account, :debit, :credit)
        ''',
        {
          'entryId': entryId,
          'account': line['account'],
          'debit': (line['debit'] as num).toStringAsFixed(2),
          'credit': (line['credit'] as num).toStringAsFixed(2),
        },
      );
    }
    return {
      'id': entryId,
      'schoolId': schoolId,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'periodLabel': description,
      'status': 'POSTED',
      'lines': lines,
    };
  }

  @override
  Future<Map<String, dynamic>> postPayrollJournal({
    required String schoolId,
    required String payrollRunId,
    required String periodLabel,
    required double totalGross,
    required double totalNet,
    required String actorUserId,
  }) async {
    final conn = await _db.connection();
    await _ensureAccountsSeeded(schoolId);
    final statutory = totalGross - totalNet;
    final entryId = 'je-payroll-$payrollRunId';
    final journal = await _postJournalEntry(
      conn: conn,
      schoolId: schoolId,
      entryId: entryId,
      referenceType: 'PAYROLL',
      referenceId: payrollRunId,
      description: periodLabel,
      actorUserId: actorUserId,
      lines: [
        {'account': SchoolChartOfAccounts.salaryExpenseAccount, 'debit': totalGross, 'credit': 0.0},
        {'account': SchoolChartOfAccounts.statutoryPayableAccount, 'debit': 0.0, 'credit': statutory},
        {'account': SchoolChartOfAccounts.bankAccount, 'debit': 0.0, 'credit': totalNet},
      ],
    );
    return {
      ...journal,
      'payrollRunId': payrollRunId,
      'totalGross': totalGross,
      'totalNet': totalNet,
      'statutoryWithheld': statutory,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> listJournalEntries(String schoolId) async {
    final conn = await _db.connection();
    final entries = await conn.execute(
      '''
      SELECT id, school_id, reference_type, reference_id, description, status, posted_by_user_id, posted_at
      FROM finance_journal_entries
      WHERE school_id = :schoolId
      ORDER BY posted_at DESC
      LIMIT 100
      ''',
      {'schoolId': schoolId},
    );
    final items = <Map<String, dynamic>>[];
    for (final row in entries.rows) {
      final data = row.assoc();
      final entryId = data['id'] ?? '';
      final linesResult = await conn.execute(
        'SELECT account_code, debit, credit FROM finance_journal_lines WHERE journal_entry_id = :id',
        {'id': entryId},
      );
      items.add({
        'id': entryId,
        'schoolId': data['school_id'],
        'referenceType': data['reference_type'],
        'referenceId': data['reference_id'],
        'periodLabel': data['description'],
        'status': data['status'],
        'postedAt': data['posted_at']?.toString(),
        'postedByUserId': data['posted_by_user_id'],
        'lines': linesResult.rows
            .map((l) {
              final ld = l.assoc();
              return {
                'account': ld['account_code'],
                'debit': double.tryParse(ld['debit'] ?? '0') ?? 0,
                'credit': double.tryParse(ld['credit'] ?? '0') ?? 0,
              };
            })
            .toList(),
      });
    }
    return items;
  }
}
