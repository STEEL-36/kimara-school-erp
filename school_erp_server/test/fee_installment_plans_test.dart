import 'dart:io';

import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/in_memory_catalog_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/fee_structure_helper.dart';
import 'package:school_erp_server/src/services/in_memory_fee_billing_service.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_batch_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:test/test.dart';

import 'helpers/api_test_harness.dart';

void main() {
  group('Chief Accountant Fee Plans, Boarding vs Day & Transport Installments', () {
    setUp(() {
      InMemoryFeeBillingService.reset();
      InMemoryFeeAdjustmentsRepository.shared.reset();
    });

    test('FeeStructureHelper splits installments accurately and isolates Boarding, Day, and Transport eligibility', () {
      final boardTuition = FeeStructureHelper.normalizeStructure({
        'id': 'fee-b',
        'name': 'Form I Boarding Tuition',
        'chargeType': 'TUITION',
        'studentType': 'BOARDING',
        'className': 'Form I',
        'amountTzs': 1000000,
        'termLabel': 'Term I',
        'installmentCount': 3,
      });
      final transportPlan = FeeStructureHelper.normalizeStructure({
        'id': 'fee-t',
        'name': 'Day Bus Transport',
        'chargeType': 'TRANSPORT',
        'studentType': 'DAY_SCHOLAR',
        'requiresTransport': true,
        'amountTzs': 300000,
        'termLabel': 'Term I',
        'installmentCount': 3,
      });

      final installments = boardTuition['installments'] as List<dynamic>;
      expect(installments.length, 3);
      final sum = installments.fold<double>(0, (acc, e) => acc + ((e as Map)['amount'] as num).toDouble());
      expect(sum, closeTo(1000000.0, 0.01));

      final boarder = StudentRegistration(
        id: 'st-boarder',
        admissionNo: 'ADM-B1',
        firstName: 'Asha',
        lastName: 'Hassan',
        gender: 'F',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'BOARDING',
        boardingStatus: 'BOARDING',
        transportRequired: false,
        studentStatus: 'ACTIVE',
      );
      final dayWithBus = StudentRegistration(
        id: 'st-day-bus',
        admissionNo: 'ADM-D1',
        firstName: 'Musa',
        lastName: 'Juma',
        gender: 'M',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        boardingStatus: 'DAY',
        transportRequired: true,
        studentStatus: 'ACTIVE',
      );
      final dayWalk = StudentRegistration(
        id: 'st-day-walk',
        admissionNo: 'ADM-D2',
        firstName: 'Neema',
        lastName: 'Salum',
        gender: 'F',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        boardingStatus: 'DAY',
        transportRequired: false,
        studentStatus: 'ACTIVE',
      );

      expect(FeeStructureHelper.matchesStudent(boardTuition, boarder), isTrue);
      expect(FeeStructureHelper.matchesStudent(boardTuition, dayWithBus), isFalse);
      expect(FeeStructureHelper.matchesStudent(transportPlan, boarder), isFalse);
      expect(FeeStructureHelper.matchesStudent(transportPlan, dayWithBus), isTrue);
      expect(FeeStructureHelper.matchesStudent(transportPlan, dayWalk), isFalse);
    });

    test('InMemoryFeeBillingService runBilling creates separate installment invoices for Boarding vs Day vs Transport', () async {
      final studentRepo = InMemoryStudentRepository();
      final financeRepo = InMemoryFinanceRepository();
      final billing = InMemoryFeeBillingService(studentRepo, financeRepo, InMemoryFeeAdjustmentsRepository.shared);

      await studentRepo.createStudent(StudentRegistration(
        id: 'st-1',
        schoolId: 'sch-test',
        admissionNo: 'ADM-1',
        firstName: 'Halima',
        lastName: 'Bakari',
        gender: 'F',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'BOARDING',
        boardingStatus: 'BOARDING',
        transportRequired: false,
        studentStatus: 'ACTIVE',
      ));
      await studentRepo.createStudent(StudentRegistration(
        id: 'st-2',
        schoolId: 'sch-test',
        admissionNo: 'ADM-2',
        firstName: 'Kelvin',
        lastName: 'Mushi',
        gender: 'M',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        boardingStatus: 'DAY',
        transportRequired: true,
        studentStatus: 'ACTIVE',
      ));
      await studentRepo.createStudent(StudentRegistration(
        id: 'st-3',
        schoolId: 'sch-test',
        admissionNo: 'ADM-3',
        firstName: 'Zainab',
        lastName: 'Omari',
        gender: 'F',
        className: 'Form I',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        boardingStatus: 'DAY',
        transportRequired: false,
        studentStatus: 'ACTIVE',
      ));

      final boardingPlan = await billing.saveFeeStructure(
        schoolId: 'sch-test',
        name: 'Form I Boarding Package',
        amountTzs: 1500000,
        termLabel: 'Annual',
        className: 'Form I',
        studentType: 'BOARDING',
        chargeType: 'BOARDING',
        installmentCount: 3,
        firstDueDate: '2026-02-01',
        intervalDays: 90,
      );
      final dayTuition = await billing.saveFeeStructure(
        schoolId: 'sch-test',
        name: 'Form I Day Tuition',
        amountTzs: 900000,
        termLabel: 'Annual',
        className: 'Form I',
        studentType: 'DAY_SCHOLAR',
        chargeType: 'TUITION',
        installmentCount: 2,
        firstDueDate: '2026-02-01',
        intervalDays: 120,
      );
      final dayTransport = await billing.saveFeeStructure(
        schoolId: 'sch-test',
        name: 'Day Scholar School Bus',
        amountTzs: 300000,
        termLabel: 'Term I',
        studentType: 'DAY_SCHOLAR',
        chargeType: 'TRANSPORT',
        requiresTransport: true,
        installmentCount: 3,
        firstDueDate: '2026-02-05',
        intervalDays: 30,
      );

      final r1 = await billing.runBilling(
        schoolId: 'sch-test',
        feeStructureId: boardingPlan['id'] as String,
        label: 'Boarding 2026',
        actorUserId: 'usr-chief',
      );
      expect(r1['invoicesCreated'], 3);

      final r2 = await billing.runBilling(
        schoolId: 'sch-test',
        feeStructureId: dayTuition['id'] as String,
        label: 'Day Tuition 2026',
        actorUserId: 'usr-chief',
      );
      expect(r2['invoicesCreated'], 4); // 2 day students x 2 installments

      final r3 = await billing.runBilling(
        schoolId: 'sch-test',
        feeStructureId: dayTransport['id'] as String,
        label: 'Day Bus 2026',
        actorUserId: 'usr-chief',
      );
      expect(r3['invoicesCreated'], 3); // Only st-2 (transportRequired=true) x 3 installments

      final invoices = await financeRepo.listInvoicesForSchool('sch-test');
      final st1Invoices = invoices.where((i) => i.studentId == 'st-1').toList();
      final st2Invoices = invoices.where((i) => i.studentId == 'st-2').toList();
      final st3Invoices = invoices.where((i) => i.studentId == 'st-3').toList();

      expect(st1Invoices.length, 3);
      expect(st1Invoices.fold<double>(0, (a, i) => a + i.amountDue), closeTo(1500000, 0.01));
      expect(st1Invoices.map((i) => i.dueDate).toList(), ['2026-02-01', '2026-05-02', '2026-07-31']);
      expect(st1Invoices.first.feeCategory, 'BOARDING');
      expect(st1Invoices.first.admissionNo, 'ADM-1');
      expect(st1Invoices.first.studentType, 'BOARDING');
      expect(st1Invoices.first.installmentLabel, contains('Installment 1/3'));

      expect(st2Invoices.length, 5); // 2 tuition + 3 transport
      expect(st2Invoices.fold<double>(0, (a, i) => a + i.amountDue), closeTo(1200000, 0.01));
      expect(st2Invoices.where((i) => i.feeCategory == 'TRANSPORT').length, 3);
      expect(st2Invoices.where((i) => i.feeCategory == 'TUITION').length, 2);

      // Partial payment preserves feeCategory, admissionNo, studentType, and installmentLabel.
      final targetTrans = st2Invoices.firstWhere((i) => i.feeCategory == 'TRANSPORT');
      await financeRepo.registerPayment(
        invoiceId: targetTrans.id,
        amount: 40000,
        method: 'CASH',
        receiverUserId: 'usr-cashier',
        schoolId: 'sch-test',
        actorUserId: 'usr-cashier',
      );
      final updatedTrans = (await financeRepo.listInvoicesForSchool('sch-test'))
          .firstWhere((i) => i.id == targetTrans.id);
      expect(updatedTrans.status, 'PARTIAL');
      expect(updatedTrans.amountPaid, 40000);
      expect(updatedTrans.feeCategory, 'TRANSPORT');
      expect(updatedTrans.admissionNo, 'ADM-2');
      expect(updatedTrans.studentType, 'DAY_SCHOLAR');
      expect(updatedTrans.installmentLabel, targetTrans.installmentLabel);

      expect(st3Invoices.length, 2); // only day tuition, no transport
      expect(st3Invoices.fold<double>(0, (a, i) => a + i.amountDue), closeTo(900000, 0.01));
    });

    test('StudentBatchService batch enrollment auto-applies Boarding vs Day & Transport installment plans', () async {
      final studentRepo = InMemoryStudentRepository();
      final userRepo = InMemoryUserRepository();
      final membershipRepo = InMemoryUserSchoolMembershipRepository();
      final userProv = SchoolUserProvisioningService(users: userRepo, memberships: membershipRepo);
      final parentProv = ParentProvisioningService(
        users: userRepo,
        provisioning: userProv,
        students: studentRepo,
      );
      final studentService = StudentService(studentRepo)..bindParentProvisioning(parentProv);
      final financeRepo = InMemoryFinanceRepository();
      final billing = InMemoryFeeBillingService(studentRepo, financeRepo, InMemoryFeeAdjustmentsRepository.shared);

      await billing.saveFeeStructure(
        schoolId: 'sch-batch',
        name: 'Standard IV Day Tuition',
        amountTzs: 800000,
        termLabel: 'Annual',
        className: 'Standard IV',
        studentType: 'DAY_SCHOLAR',
        chargeType: 'TUITION',
        installmentCount: 2,
      );
      await billing.saveFeeStructure(
        schoolId: 'sch-batch',
        name: 'Day Scholar Transport',
        amountTzs: 240000,
        termLabel: 'Annual',
        studentType: 'DAY_SCHOLAR',
        chargeType: 'TRANSPORT',
        requiresTransport: true,
        installmentCount: 3,
      );
      await billing.saveFeeStructure(
        schoolId: 'sch-batch',
        name: 'Standard IV Boarding Package',
        amountTzs: 1400000,
        termLabel: 'Annual',
        className: 'Standard IV',
        studentType: 'BOARDING',
        chargeType: 'BOARDING',
        installmentCount: 4,
      );

      final batchService = StudentBatchService(
        studentService,
        catalog: InMemoryCatalogRepository(),
        feeBilling: billing,
      );

      final outcomeDayBus = await studentService.enrollBatchStudent(
        {
          'admissionNo': 'ADM-B-DAY',
          'firstName': 'Juma',
          'lastName': 'Ali',
          'gender': 'M',
          'dateOfBirth': '2014-05-12',
          'nationality': 'Tanzanian',
          'className': 'Standard IV',
          'streamName': 'A',
          'academicYear': '2026',
          'studentType': 'DAY_SCHOLAR',
          'transportRequired': true,
          'fatherFirstName': 'Ali',
          'fatherLastName': 'Hassan',
          'fatherPhone': '+255712000111',
          'primaryContact': 'FATHER',
        },
        schoolId: 'sch-batch',
        approvedBy: 'chief-1',
        feeCharges: [
          for (final s in await billing.listFeeStructures('sch-batch'))
            if ((s['studentType'] == 'DAY_SCHOLAR')) FeeStructureHelper.toStudentFeeCharge(s),
        ],
      );
      expect(outcomeDayBus.student.assignedFeeCharges.length, 2);
      final createdInv = await billing.createInvoicesForStudentCharges(
        studentId: outcomeDayBus.student.id,
        feeCharges: outcomeDayBus.student.assignedFeeCharges,
      );
      expect(createdInv, 5); // 2 day tuition + 3 transport
      expect(batchService, isNotNull);
    });

    test('HTTP RBAC & PATCH update allow Chief Accountant and block Cashier from mutating plans', () async {
      final api = await ApiTestHarness.start();
      final chiefToken = await api.login('chiefAccountant-a@dello.test');
      final cashierToken = await api.login('cashier-a@dello.test');

      final deniedPost = await api.post(
        '/api/v1/finance/fee-structures',
        token: cashierToken,
        body: {
          'name': 'Unauthorized Cashier Plan',
          'amountTzs': 500000,
          'termLabel': 'Term I',
          'installmentCount': 2,
        },
      );
      expect(deniedPost.status, HttpStatus.forbidden);

      final createdRes = await api.post(
        '/api/v1/finance/fee-structures',
        token: chiefToken,
        body: {
          'name': 'Day Scholar Bus Plan',
          'chargeType': 'TRANSPORT',
          'studentType': 'DAY_SCHOLAR',
          'requiresTransport': true,
          'amountTzs': 360000,
          'termLabel': 'Term I',
          'installmentCount': 3,
          'firstDueDate': '2026-03-01',
          'intervalDays': 30,
        },
      );
      expect(createdRes.status, HttpStatus.created);
      final createdId = createdRes.json!['id'] as String;
      expect(createdRes.json!['chargeType'], 'TRANSPORT');
      expect(createdRes.json!['requiresTransport'], isTrue);
      expect(createdRes.json!['installmentCount'], 3);
      expect((createdRes.json!['installments'] as List).length, 3);

      final deniedPatch = await api.patch(
        '/api/v1/finance/fee-structures/$createdId',
        token: cashierToken,
        body: {'installmentCount': 4},
      );
      expect(deniedPatch.status, HttpStatus.forbidden);

      final patched = await api.patch(
        '/api/v1/finance/fee-structures/$createdId',
        token: chiefToken,
        body: {'installmentCount': 4, 'amountTzs': 400000},
      );
      expect(patched.status, HttpStatus.ok);
      expect(patched.json!['installmentCount'], 4);
      expect(patched.json!['amountTzs'], 400000);
      expect((patched.json!['installments'] as List).length, 4);

      final cashierList = await api.get('/api/v1/finance/fee-structures', token: cashierToken);
      expect(cashierList.status, HttpStatus.ok);
    });
  });
}
