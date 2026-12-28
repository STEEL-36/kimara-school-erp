import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';

/// Fee structures and billing runs (production finance path).
class FeeBillingService {
  FeeBillingService(this._db, this._students, this._adjustments);
  final MysqlDatabase _db;
  final StudentRepository _students;
  final FeeAdjustmentsRepository _adjustments;

  Future<List<Map<String, dynamic>>> listFeeStructures(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM fee_structures WHERE school_id = :schoolId ORDER BY created_at DESC',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) => r.assoc()).toList();
  }

  Future<Map<String, dynamic>> saveFeeStructure({
    required String schoolId,
    required String name,
    required double amountTzs,
    required String termLabel,
    String? className,
    String? studentType,
  }) async {
    final id = 'fee-${DateTime.now().millisecondsSinceEpoch}';
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO fee_structures (id, school_id, name, class_name, student_type, amount_tzs, term_label, status, created_at)
      VALUES (:id, :schoolId, :name, :className, :studentType, :amount, :term, 'ACTIVE', NOW())
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'name': name,
        'className': className,
        'studentType': studentType,
        'amount': amountTzs.toStringAsFixed(2),
        'term': termLabel,
      },
    );
    return {'id': id, 'schoolId': schoolId, 'name': name, 'amountTzs': amountTzs, 'termLabel': termLabel};
  }

  Future<Map<String, dynamic>> runBilling({
    required String schoolId,
    required String feeStructureId,
    required String label,
    required String actorUserId,
  }) async {
    final conn = await _db.connection();
    final feeResult = await conn.execute(
      'SELECT * FROM fee_structures WHERE id = :id AND school_id = :schoolId LIMIT 1',
      {'id': feeStructureId, 'schoolId': schoolId},
    );
    if (feeResult.rows.isEmpty) {
      return {'error': 'Fee structure not found'};
    }
    final fee = feeResult.rows.first.assoc();
    final amount = double.tryParse(fee['amount_tzs'] ?? '0') ?? 0;
    final classFilter = fee['class_name'];
    final typeFilter = fee['student_type'];

    final students = await _students.listStudents(schoolId: schoolId);
    var created = 0;
    final runId = 'bill-${DateTime.now().millisecondsSinceEpoch}';

    for (final summary in students) {
      final detail = await _students.getStudent(summary.id);
      if (detail == null) continue;
      if (classFilter != null && classFilter.isNotEmpty && detail.className != classFilter) continue;
      if (typeFilter != null && typeFilter.isNotEmpty && detail.studentType != typeFilter) continue;

      final adjustment = await _adjustments.totalForStudent(summary.id);
      final due = (amount - adjustment).clamp(0.0, double.infinity);
      final invoiceId = 'inv-$runId-${summary.id}';
      final invoiceNo = 'INV-${DateTime.now().year}-${created + 1}'.padLeft(12, '0');
      await conn.execute(
        '''
        INSERT INTO invoices (id, student_id, invoice_no, amount_due, amount_paid, due_date, status, created_at)
        VALUES (:id, :studentId, :invNo, :due, 0, CURDATE(), 'PENDING', NOW())
        ON DUPLICATE KEY UPDATE amount_due = VALUES(amount_due)
        ''',
        {
          'id': invoiceId,
          'studentId': summary.id,
          'invNo': invoiceNo,
          'due': due.toStringAsFixed(2),
        },
      );
      created++;
    }

    await conn.execute(
      '''
      INSERT INTO billing_runs (id, school_id, fee_structure_id, label, status, invoices_created, created_by_user_id, created_at)
      VALUES (:id, :schoolId, :feeId, :label, 'COMPLETED', :count, :actor, NOW())
      ''',
      {
        'id': runId,
        'schoolId': schoolId,
        'feeId': feeStructureId,
        'label': label,
        'count': created,
        'actor': actorUserId,
      },
    );

    return {'billingRunId': runId, 'invoicesCreated': created, 'status': 'COMPLETED'};
  }

  Future<List<Map<String, dynamic>>> listBillingRuns(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM billing_runs WHERE school_id = :schoolId ORDER BY created_at DESC',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) => r.assoc()).toList();
  }

  Future<List<Map<String, dynamic>>> listAdjustments(String schoolId, {String? studentId}) async =>
      _adjustments.list(schoolId, studentId: studentId);

  Future<Map<String, dynamic>> saveAdjustment({
    required String schoolId,
    required String studentId,
    required String type,
    required double amountTzs,
    required String reason,
    String status = 'ACTIVE',
  }) async =>
      _adjustments.save(
        schoolId: schoolId,
        studentId: studentId,
        type: type,
        amountTzs: amountTzs,
        reason: reason,
        status: status,
      );

  /// Creates one invoice per installment when accounts accepts a student.
  Future<int> createInvoicesForStudentCharges({
    required String studentId,
    required List<Map<String, dynamic>> feeCharges,
  }) async {
    final conn = await _db.connection();
    var created = 0;
    var seq = 0;
    for (final charge in feeCharges) {
      final chargeId = charge['id'] as String? ?? 'charge';
      final installments = charge['installments'] as List<dynamic>? ?? [];
      for (final rawInst in installments) {
        final inst = Map<String, dynamic>.from(rawInst as Map);
        final amount = (inst['amount'] as num?)?.toDouble() ?? 0;
        if (amount <= 0) continue;
        seq++;
        final invoiceId = 'inv-adm-$studentId-$chargeId-$seq';
        final invoiceNo = 'INV-${DateTime.now().year}-ADM-${studentId.hashCode.abs()}-$seq';
        final dueDate = inst['dueDate'] as String? ?? DateTime.now().toUtc().toIso8601String().substring(0, 10);
        await conn.execute(
          '''
          INSERT INTO invoices (id, student_id, invoice_no, amount_due, amount_paid, due_date, status, created_at)
          VALUES (:id, :studentId, :invNo, :due, 0, :dueDate, 'PENDING', NOW())
          ON DUPLICATE KEY UPDATE amount_due = VALUES(amount_due), due_date = VALUES(due_date)
          ''',
          {
            'id': invoiceId,
            'studentId': studentId,
            'invNo': invoiceNo,
            'due': amount.toStringAsFixed(2),
            'dueDate': dueDate.length >= 10 ? dueDate.substring(0, 10) : dueDate,
          },
        );
        created++;
      }
    }
    return created;
  }
}
