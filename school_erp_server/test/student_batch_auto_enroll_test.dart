import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/in_memory_fee_billing_service.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_batch_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:test/test.dart';

void main() {
  group('StudentBatchService Full Auto-Enrollment', () {
    test('template includes full columns and one upload auto-enrolls across academics, parent, student, boarding, transport, and finance invoices', () async {
      InMemoryFeeBillingService.reset();
      InMemoryFeeAdjustmentsRepository.shared.reset();

      final studentRepo = InMemoryStudentRepository();
      final userRepo = InMemoryUserRepository();
      final membershipRepo = InMemoryUserSchoolMembershipRepository();
      final userProvisioning = SchoolUserProvisioningService(users: userRepo, memberships: membershipRepo);
      final parentProvisioning = ParentProvisioningService(
        users: userRepo,
        provisioning: userProvisioning,
        students: studentRepo,
      );
      final studentService = StudentService(studentRepo)..bindParentProvisioning(parentProvisioning);
      final financeRepo = InMemoryFinanceRepository();
      final feeBilling = InMemoryFeeBillingService(studentRepo, financeRepo, InMemoryFeeAdjustmentsRepository.shared);

      // Seed a school fee structure so day scholars without feeAmountTzs auto-match it.
      await feeBilling.saveFeeStructure(
        schoolId: 'sch-real',
        name: 'Standard III Tuition',
        amountTzs: 950000,
        termLabel: 'Term I',
        className: 'Standard III',
        studentType: 'DAY_SCHOLAR',
      );

      final batchService = StudentBatchService(
        studentService,
        userProvisioning: userProvisioning,
        users: userRepo,
        feeBilling: feeBilling,
      );

      final templateBytes = batchService.generateTemplateBytes();
      final excel = Excel.decodeBytes(templateBytes);
      expect(
        excel.tables.keys.toList(),
        equals([StudentBatchService.dataSheetName, 'Instructions', StudentBatchService.optionsSheetName]),
      );
      expect(excel.getDefaultSheet(), equals(StudentBatchService.dataSheetName));

      final archive = ZipDecoder().decodeBytes(templateBytes);
      final sheet1Xml = utf8.decode(
        archive.firstWhere((f) => f.name == 'xl/worksheets/sheet1.xml').content as List<int>,
      );
      expect(sheet1Xml, contains('<dataValidations count="14">'));
      expect(sheet1Xml, contains('sqref="E2:E500"'));
      expect(sheet1Xml, contains('Options!\$A\$2:\$A\$3'));
      expect(sheet1Xml, contains('pane ySplit="1"'));

      final sheet = excel[StudentBatchService.dataSheetName];
      final headers = sheet.rows.first.map((c) => c?.value.toString() ?? '').toList();

      expect(headers, containsAll(['studentEmail', 'fatherEmail', 'dormitory', 'room', 'bed', 'feeAmountTzs']));

      List<CellValue> buildRow(Map<String, String> values) => [
            for (final h in headers) TextCellValue(values[h] ?? ''),
          ];

      // Row A: Boarding student with explicit fee, boarding bed, parent email & student email.
      sheet.appendRow(buildRow({
        'firstName': 'Asha',
        'lastName': 'Omary',
        'gender': 'FEMALE',
        'dateOfBirth': '2010-04-12',
        'studentEmail': 'asha.omary@student.tz',
        'className': 'Form 2',
        'streamName': 'B',
        'academicYear': '2026',
        'studentType': 'BOARDING',
        'fatherFirstName': 'Omary',
        'fatherLastName': 'Hassan',
        'fatherPhone': '+255712111222',
        'fatherEmail': 'omary.family@parent.tz',
        'dormitory': 'Kilimanjaro Hostel',
        'room': 'K-102',
        'bed': 'Bed 4',
        'feeLabel': 'Boarding Tuition',
        'feeAmountTzs': '2400000',
        'feeTermLabel': 'Term I',
        'feeDueDate': '2026-03-15',
      }));

      // Row B: Day scholar with transport and auto-matched school fee structure.
      sheet.appendRow(buildRow({
        'firstName': 'Bakari',
        'lastName': 'Juma',
        'gender': 'MALE',
        'dateOfBirth': '2017-08-20',
        'className': 'Standard III',
        'streamName': 'A',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'transferStatus': 'NO',
        'motherFirstName': 'Zainab',
        'motherLastName': 'Juma',
        'motherPhone': '+255713222333',
        'motherEmail': 'zainab.juma@parent.tz',
        'primaryContact': 'MOTHER',
        'transportRequired': 'YES',
        'route': 'Mwenge Route',
        'pickupPoint': 'Bamaga',
      }));

      final res = await batchService.registerFromExcelBytes(
        excel.encode()!,
        schoolId: 'sch-real',
        approvedBy: 'adm-001',
      );

      expect(res.created, 2);
      expect(res.failed, 0);
      expect(res.skipped, 1); // example row skipped

      final itemA = res.items[0];
      expect(itemA['studentStatus'], 'ACTIVE');
      expect(itemA['academicApprovalStatus'], 'ACCEPTED');
      expect(itemA['boardingApprovalStatus'], 'ACCEPTED');
      expect(itemA['financeApprovalStatus'], 'ACCEPTED');
      expect(itemA['parentAccountStatus'], 'created');
      expect(itemA['studentAccountStatus'], 'created');
      expect(itemA['invoicesCreated'], 1);

      final itemB = res.items[1];
      expect(itemB['studentStatus'], 'ACTIVE');
      expect(itemB['transportApprovalStatus'], 'ACCEPTED');
      expect(itemB['financeApprovalStatus'], 'ACCEPTED');
      expect(itemB['invoicesCreated'], 1);

      final savedA = await studentService.getStudent(itemA['id'] as String);
      expect(savedA!.schoolId, 'sch-real');
      expect(savedA.academicUnit, 'SECONDARY');
      expect(savedA.division, 'SECONDARY');
      expect(savedA.assignedDormitory, 'Kilimanjaro Hostel');
      expect(savedA.assignedBed, 'Bed 4');

      final savedB = await studentService.getStudent(itemB['id'] as String);
      expect(savedB!.academicUnit, 'LOWER');
      expect(savedB.division, 'PRIMARY');
      expect(savedB.assignedTransportRoute, 'Mwenge Route');

      final parentUser = await userRepo.findByEmail('omary.family@parent.tz');
      expect(parentUser, isNotNull);
      expect(parentUser!.roleCodes, contains('parent'));
      final linkedChildren = await studentRepo.listStudentsForParent(parentUser.id);
      expect(linkedChildren.map((c) => c.id), contains(savedA.id));

      final stuUser = await userRepo.findByEmail('asha.omary@student.tz');
      expect(stuUser, isNotNull);
      expect(stuUser!.roleCodes, contains('student'));

      final invoices = await financeRepo.listInvoices();
      expect(invoices.where((i) => i.studentId == savedA.id && i.amountDue == 2400000), isNotEmpty);
      expect(invoices.where((i) => i.studentId == savedB.id && i.amountDue == 950000), isNotEmpty);
    });
  });
}
