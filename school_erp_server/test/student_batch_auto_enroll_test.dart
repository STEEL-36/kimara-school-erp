import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/in_memory_catalog_repository.dart';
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

      final catalog = InMemoryCatalogRepository();
      await catalog.create('vehicles', {
        'schoolId': 'sch-real',
        'plateNumber': 'T 777 CHZ',
        'assignedDriverName': 'Juma Mwinyi',
        'assignedRoute': 'Chalinze Town - Bwilingu - Mboga',
      });
      await catalog.create('routes', {
        'schoolId': 'sch-real',
        'name': 'Chalinze Town - Bwilingu - Mboga',
        'pickupLocations': ['Chalinze Junction', 'Bwilingu Mjini', 'Mboga'],
        'vehiclePlate': 'T 777 CHZ',
        'driverName': 'Juma Mwinyi',
      });
      await catalog.create('dormitories', {
        'schoolId': 'sch-real',
        'name': 'Pwani Girls Hostel',
        'matron': 'Amina Salim',
      });
      await catalog.create('hostel-rooms', {
        'schoolId': 'sch-real',
        'dormitory': 'Pwani Girls Hostel',
        'roomNumber': 'PG-101',
      });

      final batchService = StudentBatchService(
        studentService,
        userProvisioning: userProvisioning,
        users: userRepo,
        feeBilling: feeBilling,
        catalog: catalog,
      );

      final templateBytes = await batchService.generateTemplateBytesForSchool(schoolId: 'sch-real');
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
      final workbookXml = utf8.decode(
        archive.firstWhere((f) => f.name == 'xl/workbook.xml').content as List<int>,
      );
      expect(sheet1Xml, contains('<dataValidations count="26">'));
      expect(sheet1Xml, contains('=O_NAT'));
      expect(sheet1Xml, contains('O_REG_PW,O_REG'));
      expect(sheet1Xml, contains('INDIRECT("RG_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("DW_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("WS_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("BD_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("DB_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("BR_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("HM_"&amp;'));
      expect(sheet1Xml, contains('pane ySplit="1"'));
      expect(workbookXml, contains('name="O_REG_PW"'));
      expect(workbookXml, contains('name="RG_PWANI"'));
      expect(workbookXml, contains('name="RG_ARUSHA"'));
      expect(workbookXml, contains('name="DW_CHALINZE"'));
      expect(workbookXml, contains('name="DW_DODOMA_URBAN"'));
      expect(workbookXml, contains('name="DW_MJINI"'));
      expect(workbookXml, contains('name="WS_BWILINGU"'));
      expect(workbookXml, contains('name="BD_T_777_CHZ"'));
      expect(workbookXml, contains('name="HM_PWANI_GIRLS_HOSTEL"'));

      final sheet = excel[StudentBatchService.dataSheetName];
      final headers = sheet.rows.first.map((c) => c?.value.toString() ?? '').toList();

      expect(
        headers,
        containsAll(['nationality', 'villageStreet', 'dormitory', 'matron', 'room', 'bed', 'vehicle', 'driver', 'feeAmountTzs']),
      );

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
        'dormitory': 'Pwani Girls Hostel',
        'region': 'Arusha',
        'district': 'Arusha City',
        'ward': 'Kaloleni',
        'room': 'PG-101',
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
        'region': 'Pwani',
        'district': 'Chalinze',
        'ward': 'Bwilingu',
        'villageStreet': 'Chalinze Junction',
        'motherFirstName': 'Zainab',
        'motherLastName': 'Juma',
        'motherPhone': '+255713222333',
        'motherEmail': 'zainab.juma@parent.tz',
        'primaryContact': 'MOTHER',
        'transportRequired': 'YES',
        'vehicle': 'T 777 CHZ',
        'pickupPoint': 'Bwilingu Mjini',
      }));

      // Row C: Day scholar choosing driver only -> auto-resolves bus & Chalinze route.
      sheet.appendRow(buildRow({
        'firstName': 'Neema',
        'lastName': 'Mussa',
        'gender': 'FEMALE',
        'dateOfBirth': '2017-05-10',
        'className': 'Standard III',
        'streamName': 'B',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'fatherFirstName': 'Mussa',
        'fatherLastName': 'Hamisi',
        'fatherPhone': '+255714444555',
        'fatherEmail': 'mussa.hamisi@parent.tz',
        'transportRequired': 'YES',
        'driver': 'Juma Mwinyi',
        'pickupPoint': 'Mboga',
      }));

      // Row D: Day scholar outside Pwani should fail validation cleanly.
      sheet.appendRow(buildRow({
        'firstName': 'Juma',
        'lastName': 'Ngalo',
        'gender': 'MALE',
        'dateOfBirth': '2016-01-15',
        'className': 'Standard IV',
        'streamName': 'A',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'region': 'Arusha',
        'district': 'Arusha City',
        'fatherFirstName': 'Rashid',
        'fatherLastName': 'Ngalo',
        'fatherPhone': '+255715555666',
      }));

      final res = await batchService.registerFromExcelBytes(
        excel.encode()!,
        schoolId: 'sch-real',
        approvedBy: 'adm-001',
      );

      expect(res.created, 3);
      expect(res.failed, 1);
      expect(res.errors.single.message, contains('Pwani'));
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
      expect(savedA.region, 'Arusha');
      expect(savedA.district, 'Arusha City');
      expect(savedA.ward, 'Kaloleni');
      expect(savedA.assignedDormitory, 'Pwani Girls Hostel');
      expect(savedA.assignedMatron, 'Amina Salim');
      expect(savedA.assignedRoom, 'PG-101');
      expect(savedA.assignedBed, 'Bed 4');

      final savedB = await studentService.getStudent(itemB['id'] as String);
      expect(savedB!.academicUnit, 'LOWER');
      expect(savedB.division, 'PRIMARY');
      expect(savedB.region, 'Pwani');
      expect(savedB.district, 'Chalinze');
      expect(savedB.ward, 'Bwilingu');
      expect(savedB.villageStreet, 'Chalinze Junction');
      expect(savedB.assignedTransportVehicle, 'T 777 CHZ');
      expect(savedB.assignedTransportDriver, 'Juma Mwinyi');
      expect(savedB.assignedTransportRoute, 'Chalinze Town - Bwilingu - Mboga');

      final savedC = await studentService.getStudent(res.items[2]['id'] as String);
      expect(savedC!.assignedTransportVehicle, 'T 777 CHZ');
      expect(savedC.assignedTransportDriver, 'Juma Mwinyi');
      expect(savedC.assignedTransportRoute, 'Chalinze Town - Bwilingu - Mboga');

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
