import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/http/enterprise_complete_routes.dart';
import 'package:school_erp_server/src/http/enterprise_suite_routes.dart';
import 'package:school_erp_server/src/http/hr_routes.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/hr_staff_batch_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';
import 'package:school_erp_server/src/services/student_batch_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:test/test.dart';

TenantContext _tenantFor(ErpRole role, String userId, {String schoolId = 'sch-1'}) {
  return TenantContext(
    user: AuthUser(
      id: userId,
      email: '$userId@chalinze.tz',
      fullName: 'User $userId',
      roleCodes: [role.name],
    ),
    claims: JwtClaims(
      userId: userId,
      roles: [role.name],
      institutionId: schoolId,
      activeRole: role.name,
      expiresAtEpoch: 4102444800,
    ),
    activeRole: role,
  );
}

void _writeJson(HttpResponse res, int status, Map<String, dynamic> body) {
  res
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
}

Future<({int status, Map<String, dynamic> body})> _sendRequest(
  int port,
  String method,
  String path,
  ErpRole role, {
  Map<String, dynamic>? body,
}) async {
  final client = HttpClient();
  try {
    final req = await client.open(method, '127.0.0.1', port, path);
    req.headers.set('x-test-role', role.name);
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
    }
    final res = await req.close();
    final raw = await utf8.decoder.bind(res).join();
    final parsed = raw.trim().isEmpty ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(raw) as Map);
    return (status: res.statusCode, body: parsed);
  } finally {
    client.close();
  }
}

