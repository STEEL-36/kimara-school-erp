import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/fee_adjustments_store.dart';

/// Fee structures, billing runs, and adjustments without MySQL.
class InMemoryFeeBillingService {
  InMemoryFeeBillingService(this._students, this._finance, this._adjustments);

  final StudentRepository _students;
  final FinanceRepository _finance;
  final FeeAdjustmentsRepository _adjustments;

  static final _structures = <Map<String, dynamic>>[];
  static final _runs = <Map<String, dynamic>>[];

  static void reset() {
    _structures.clear();
    _runs.clear();
    FeeAdjustmentsStore.reset();
  }

  /// Pre-load fee structures for demo / TZ seed scripts.
  static void seedDemoStructure(Map<String, dynamic> fee) {
    _structures.insert(0, {
      'id': 'fee-${DateTime.now().millisecondsSinceEpoch}',
      'schoolId': fee['schoolId'] ?? 'sch-1',
      'name': fee['name'],
      'amountTzs': fee['amountTzs'],
      'termLabel': fee['termLabel'],
      'className': fee['className'],
      'studentType': fee['studentType'],
      'status': 'ACTIVE',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> listFeeStructures(String schoolId) async =>
      _structures.where((s) => s['schoolId'] == schoolId).toList();

  Future<Map<String, dynamic>> saveFeeStructure({
    required String schoolId,
    required String name,
    required double amountTzs,
    required String termLabel,
    String? className,
    String? studentType,
  }) async {
    final record = {
      'id': 'fee-${DateTime.now().millisecondsSinceEpoch}',
      'schoolId': schoolId,
      'name': name,
      'amountTzs': amountTzs,
      'termLabel': termLabel,
      'className': className,
      'studentType': studentType,
      'status': 'ACTIVE',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _structures.insert(0, record);
    return record;
  }

  Future<Map<String, dynamic>> runBilling({
    required String schoolId,
    required String feeStructureId,
    required String label,
    required String actorUserId,
  }) async {
    final fee = _structures.where((s) => s['id'] == feeStructureId && s['schoolId'] == schoolId).firstOrNull;
    if (fee == null) return {'error': 'Fee structure not found'};

    final amount = (fee['amountTzs'] as num?)?.toDouble() ?? 0;
    final classFilter = fee['className'] as String?;
    final typeFilter = fee['studentType'] as String?;
    final students = await _students.listStudents(schoolId: schoolId);
    var created = 0;
    final runId = 'bill-${DateTime.now().millisecondsSinceEpoch}';

    if (_finance is InMemoryFinanceRepository) {
      final invoices = <InvoiceSummary>[];
      for (final summary in students) {
        final detail = await _students.getStudent(summary.id);
        if (detail == null) continue;
        if (classFilter != null && classFilter.isNotEmpty && detail.className != classFilter) continue;
        if (typeFilter != null && typeFilter.isNotEmpty && detail.studentType != typeFilter) continue;

        final adjustment = await _adjustments.totalForStudent(summary.id);
        final due = (amount - adjustment).clamp(0.0, double.infinity);
        invoices.add(
          InvoiceSummary(
            id: 'inv-$runId-${summary.id}',
            invoiceNo: 'INV-${DateTime.now().year}-${created + 1}'.padLeft(12, '0'),
            studentId: summary.id,
            studentName: summary.fullName,
            amountDue: due,
            amountPaid: 0,
            status: 'PENDING',
          ),
        );
        created++;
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
        final chargeId = charge['id'] as String? ?? 'charge';
        final installments = charge['installments'] as List<dynamic>? ?? [];
        for (final rawInst in installments) {
          final inst = Map<String, dynamic>.from(rawInst as Map);
          final amount = (inst['amount'] as num?)?.toDouble() ?? 0;
          if (amount <= 0) continue;
          seq++;
          invoices.add(
            InvoiceSummary(
              id: 'inv-adm-$studentId-$chargeId-$seq',
              invoiceNo: 'INV-${DateTime.now().year}-ADM-${studentId.hashCode.abs()}-$seq',
              studentId: studentId,
              studentName: studentName,
              amountDue: amount,
              amountPaid: 0,
              status: 'PENDING',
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
