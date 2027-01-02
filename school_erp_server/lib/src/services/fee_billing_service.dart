import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/fee_structure_helper.dart';

/// Fee structures and billing runs (production finance path).
class FeeBillingService {
  FeeBillingService(this._db, this._students, this._adjustments);
  final MysqlDatabase _db;
  final StudentRepository _students;
  final FeeAdjustmentsRepository _adjustments;

  static var _seq = 0;

  Future<List<Map<String, dynamic>>> listFeeStructures(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM fee_structures WHERE school_id = :schoolId ORDER BY created_at DESC',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) => FeeStructureHelper.normalizeStructure(r.assoc())).toList();
  }

  Future<Map<String, dynamic>> saveFeeStructure({
    required String schoolId,
    required String name,
    required double amountTzs,
    required String termLabel,
    String? className,
    String? studentType,
    String chargeType = 'TUITION',
    int installmentCount = 1,
    bool requiresTransport = false,
    List<dynamic>? installments,
    String? firstDueDate,
    int intervalDays = 90,
  }) async {
    final id = 'fee-${DateTime.now().millisecondsSinceEpoch}-${++_seq}';
    final normalizedStudentType = FeeStructureHelper.normalizeStudentType(studentType);
    final normalizedChargeType = FeeStructureHelper.normalizeChargeType(chargeType);
    final reqTransport = requiresTransport || normalizedChargeType == 'TRANSPORT';
    final schedule = FeeStructureHelper.buildInstallments(
      totalAmount: amountTzs,
      label: name,
      termLabel: termLabel,
      installmentCount: installmentCount,
      customInstallments: installments,
      firstDueDate: firstDueDate,
      intervalDays: intervalDays,
    );
    final count = schedule.isNotEmpty ? schedule.length : installmentCount.clamp(1, 12);

    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO fee_structures (
        id, school_id, name, class_name, student_type, amount_tzs, term_label,
        charge_type, installment_count, requires_transport, installments_json, status, created_at
      )
      VALUES (
        :id, :schoolId, :name, :className, :studentType, :amount, :term,
        :chargeType, :installmentCount, :requiresTransport, :installmentsJson, 'ACTIVE', NOW()
      )
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'name': name,
        'className': (className == null || className.trim().isEmpty) ? null : className.trim(),
        'studentType': normalizedStudentType.isEmpty ? null : normalizedStudentType,
        'amount': amountTzs.toStringAsFixed(2),
        'term': termLabel,
        'chargeType': normalizedChargeType,
        'installmentCount': count,
        'requiresTransport': reqTransport ? 1 : 0,
        'installmentsJson': jsonEncode(schedule),
      },
    );
    return FeeStructureHelper.normalizeStructure({
      'id': id,
      'schoolId': schoolId,
      'name': name,
      'className': className,
      'studentType': normalizedStudentType.isEmpty ? null : normalizedStudentType,
      'chargeType': normalizedChargeType,
      'requiresTransport': reqTransport,
      'amountTzs': amountTzs,
      'termLabel': termLabel,
      'installmentCount': count,
      'installments': schedule,
      'status': 'ACTIVE',
    });
  }

  Future<Map<String, dynamic>?> updateFeeStructure({
    required String schoolId,
    required String id,
    String? name,
    double? amountTzs,
    String? termLabel,
    String? className,
    String? studentType,
    String? chargeType,
    int? installmentCount,
    bool? requiresTransport,
    List<dynamic>? installments,
    String? firstDueDate,
    int intervalDays = 90,
    String? status,
  }) async {
    final conn = await _db.connection();
    final existingRes = await conn.execute(
      'SELECT * FROM fee_structures WHERE id = :id AND school_id = :schoolId LIMIT 1',
      {'id': id, 'schoolId': schoolId},
    );
    if (existingRes.rows.isEmpty) return null;
    final current = FeeStructureHelper.normalizeStructure(existingRes.rows.first.assoc());
    final nextName = (name != null && name.trim().isNotEmpty) ? name.trim() : '${current['name']}';
    final nextAmount = amountTzs ?? (current['amountTzs'] as double);
    final nextTerm = (termLabel != null && termLabel.trim().isNotEmpty) ? termLabel.trim() : '${current['termLabel']}';
    final nextClass = className != null ? (className.trim().isEmpty ? null : className.trim()) : current['className'] as String?;
    final nextType = studentType != null
        ? FeeStructureHelper.normalizeStudentType(studentType)
        : FeeStructureHelper.normalizeStudentType(current['studentType'] as String?);
    final nextCharge = chargeType != null
        ? FeeStructureHelper.normalizeChargeType(chargeType)
        : '${current['chargeType']}';
    final nextReqTransport = (requiresTransport ?? (current['requiresTransport'] == true)) || nextCharge == 'TRANSPORT';
    final nextCount = (installmentCount ?? (current['installmentCount'] as int)).clamp(1, 12);
    final nextSchedule = FeeStructureHelper.buildInstallments(
      totalAmount: nextAmount,
      label: nextName,
      termLabel: nextTerm,
      installmentCount: nextCount,
      customInstallments: installments ?? (installmentCount == null ? current['installments'] as List<dynamic>? : null),
      firstDueDate: firstDueDate,
      intervalDays: intervalDays,
    );
    final nextStatus = (status != null && status.trim().isNotEmpty) ? status.trim().toUpperCase() : '${current['status']}';

    await conn.execute(
      '''
      UPDATE fee_structures
      SET name = :name,
          class_name = :className,
          student_type = :studentType,
          amount_tzs = :amount,
          term_label = :term,
          charge_type = :chargeType,
          installment_count = :installmentCount,
          requires_transport = :requiresTransport,
          installments_json = :installmentsJson,
          status = :status
      WHERE id = :id AND school_id = :schoolId
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'name': nextName,
        'className': nextClass,
        'studentType': nextType.isEmpty ? null : nextType,
        'amount': nextAmount.toStringAsFixed(2),
        'term': nextTerm,
        'chargeType': nextCharge,
        'installmentCount': nextSchedule.isNotEmpty ? nextSchedule.length : nextCount,
        'requiresTransport': nextReqTransport ? 1 : 0,
        'installmentsJson': jsonEncode(nextSchedule),
        'status': nextStatus,
      },
    );
    return FeeStructureHelper.normalizeStructure({
      'id': id,
      'schoolId': schoolId,
      'name': nextName,
      'className': nextClass,
      'studentType': nextType.isEmpty ? null : nextType,
      'chargeType': nextCharge,
      'requiresTransport': nextReqTransport,
      'amountTzs': nextAmount,
      'termLabel': nextTerm,
      'installmentCount': nextSchedule.isNotEmpty ? nextSchedule.length : nextCount,
      'installments': nextSchedule,
      'status': nextStatus,
    });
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
    final fee = FeeStructureHelper.normalizeStructure(feeResult.rows.first.assoc());
    final amount = fee['amountTzs'] as double;
    final chargeType = fee['chargeType'] as String;
    final baseInstallments = fee['installments'] as List<Map<String, dynamic>>;

    final students = await _students.listStudents(schoolId: schoolId);
    var created = 0;
    final runId = 'bill-${DateTime.now().millisecondsSinceEpoch}-${++_seq}';

    for (final summary in students) {
      final detail = await _students.getStudent(summary.id);
      if (detail == null) continue;
      if (!FeeStructureHelper.matchesStudent(fee, detail)) continue;

      final adjustment = chargeType == 'TUITION' ? await _adjustments.totalForStudent(summary.id) : 0.0;
      final due = (amount - adjustment).clamp(0.0, double.infinity);
      if (due <= 0) continue;

      final schedule = FeeStructureHelper.buildInstallments(
        totalAmount: due,
        label: '${fee['name']}',
        termLabel: '${fee['termLabel']}',
        installmentCount: fee['installmentCount'] as int,
        customInstallments: baseInstallments,
      );

      for (var i = 0; i < schedule.length; i++) {
        final inst = schedule[i];
        final instAmt = FeeStructureHelper.parseDouble(inst['amount']);
        if (instAmt <= 0) continue;
        final dueDate = '${inst['dueDate'] ?? ''}'.trim();
        final suffix = schedule.length > 1 ? '-p${i + 1}' : '';
        final invoiceId = 'inv-$runId-${summary.id}$suffix';
        final invoiceNo = schedule.length > 1
            ? 'INV-${DateTime.now().year}-${(created + 1).toString().padLeft(4, '0')}-P${i + 1}'
            : 'INV-${DateTime.now().year}-${created + 1}'.padLeft(12, '0');
        await conn.execute(
          '''
          INSERT INTO invoices (
            id, student_id, invoice_no, amount_due, amount_paid, due_date,
            status, fee_category, installment_label, created_at
          )
          VALUES (
            :id, :studentId, :invNo, :due, 0, :dueDate,
            'PENDING', :feeCategory, :installmentLabel, NOW()
          )
          ON DUPLICATE KEY UPDATE
            amount_due = VALUES(amount_due),
            due_date = VALUES(due_date),
            fee_category = VALUES(fee_category),
            installment_label = VALUES(installment_label)
          ''',
          {
            'id': invoiceId,
            'studentId': summary.id,
            'invNo': invoiceNo,
            'due': instAmt.toStringAsFixed(2),
            'dueDate': dueDate.length >= 10 ? dueDate.substring(0, 10) : DateTime.now().toUtc().toIso8601String().substring(0, 10),
            'feeCategory': chargeType,
            'installmentLabel': '${inst['label'] ?? fee['name']}',
          },
        );
        created++;
      }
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
      final feeCategory = FeeStructureHelper.resolveChargeCategory(charge);
      final installments = charge['installments'] as List<dynamic>? ?? [];
      for (var idx = 0; idx < installments.length; idx++) {
        final inst = Map<String, dynamic>.from(installments[idx] as Map);
        final amount = (inst['amount'] as num?)?.toDouble() ?? 0;
        if (amount <= 0) continue;
        seq++;
        final invoiceId = 'inv-adm-$studentId-$chargeId-$seq';
        final invoiceNo = 'INV-${DateTime.now().year}-ADM-${studentId.hashCode.abs()}-$seq';
        final dueDate = inst['dueDate'] as String? ?? DateTime.now().toUtc().toIso8601String().substring(0, 10);
        final instLabel = FeeStructureHelper.resolveInstallmentLabel(
          charge,
          inst,
          index: idx,
          totalCount: installments.length,
        );
        await conn.execute(
          '''
          INSERT INTO invoices (
            id, student_id, invoice_no, amount_due, amount_paid, due_date,
            status, fee_category, installment_label, created_at
          )
          VALUES (
            :id, :studentId, :invNo, :due, 0, :dueDate,
            'PENDING', :feeCategory, :installmentLabel, NOW()
          )
          ON DUPLICATE KEY UPDATE
            amount_due = VALUES(amount_due),
            due_date = VALUES(due_date),
            fee_category = VALUES(fee_category),
            installment_label = VALUES(installment_label)
          ''',
          {
            'id': invoiceId,
            'studentId': studentId,
            'invNo': invoiceNo,
            'due': amount.toStringAsFixed(2),
            'dueDate': dueDate.length >= 10 ? dueDate.substring(0, 10) : dueDate,
            'feeCategory': feeCategory,
            'installmentLabel': instLabel,
          },
        );
        created++;
      }
    }
    return created;
  }
}
