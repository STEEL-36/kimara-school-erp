import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/fee_adjustments_store.dart';
import 'package:school_erp_server/src/services/fee_structure_helper.dart';

/// Fee structures, billing runs, and adjustments without MySQL.
class InMemoryFeeBillingService {
  InMemoryFeeBillingService(this._students, this._finance, this._adjustments);

  final StudentRepository _students;
  final FinanceRepository _finance;
  final FeeAdjustmentsRepository _adjustments;

  static final _structures = <Map<String, dynamic>>[];
  static final _runs = <Map<String, dynamic>>[];
  static var _seq = 0;

  static void reset() {
    _structures.clear();
    _runs.clear();
    _seq = 0;
    FeeAdjustmentsStore.reset();
  }

  /// Pre-load fee structures for demo / TZ seed scripts.
  static void seedDemoStructure(Map<String, dynamic> fee) {
    _structures.insert(
      0,
      FeeStructureHelper.normalizeStructure({
        'id': 'fee-${DateTime.now().millisecondsSinceEpoch}-${++_seq}',
        'schoolId': fee['schoolId'] ?? 'sch-1',
        'name': fee['name'],
        'amountTzs': fee['amountTzs'],
        'termLabel': fee['termLabel'] ?? 'Term I',
        'className': fee['className'],
        'studentType': fee['studentType'],
        'chargeType': fee['chargeType'] ?? 'TUITION',
        'installmentCount': fee['installmentCount'] ?? 1,
        'requiresTransport': fee['requiresTransport'] ?? false,
        'installments': fee['installments'],
        'status': 'ACTIVE',
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  Future<List<Map<String, dynamic>>> listFeeStructures(String schoolId) async =>
      _structures
          .where((s) => s['schoolId'] == schoolId)
          .map(FeeStructureHelper.normalizeStructure)
          .toList();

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
    final record = FeeStructureHelper.normalizeStructure({
      'id': 'fee-${DateTime.now().millisecondsSinceEpoch}-${++_seq}',
      'schoolId': schoolId,
      'name': name,
      'amountTzs': amountTzs,
      'termLabel': termLabel,
      'className': className,
      'studentType': studentType,
      'chargeType': normalizedChargeType,
      'installmentCount': schedule.isNotEmpty ? schedule.length : installmentCount.clamp(1, 12),
      'requiresTransport': reqTransport,
      'installments': schedule,
      'status': 'ACTIVE',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    _structures.insert(0, record);
    return record;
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
    final idx = _structures.indexWhere((s) => s['id'] == id && s['schoolId'] == schoolId);
    if (idx < 0) return null;
    final current = FeeStructureHelper.normalizeStructure(_structures[idx]);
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
    final schedule = FeeStructureHelper.buildInstallments(
      totalAmount: nextAmount,
      label: nextName,
      termLabel: nextTerm,
      installmentCount: nextCount,
      customInstallments: installments ?? (installmentCount == null ? current['installments'] as List<dynamic>? : null),
      firstDueDate: firstDueDate,
      intervalDays: intervalDays,
    );
    final updated = FeeStructureHelper.normalizeStructure({
      ...current,
      'name': nextName,
      'amountTzs': nextAmount,
      'termLabel': nextTerm,
      'className': nextClass,
      'studentType': nextType.isEmpty ? null : nextType,
      'chargeType': nextCharge,
      'requiresTransport': nextReqTransport,
      'installmentCount': schedule.isNotEmpty ? schedule.length : nextCount,
      'installments': schedule,
      'status': (status != null && status.trim().isNotEmpty) ? status.trim().toUpperCase() : current['status'],
    });
    _structures[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> runBilling({
    required String schoolId,
    required String feeStructureId,
    required String label,
    required String actorUserId,
  }) async {
    final feeRaw = _structures.where((s) => s['id'] == feeStructureId && s['schoolId'] == schoolId).firstOrNull;
    if (feeRaw == null) return {'error': 'Fee structure not found'};
    final fee = FeeStructureHelper.normalizeStructure(feeRaw);

    final amount = fee['amountTzs'] as double;
    final chargeType = fee['chargeType'] as String;
    final baseInstallments = fee['installments'] as List<Map<String, dynamic>>;
    final students = await _students.listStudents(schoolId: schoolId);
    var created = 0;
    final runId = 'bill-${DateTime.now().millisecondsSinceEpoch}-${++_seq}';

    if (_finance is InMemoryFinanceRepository) {
      final invoices = <InvoiceSummary>[];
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
          invoices.add(
            InvoiceSummary(
              id: 'inv-$runId-${summary.id}$suffix',
              invoiceNo: schedule.length > 1
                  ? 'INV-${DateTime.now().year}-${(created + 1).toString().padLeft(4, '0')}-P${i + 1}'
                  : 'INV-${DateTime.now().year}-${created + 1}'.padLeft(12, '0'),
              studentId: summary.id,
              studentName: summary.fullName,
              amountDue: instAmt,
              amountPaid: 0,
              status: 'PENDING',
              bankControlNumber: detail.bankControlNumber,
              dueDate: dueDate.length >= 10 ? dueDate.substring(0, 10) : null,
              admissionNo: detail.admissionNo,
              studentType: FeeStructureHelper.normalizeStudentType(detail.studentType),
              feeCategory: chargeType,
              installmentLabel: '${inst['label'] ?? fee['name']}',
            ),
          );
          created++;
        }
      }
      InMemoryFinanceRepository.mergeInvoices(invoices);
    }

    final run = {
      'id': runId,
      'schoolId': schoolId,
      'feeStructureId': feeStructureId,
      'label': label,
      'status': 'COMPLETED',
      'invoicesCreated': created,
      'createdByUserId': actorUserId,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _runs.insert(0, run);
    return run;
  }

  Future<List<Map<String, dynamic>>> listBillingRuns(String schoolId) async =>
      _runs.where((r) => r['schoolId'] == schoolId).toList();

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

  /// Creates one invoice per installment when a student is enrolled with fee charges.
  Future<int> createInvoicesForStudentCharges({
    required String studentId,
    required List<Map<String, dynamic>> feeCharges,
  }) async {
    var created = 0;
    var seq = 0;
    if (_finance is InMemoryFinanceRepository) {
      final student = await _students.getStudent(studentId);
      final studentName = student?.fullName ?? studentId;
      final invoices = <InvoiceSummary>[];
      for (final charge in feeCharges) {
        final chargeId = charge['id'] as String? ?? charge['feeStructureId'] as String? ?? 'charge';
        final feeCategory = FeeStructureHelper.resolveChargeCategory(charge);
        final installments = charge['installments'] as List<dynamic>? ?? [];
        for (var idx = 0; idx < installments.length; idx++) {
          final inst = Map<String, dynamic>.from(installments[idx] as Map);
          final amount = (inst['amount'] as num?)?.toDouble() ?? 0;
          if (amount <= 0) continue;
          seq++;
          final rawDue = '${inst['dueDate'] ?? ''}'.trim();
          final instLabel = FeeStructureHelper.resolveInstallmentLabel(
            charge,
            inst,
            index: idx,
            totalCount: installments.length,
          );
          invoices.add(
            InvoiceSummary(
              id: 'inv-adm-$studentId-$chargeId-$seq',
              invoiceNo: 'INV-${DateTime.now().year}-ADM-${studentId.hashCode.abs()}-$seq',
              studentId: studentId,
              studentName: studentName,
              amountDue: amount,
              amountPaid: 0,
              status: 'PENDING',
              bankControlNumber: student?.bankControlNumber,
              dueDate: rawDue.length >= 10 ? rawDue.substring(0, 10) : null,
              admissionNo: student?.admissionNo,
              studentType: student != null ? FeeStructureHelper.normalizeStudentType(student.studentType) : null,
              feeCategory: feeCategory,
              installmentLabel: instLabel,
            ),
          );
          created++;
        }
      }
      InMemoryFinanceRepository.mergeInvoices(invoices);
    }
    return created;
  }
}
