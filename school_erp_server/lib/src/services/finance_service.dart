import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';

class FinanceService {
  FinanceService(this._repository);
  final FinanceRepository _repository;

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
    );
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
