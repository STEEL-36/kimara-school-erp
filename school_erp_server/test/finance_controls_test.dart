import 'dart:convert';

import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:test/test.dart';

void main() {
  group('Finance Controls, Budgets, AR Aging, Closeouts, Credits, Disposal & PDF Receipts', () {
    setUp(() {
      InMemoryFinanceRepository.seedInvoices([]);
      InMemoryFeeAdjustmentsRepository.shared.reset();
    });

    test('Fiscal period lock blocks payments, closeouts & refunds until reopened', () async {
      final repo = InMemoryFinanceRepository();
      final complete = EnterpriseCompleteService();
      final finance = FinanceService(repo, students: InMemoryStudentRepository())
        ..bindFiscalPeriodGuard(complete.assertDateInOpenPeriod);

      InMemoryFinanceRepository.seedInvoices([
        InvoiceSummary(
          id: 'inv-1',
          studentId: 'stu-1',
          studentName: 'Amina Juma',
          invoiceNo: 'INV-2026-001',
          amountDue: 500000,
          amountPaid: 0,
          status: 'PENDING',
          bankControlNumber: '99123456',
          dueDate: '2026-02-01',
        ),
      ]);

      await complete.closeFiscalPeriod(
        'sch-1',
        'chief-1',
        periodKey: '2026-02',
        startDate: '2026-02-01',
        endDate: '2026-02-28',
      );

      await expectLater(
        () => finance.registerPayment(
          invoiceId: 'inv-1',
          amount: 100000,
          method: 'CASH',
          receiverUserId: 'cashier-1',
          schoolId: 'sch-1',
          actorUserId: 'cashier-1',
          paymentDate: '2026-02-15',
        ),
        throwsStateError,
      );

      await expectLater(
        () => finance.payByControlNumber(
          schoolId: 'sch-1',
          controlNumber: '99123456',
          amount: 100000,
          receiverUserId: 'cashier-1',
          actorUserId: 'cashier-1',
          paymentDate: '2026-02-15',
        ),
        throwsStateError,
      );

      await expectLater(
        () => finance.submitCashCloseout(
          schoolId: 'sch-1',
          cashierId: 'cashier-1',
          countedCashTzs: 50000,
          date: '2026-02-15',
        ),
        throwsStateError,
      );

      await complete.reopenFiscalPeriod('sch-1', 'chief-1', periodKey: '2026-02');
      final ok = await finance.registerPayment(
        invoiceId: 'inv-1',
        amount: 100000,
        method: 'CASH',
        receiverUserId: 'cashier-1',
        schoolId: 'sch-1',
        actorUserId: 'cashier-1',
        paymentDate: '2026-02-15',
      );
      expect(ok['status'], 'POSTED');
    });

    test('Budget overrun guard blocks exceeding PO unless overridden', () async {
      final complete = EnterpriseCompleteService();
      final suite = EnterpriseSuiteService()..bindBudgetProvider(complete.listBudgets);

      await complete.upsertBudget('sch-1', {
        'department': 'Laboratory',
        'accountCode': '5200',
        'fiscalYear': '2026',
        'allocatedTzs': 500000,
      });

      final first = await suite.createPurchaseOrder('sch-1', 'proc-1', {
        'vendorName': 'SciSupply Ltd',
        'department': 'Laboratory',
        'totalTzs': 300000,
        'submitNow': true,
      });
      expect((first['budgetCheck'] as Map)['projectedTzs'], 300000);

      await expectLater(
        () => suite.createPurchaseOrder('sch-1', 'proc-1', {
          'vendorName': 'SciSupply Ltd',
          'department': 'Laboratory',
          'totalTzs': 250000,
        }),
        throwsStateError,
      );

      final overridden = await suite.createPurchaseOrder('sch-1', 'proc-1', {
        'vendorName': 'SciSupply Ltd',
        'department': 'Laboratory',
        'totalTzs': 250000,
        'allowOverBudgetOverride': true,
      });
      expect((overridden['budgetCheck'] as Map)['overridden'], isTrue);
    });

    test('Chart of Accounts upsert, Cashier closeout SoD, Credits/Transfers & Adjustment approval SoD', () async {
      final repo = InMemoryFinanceRepository();
      final finance = FinanceService(repo);
      final adjustments = InMemoryFeeAdjustmentsRepository.shared;

      InMemoryFinanceRepository.seedInvoices([
        InvoiceSummary(
          id: 'inv-a',
          studentId: 'stu-a',
          studentName: 'Musa One',
          invoiceNo: 'INV-A',
          amountDue: 400000,
          amountPaid: 0,
          status: 'PENDING',
          dueDate: '2025-10-01',
        ),
        InvoiceSummary(
          id: 'inv-b',
          studentId: 'stu-b',
          studentName: 'Halima Sibling',
          invoiceNo: 'INV-B',
          amountDue: 300000,
          amountPaid: 0,
          status: 'PENDING',
          dueDate: '2026-12-30',
        ),
      ]);

      await finance.upsertAccount(
        schoolId: 'sch-1',
        code: '5450',
        name: 'Laboratory Reagents',
        type: 'EXPENSE',
        normalBalance: 'DEBIT',
      );
      final accts = await finance.listAccounts('sch-1');
      expect(accts.any((a) => a['code'] == '5450' && a['name'] == 'Laboratory Reagents'), isTrue);

      // Payment & EOD cash closeout + SoD check
      await finance.registerPayment(
        invoiceId: 'inv-a',
        amount: 120000,
        method: 'CASH',
        receiverUserId: 'cashier-1',
        schoolId: 'sch-1',
        actorUserId: 'cashier-1',
      );
      final closeout = await finance.submitCashCloseout(
        schoolId: 'sch-1',
        cashierId: 'cashier-1',
        countedCashTzs: 118000,
      );
      expect(closeout['expectedCashTzs'], 120000);
      expect(closeout['varianceTzs'], -2000);

      await expectLater(
        () => finance.decideCashCloseout(
          schoolId: 'sch-1',
          closeoutId: closeout['id'] as String,
          actorUserId: 'cashier-1',
          approve: true,
        ),
        throwsStateError,
      );
      final approvedCloseout = await finance.decideCashCloseout(
        schoolId: 'sch-1',
        closeoutId: closeout['id'] as String,
        actorUserId: 'chief-1',
        approve: true,
      );
      expect(approvedCloseout['status'], 'APPROVED');

      // Sibling balance transfer credit request + SoD
      final transferReq = await finance.requestCreditRefund(
        schoolId: 'sch-1',
        studentId: 'stu-a',
        targetStudentId: 'stu-b',
        creditType: 'TRANSFER',
        amountTzs: 50000,
        reason: 'Overpayment sibling transfer',
        actorUserId: 'cashier-1',
      );
      final approvedTransfer = await finance.decideCreditRefund(
        schoolId: 'sch-1',
        creditRefundId: transferReq['id'] as String,
        actorUserId: 'chief-1',
        approve: true,
      );
      expect(approvedTransfer['status'], 'APPROVED');
      expect((approvedTransfer['transferPayment'] as Map)['amount'], 50000);

      // Waiver pending approval does not deduct until decided ACTIVE
      final adj = await adjustments.save(
        schoolId: 'sch-1',
        studentId: 'stu-a',
        type: 'WAIVER',
        amountTzs: 40000,
        reason: 'Merit',
        status: 'PENDING_APPROVAL',
      );
      expect(await adjustments.totalForStudent('stu-a'), 0);
      await adjustments.decide(schoolId: 'sch-1', adjustmentId: adj['id'] as String, approve: true);
      expect(await adjustments.totalForStudent('stu-a'), 40000);

      // AR Aging buckets + Reminders
      final aging = await finance.arAgingReport('sch-1', asOfDate: '2026-06-01');
      expect((aging['buckets'] as Map)['days90Plus'], 280000);
      expect((aging['buckets'] as Map)['current'], 250000);
      final reminded = await finance.sendOverdueReminders('sch-1', actorUserId: 'chief-1', asOfDate: '2026-06-01');
      expect(reminded['remindedCount'], 1);

      // PDF fee receipt generation
      final pdfDoc = await finance.exportReceiptPdf(schoolId: 'sch-1', invoiceId: 'inv-a');
      expect(pdfDoc['mimeType'], 'application/pdf');
      final pdfHeader = utf8.decode(base64Decode(pdfDoc['base64'] as String).take(5).toList());
      expect(pdfHeader, '%PDF-');
    });

    test('Asset disposal posts balanced GL journal & reconciliation matches GL references', () async {
      final suite = EnterpriseSuiteService();
      final complete = EnterpriseCompleteService();

      final asset = await suite.registerAsset('sch-1', {
        'assetTag': 'BUS-09',
        'name': 'School Minibus',
        'purchaseCostTzs': 10000000,
      });
      final disposed = await suite.disposeAsset('sch-1', 'chief-1', asset['id'] as String, {
        'proceedsTzs': 7500000,
        'reason': 'Fleet replacement',
      });
      expect(disposed['status'], 'DISPOSED');
      final je = disposed['journalEntry'] as Map<String, dynamic>;
      expect(je['totalDebit'], 10000000);
      expect(je['totalCredit'], 10000000);

      complete.recordInMemoryGlEntry({
        'schoolId': 'sch-1',
        'reference': 'DEP-REF-77',
        'description': 'Deposit',
        'totalDebit': 450000,
        'totalCredit': 450000,
        'lines': [
          {'accountCode': '1100', 'debit': 450000, 'credit': 0},
          {'accountCode': '4000', 'debit': 0, 'credit': 450000},
        ],
      });
      final rec = await complete.reconcileBankStatement('sch-1', {
        'reconciliationType': 'BANK',
        'lines': [
          {'reference': 'DEP-REF-77', 'amountTzs': 450000},
        ],
      });
      expect(rec['matchedCount'], 1);
      expect(rec['unmatchedCount'], 0);
      expect(rec['status'], 'RECONCILED');
    });
  });
}