void main() {
  const schoolId = 'sch-1';

  group('3-Role Accounting Segregation of Duties (RBAC Matrix)', () {
    final rbac = RbacService();

    test('Cashier allowed fee collection, daily report & petty cash disbursement ONLY', () {
      expect(rbac.canViewStudentFees(ErpRole.cashier), isTrue);
      expect(rbac.canCollectStudentFees(ErpRole.cashier), isTrue);
      expect(rbac.canDisbursePettyCash(ErpRole.cashier), isTrue);
      expect(rbac.canViewDailyCashReport(ErpRole.cashier), isTrue);
      expect(rbac.canRequestReceiptVoid(ErpRole.cashier), isTrue);

      // Cashier strictly blocked from:
      expect(rbac.canManageProcurement(ErpRole.cashier), isFalse);
      expect(rbac.canApproveProcurementAndVouchers(ErpRole.cashier), isFalse);
      expect(rbac.canManageFeeStructuresAndWaivers(ErpRole.cashier), isFalse);
      expect(rbac.canVoidOrAdjustReceipts(ErpRole.cashier), isFalse);
      expect(rbac.canApprovePettyCash(ErpRole.cashier), isFalse);
      expect(rbac.canManageAccountingLedgerAndReconciliation(ErpRole.cashier), isFalse);
      expect(rbac.canAccessHr(ErpRole.cashier), isFalse);
      expect(rbac.canProcessPayroll(ErpRole.cashier), isFalse);
    });

    test('Procurement Accountant allowed POs/GRN/3-way match/vouchers/assets ONLY', () {
      expect(rbac.canManageProcurement(ErpRole.procurementAccountant), isTrue);
      expect(rbac.canViewProcurement(ErpRole.procurementAccountant), isTrue);
      expect(rbac.canManageStore(ErpRole.procurementAccountant), isTrue);

      // Procurement Accountant strictly blocked from:
      expect(rbac.canViewStudentFees(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canCollectStudentFees(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canDisbursePettyCash(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canApproveProcurementAndVouchers(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canManageAccountingLedgerAndReconciliation(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canAccessHr(ErpRole.procurementAccountant), isFalse);
      expect(rbac.canProcessPayroll(ErpRole.procurementAccountant), isFalse);
    });

    test('Chief Accountant allowed approvals, voids, payroll, reconciliation & GL; blocked from routine receipting & PO creation', () {
      expect(rbac.canApproveProcurementAndVouchers(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canVoidOrAdjustReceipts(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canManageFeeStructuresAndWaivers(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canApprovePettyCash(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canManageAccountingLedgerAndReconciliation(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canViewAccountingReports(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canAccessHr(ErpRole.chiefAccountant), isTrue);
      expect(rbac.canProcessPayroll(ErpRole.chiefAccountant), isTrue);

      // Chief Accountant segregation controls:
      expect(rbac.canCollectStudentFees(ErpRole.chiefAccountant), isFalse);
      expect(rbac.canManageProcurement(ErpRole.chiefAccountant), isFalse);
    });
  });

  group('Multi-Step Workflows & Server SoD Enforcement', () {
    test('Fee collection -> control number -> void request -> Chief Accountant void approval reverses invoice & GL', () async {
      InMemoryFinanceRepository.seedInvoices([
        InvoiceSummary(
          id: 'inv-100',
          studentId: 'std-100',
          studentName: 'Amina Hassan',
          invoiceNo: 'INV-2026-100',
          amountDue: 450000,
          amountPaid: 0,
          status: 'PENDING',
        ),
      ]);
      final repo = InMemoryFinanceRepository();
      final svc = FinanceService(repo);

      final pay = await svc.registerPayment(
        invoiceId: 'inv-100',
        amount: 200000,
        method: 'MOBILE_MONEY',
        receiverUserId: 'cashier-1',
        schoolId: schoolId,
        actorUserId: 'cashier-1',
        controlNumber: '991230004567',
      );
      expect(pay['status'], 'POSTED');
      expect(pay['controlNumber'], '991230004567');

      final daily = await svc.dailyCashCollectionReport(schoolId);
      expect(daily['totalCollectedTzs'], 200000.0);
      expect((daily['byMethodTzs'] as Map)['MOBILE_MONEY'], 200000.0);

      await svc.requestPaymentVoid(
        paymentId: pay['id'] as String,
        schoolId: schoolId,
        actorUserId: 'cashier-1',
        reason: 'Duplicate bank slip entry',
      );

      // Self-approval by requestor must fail
      await expectLater(
        () => svc.decidePaymentVoid(
          paymentId: pay['id'] as String,
          schoolId: schoolId,
          actorUserId: 'cashier-1',
          approve: true,
        ),
        throwsStateError,
      );

      // Chief Accountant approves void -> invoice reverts to PENDING with 0 paid + reversal GL entry
      final voided = await svc.decidePaymentVoid(
        paymentId: pay['id'] as String,
        schoolId: schoolId,
        actorUserId: 'chief-1',
        approve: true,
      );
      expect(voided['status'], 'VOIDED');
      expect((voided['reversalJournalEntry'] as Map)['referenceType'], 'PAYMENT_VOID');

      final invAfter = (await svc.listInvoices(schoolId: schoolId)).first;
      expect(invAfter.amountPaid, 0.0);
      expect(invAfter.status, 'PENDING');
    });

    test('Permanent per-student control number installment allocation & duplicate-safe bank statement import', () async {
      final studentRepo = InMemoryStudentRepository();
      await studentRepo.createStudent(
        StudentRegistration(
          id: 'std-ctrl-1',
          schoolId: schoolId,
          admissionNo: 'ADM-CTRL-1',
          bankControlNumber: '991230001111',
          firstName: 'Zainab',
          lastName: 'Omari',
          gender: 'FEMALE',
          className: 'Form 1',
          streamName: 'A',
          academicYear: '2026',
          studentType: 'DAY_SCHOLAR',
          studentStatus: 'ACTIVE',
        ),
      );
      InMemoryFinanceRepository.seedInvoices([
        InvoiceSummary(
          id: 'inv-ctrl-1',
          studentId: 'std-ctrl-1',
          studentName: 'Zainab Omari',
          invoiceNo: 'INV-CTRL-01',
          amountDue: 300000,
          amountPaid: 0,
          status: 'PENDING',
          bankControlNumber: '991230001111',
        ),
        InvoiceSummary(
          id: 'inv-ctrl-2',
          studentId: 'std-ctrl-1',
          studentName: 'Zainab Omari',
          invoiceNo: 'INV-CTRL-02',
          amountDue: 200000,
          amountPaid: 0,
          status: 'PENDING',
          bankControlNumber: '991230001111',
        ),
      ]);
      final svc = FinanceService(InMemoryFinanceRepository(), students: studentRepo);

      // 1st installment pays 120,000 -> inv-ctrl-1 becomes PARTIAL
      final firstInstallment = await svc.payByControlNumber(
        schoolId: schoolId,
        controlNumber: '991230001111',
        amount: 120000,
        bankReference: 'NMB-REF-001',
        receiverUserId: 'cashier-1',
        actorUserId: 'cashier-1',
      );
      expect(firstInstallment['studentId'], 'std-ctrl-1');
      var invs = await svc.listInvoices(schoolId: schoolId);
      expect(invs.firstWhere((i) => i.id == 'inv-ctrl-1').amountPaid, 120000.0);
      expect(invs.firstWhere((i) => i.id == 'inv-ctrl-1').status, 'PARTIAL');

      // CSV bank statement upload containing:
      // - duplicate NMB-REF-001 (skipped)
      // - new NMB-REF-002 for 230,000 (finishes remaining 180,000 on inv-ctrl-1 -> PAID, spills 50,000 -> inv-ctrl-2 PARTIAL)
      // - unknown control number (UNMATCHED)
      const csv = 'Control Number,Amount,Bank Reference\n'
          '991230001111,120000,NMB-REF-001\n'
          '991230001111,230000,NMB-REF-002\n'
          '999999999999,50000,NMB-REF-003\n';
      final imp = await svc.importBankStatementInstallments(
        schoolId: schoolId,
        actorUserId: 'cashier-1',
        fileName: 'nmb_statement.csv',
        fileBase64: base64Encode(utf8.encode(csv)),
      );
      expect(imp['postedCount'], 1);
      expect(imp['duplicateCount'], 1);
      expect(imp['unmatchedCount'], 1);
      expect(imp['totalPostedTzs'], 230000.0);

      invs = await svc.listInvoices(schoolId: schoolId);
      final inv1 = invs.firstWhere((i) => i.id == 'inv-ctrl-1');
      final inv2 = invs.firstWhere((i) => i.id == 'inv-ctrl-2');
      expect(inv1.amountPaid, 300000.0);
      expect(inv1.status, 'PAID');
      expect(inv2.amountPaid, 50000.0);
      expect(inv2.status, 'PARTIAL');

      // Chief Accountant assigns permanent control number during admission finance step (assignFinance)
      final studentSvc = StudentService(studentRepo);
      await studentRepo.createStudent(
        StudentRegistration(
          id: 'std-adm-ctrl',
          schoolId: schoolId,
          admissionNo: 'ADM-CTRL-2',
          firstName: 'Bakari',
          lastName: 'Mwinyi',
          gender: 'MALE',
          className: 'Form 1',
          streamName: 'A',
          academicYear: '2026',
          studentType: 'DAY_SCHOLAR',
          studentStatus: 'PENDING_APPROVAL',
          academicApprovalStatus: 'ACCEPTED',
          transportApprovalStatus: 'NOT_APPLICABLE',
          boardingApprovalStatus: 'NOT_APPLICABLE',
          financeApprovalStatus: 'PENDING',
        ),
      );
      final approved = await studentSvc.assignFinance(
        studentId: 'std-adm-ctrl',
        feeCharges: [
          {
            'label': 'Term I Tuition',
            'chargeType': 'INSTALLMENT',
            'installments': [
              {'label': 'Installment 1', 'amount': 350000},
            ],
          },
        ],
        approvedBy: 'chief-1',
        bankControlNumber: '991230002222',
      );
      expect(approved.bankControlNumber, '991230002222');
      expect(approved.studentStatus, 'ACTIVE');

      // Duplicate control number across another student must fail
      await expectLater(
        () => studentSvc.assignStudentControlNumber(
          studentId: 'std-adm-ctrl',
          schoolId: schoolId,
          bankControlNumber: '991230001111',
        ),
        throwsStateError,
      );

      // Chief Accountant can update control number cleanly when unique
      final updatedCtrl = await studentSvc.assignStudentControlNumber(
        studentId: 'std-adm-ctrl',
        schoolId: schoolId,
        bankControlNumber: '991230003333',
      );
      expect(updatedCtrl.bankControlNumber, '991230003333');
    });

    test('Student & Staff batch templates and admissions enforce chosen school structure and levels', () async {
      final configRepo = InMemorySchoolConfigRepository.test();
      const primaryDaySchoolId = 'sch-primary-day';
      final primaryStruct = SchoolStructure.fromType(
        id: 'str-prim',
        schoolId: primaryDaySchoolId,
        type: SchoolStructureType.primary,
        boardingEnabled: false,
        transportEnabled: false,
        createdAt: '2026-01-01T00:00:00Z',
      );
      await configRepo.saveSchoolStructure(primaryStruct);
      await configRepo.replaceClasses(
        primaryDaySchoolId,
        SchoolStructureCatalog.generateAcademicLevelsFromStructure(
          schoolId: primaryDaySchoolId,
          structure: primaryStruct,
        ),
      );

      final studentRepo = InMemoryStudentRepository();
      final studentSvc = StudentService(studentRepo)..bindSchoolConfig(configRepo);
      final studentBatch = StudentBatchService(studentSvc, schoolConfig: configRepo);

      // Student template for primary-day school contains Standard I..VII, NEVER Form 1 or BOARDING
      final stuTemplateBytes = await studentBatch.generateTemplateBytesForSchool(schoolId: primaryDaySchoolId);
      final stuBook = Excel.decodeBytes(stuTemplateBytes);
      final stuSampleRow = stuBook.tables['Students']!.rows[1].map((c) => '${c?.value ?? ''}').toList();
      expect(stuSampleRow.contains('Standard I'), isTrue);
      expect(stuSampleRow.contains('Form 1'), isFalse);

      final optCols = stuBook.tables['Options']!;
      final optHeaders = optCols.rows.first.map((c) => '${c?.value ?? ''}').toList();
      final classCol = optHeaders.indexOf('className');
      final classValues = [
        for (var r = 1; r < optCols.rows.length; r++)
          if (classCol < optCols.rows[r].length && '${optCols.rows[r][classCol]?.value ?? ''}'.isNotEmpty)
            '${optCols.rows[r][classCol]?.value}',
      ];
      expect(classValues, contains('Standard I'));
      expect(classValues.any((c) => c.toLowerCase().contains('form')), isFalse);

      // Single admission rejects Form I or BOARDING for a Primary-only Day school
      await expectLater(
        () => studentSvc.admitStudent({
          'schoolId': primaryDaySchoolId,
          'admissionNo': 'ADM-BAD-CLS',
          'firstName': 'Asha',
          'lastName': 'Juma',
          'gender': 'FEMALE',
          'dateOfBirth': '2012-01-01',
          'nationality': 'Tanzanian',
          'className': 'Form I',
          'streamName': 'A',
          'academicYear': '2026',
          'studentType': 'DAY_SCHOLAR',
        }),
        throwsArgumentError,
      );
      await expectLater(
        () => studentSvc.admitStudent({
          'schoolId': primaryDaySchoolId,
          'admissionNo': 'ADM-BAD-BRD',
          'firstName': 'Asha',
          'lastName': 'Juma',
          'gender': 'FEMALE',
          'dateOfBirth': '2016-01-01',
          'nationality': 'Tanzanian',
          'className': 'Standard I',
          'streamName': 'A',
          'academicYear': '2026',
          'studentType': 'BOARDING',
        }),
        throwsArgumentError,
      );

      // Staff batch template for primary-day school contains only Standard I..VII and excludes Head Matron / Driver
      final localRbac = RbacService();
      final hrSvc = HrService(
        InMemoryHrRepository.test(),
        WorkflowActionService(
          localRbac,
          WorkflowTransitionService(InMemoryWorkflowStateRepository()),
          InMemoryWorkflowActionRepository(),
        ),
        localRbac,
      );
      final staffBatch = HrStaffBatchService(hrSvc, schoolConfig: configRepo);
      final staffBytes = await staffBatch.generateTemplateBytesForSchool(schoolId: primaryDaySchoolId);
      final staffBook = Excel.decodeBytes(staffBytes);
      final staffOpt = staffBook.tables['Options']!;
      final staffHeaders = staffOpt.rows.first.map((c) => '${c?.value ?? ''}').toList();
      final staffClsCol = staffHeaders.indexOf('classesAssigned');
      final staffDesCol = staffHeaders.indexOf('allDesignations');
      final staffClasses = [
        for (var r = 1; r < staffOpt.rows.length; r++)
          if (staffClsCol < staffOpt.rows[r].length && '${staffOpt.rows[r][staffClsCol]?.value ?? ''}'.isNotEmpty)
            '${staffOpt.rows[r][staffClsCol]?.value}',
      ];
      final staffDesignations = [
        for (var r = 1; r < staffOpt.rows.length; r++)
          if (staffDesCol < staffOpt.rows[r].length && '${staffOpt.rows[r][staffDesCol]?.value ?? ''}'.isNotEmpty)
            '${staffOpt.rows[r][staffDesCol]?.value}',
      ];
      expect(staffClasses, contains('Standard I'));
      expect(staffClasses.any((c) => c.toLowerCase().contains('form')), isFalse);
      expect(staffDesignations, contains('Cashier'));
      expect(staffDesignations, contains('Chief Accountant'));
      expect(staffDesignations.contains('Head Matron'), isFalse);
      expect(staffDesignations.contains('Driver'), isFalse);
    });

    test('Procurement PO -> Self-Approval Blocked -> Chief Approves -> GRN -> 3-Way Match -> Voucher -> Paid + GL', () async {
      final suite = EnterpriseSuiteService();
      final vendor = await suite.upsertVendor(schoolId, 'proc-1', {'name': 'Pwani Food Suppliers', 'tinNumber': '104-555-001'});
      expect(vendor['name'], 'Pwani Food Suppliers');

      final po = await suite.createPurchaseOrder(schoolId, 'proc-1', {
        'vendorId': vendor['id'],
        'vendorName': 'Pwani Food Suppliers',
        'department': 'Kitchen',
        'totalTzs': 1250000,
        'submitNow': true,
      });
      expect(po['status'], 'SUBMITTED');

      // Self-approval block
      await expectLater(
        () => suite.decidePurchaseOrder(schoolId, po['id'] as String, 'proc-1', approve: true),
        throwsStateError,
      );

      final approvedPo = await suite.decidePurchaseOrder(schoolId, po['id'] as String, 'chief-1', approve: true);
      expect(approvedPo['status'], 'APPROVED');

      final grn = await suite.createGrn(schoolId, 'proc-1', {
        'poId': po['id'],
        'deliveryNoteRef': 'DN-8891',
        'totalReceivedTzs': 1250000,
      });
      expect(grn['poId'], po['id']);

      // Variance invoice must fail 3-way match and block voucher
      final badInv = await suite.recordSupplierInvoice(schoolId, 'proc-1', {
        'invoiceNumber': 'SINV-BAD',
        'poId': po['id'],
        'amountTzs': 1400000,
      });
      expect(badInv['threeWayMatchStatus'], 'VARIANCE');
      await expectLater(
        () => suite.createPaymentVoucher(schoolId, 'proc-1', {'supplierInvoiceId': badInv['id']}),
        throwsStateError,
      );

      // Exact 3-way match succeeds
      final goodInv = await suite.recordSupplierInvoice(schoolId, 'proc-1', {
        'invoiceNumber': 'SINV-OK',
        'poId': po['id'],
        'grnId': grn['id'],
        'amountTzs': 1250000,
      });
      expect(goodInv['threeWayMatchStatus'], 'MATCHED');

      final voucher = await suite.createPaymentVoucher(schoolId, 'proc-1', {'supplierInvoiceId': goodInv['id']});
      expect(voucher['status'], 'SUBMITTED');

      // Cannot authorize payout before approval, and preparer cannot self-approve
      await expectLater(
        () => suite.decidePaymentVoucher(schoolId, voucher['id'] as String, 'proc-1', approve: true),
        throwsStateError,
      );
      await expectLater(
        () => suite.markPaymentVoucherPaid(schoolId, voucher['id'] as String, 'chief-1'),
        throwsStateError,
      );

      final approvedV = await suite.decidePaymentVoucher(schoolId, voucher['id'] as String, 'chief-1', approve: true);
      expect(approvedV['status'], 'APPROVED');

      final paidV = await suite.markPaymentVoucherPaid(schoolId, voucher['id'] as String, 'chief-1');
      expect(paidV['status'], 'PAID');
      expect((paidV['journalEntry'] as Map)['totalDebit'], 1250000.0);
    });

    test('Petty cash requires Chief approval before Cashier disbursement & Control-Number reconciliation persists', () async {
      final complete = EnterpriseCompleteService();
      final pcv = await complete.createPettyCashVoucher(schoolId, 'cashier-1', {
        'payeeName': 'Juma Messenger',
        'purpose': 'Postal stamps',
        'amountTzs': 35000,
      });
      expect(pcv['status'], 'PENDING_APPROVAL');

      // Cashier cannot disburse pending voucher
      await expectLater(
        () => complete.disbursePettyCashVoucher(schoolId, pcv['id'] as String, 'cashier-1'),
        throwsStateError,
      );
      // Requester cannot self-approve
      await expectLater(
        () => complete.decidePettyCashVoucher(schoolId, pcv['id'] as String, 'cashier-1', approve: true),
        throwsStateError,
      );

      await complete.decidePettyCashVoucher(schoolId, pcv['id'] as String, 'chief-1', approve: true);
      final disbursed = await complete.disbursePettyCashVoucher(schoolId, pcv['id'] as String, 'cashier-1');
      expect(disbursed['status'], 'DISBURSED');

      final rec = await complete.reconcileBankStatement(
        schoolId,
        {
          'reconciliationType': 'CONTROL_NUMBER',
          'accountName': 'GePG Control Numbers',
          'knownReferences': ['991230004567'],
          'lines': [
            {'controlNumber': '991230004567', 'amountTzs': 200000},
            {'controlNumber': '991230009999', 'amountTzs': 50000},
          ],
        },
        actorId: 'chief-1',
      );
      expect(rec['matchedCount'], 1);
      expect(rec['unmatchedCount'], 1);
      expect(rec['status'], 'WITH_VARIANCE');
      expect((await complete.listBankReconciliations(schoolId)).length, 1);
    });

    test('HTTP endpoints enforce 403 cross-role boundaries across Suite, Complete, and HR routes', () async {
      final rbac = RbacService();
      final suite = EnterpriseSuiteService();
      final complete = EnterpriseCompleteService();
      final hr = HrService(
        InMemoryHrRepository.test(),
        WorkflowActionService(
          rbac,
          WorkflowTransitionService(InMemoryWorkflowStateRepository()),
          InMemoryWorkflowActionRepository(),
        ),
        rbac,
      );

      Future<TenantContext?> resolve(HttpRequest req) async {
        final rawRole = req.headers.value('x-test-role') ?? '';
        final role = ErpRole.values.firstWhere((r) => r.name == rawRole);
        return _tenantFor(role, 'usr-$rawRole', schoolId: schoolId);
      }

      final suiteRoutes = EnterpriseSuiteRoutes(service: suite, rbac: rbac, resolveTenant: resolve, writeJson: _writeJson);
      final completeRoutes = EnterpriseCompleteRoutes(service: complete, rbac: rbac, resolveTenant: resolve, writeJson: _writeJson);
      final hrRoutes = HrRoutes(service: hr, rbac: rbac, resolveTenant: resolve, writeJson: _writeJson);

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        if (await suiteRoutes.handle(req)) {
          await req.response.close();
          return;
        }
        if (await completeRoutes.handle(req)) {
          await req.response.close();
          return;
        }
        if (await hrRoutes.handle(req)) {
          await req.response.close();
          return;
        }
        _writeJson(req.response, HttpStatus.notFound, {'error': 'Not found'});
        await req.response.close();
      });

      try {
        // 1. Cashier blocked from creating PO, bank reconcile, GL, or viewing payroll
        expect((await _sendRequest(server.port, 'POST', '/api/v1/procurement/orders', ErpRole.cashier, body: {'vendorName': 'X', 'totalTzs': 100})).status, HttpStatus.forbidden);
        expect((await _sendRequest(server.port, 'POST', '/api/v1/accounting/bank-reconcile', ErpRole.cashier, body: {'lines': []})).status, HttpStatus.forbidden);
        expect((await _sendRequest(server.port, 'POST', '/api/v1/accounting/ledger-entries', ErpRole.cashier, body: {'lines': []})).status, HttpStatus.forbidden);
        expect((await _sendRequest(server.port, 'GET', '/api/v1/hr/payroll/runs', ErpRole.cashier)).status, HttpStatus.forbidden);

        // 2. Procurement Accountant allowed to create PO, blocked from approving it, paying voucher, petty cash, or payroll
        final poRes = await _sendRequest(
          server.port,
          'POST',
          '/api/v1/procurement/orders',
          ErpRole.procurementAccountant,
          body: {'vendorName': 'Stationery Ltd', 'totalTzs': 50000, 'submitNow': true},
        );
        expect(poRes.status, HttpStatus.created);
        final poId = poRes.body['id'] as String;
        expect((await _sendRequest(server.port, 'POST', '/api/v1/procurement/orders/$poId/decide', ErpRole.procurementAccountant, body: {'approve': true})).status, HttpStatus.forbidden);
        expect((await _sendRequest(server.port, 'GET', '/api/v1/hr/payroll/runs', ErpRole.procurementAccountant)).status, HttpStatus.forbidden);

        // 3. Chief Accountant blocked from creating routine PO, allowed to approve Procurement's PO and read payroll
        expect((await _sendRequest(server.port, 'POST', '/api/v1/procurement/orders', ErpRole.chiefAccountant, body: {'vendorName': 'Self PO', 'totalTzs': 100})).status, HttpStatus.forbidden);
        expect((await _sendRequest(server.port, 'POST', '/api/v1/procurement/orders/$poId/decide', ErpRole.chiefAccountant, body: {'approve': true})).status, HttpStatus.ok);
        expect((await _sendRequest(server.port, 'GET', '/api/v1/hr/payroll/runs', ErpRole.chiefAccountant)).status, HttpStatus.ok);
      } finally {
        await server.close(force: true);
      }
    });
  });
}
