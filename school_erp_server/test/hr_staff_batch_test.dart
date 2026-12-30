import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/hr_staff_batch_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:test/test.dart';

void main() {
  group('HrStaffBatchService Staff Onboarding', () {
    test('generates staff template with cascading dropdowns and imports staff with HR-first pending account trigger', () async {
      final hrRepo = InMemoryHrRepository.test();
      final pendingNotifications = <Employee>[];
      final workflow = WorkflowActionService(
        RbacService(),
        WorkflowTransitionService(InMemoryWorkflowStateRepository()),
        InMemoryWorkflowActionRepository(),
      );
      final hrService = HrService(
        hrRepo,
        workflow,
        RbacService(),
        onEmployeeSaved: (emp) async {
          pendingNotifications.add(emp);
        },
      );
      final staffBatch = HrStaffBatchService(hrService);

      final bytes = await staffBatch.generateTemplateBytesForSchool(schoolId: 'sch-hr-test');
      final excel = Excel.decodeBytes(bytes);
      expect(
        excel.tables.keys.toList(),
        equals([HrStaffBatchService.dataSheetName, 'Instructions', HrStaffBatchService.optionsSheetName]),
      );
      expect(excel.getDefaultSheet(), equals(HrStaffBatchService.dataSheetName));

      final archive = ZipDecoder().decodeBytes(bytes);
      final sheet1Xml = utf8.decode(
        archive.firstWhere((f) => f.name == 'xl/worksheets/sheet1.xml').content as List<int>,
      );
      final workbookXml = utf8.decode(
        archive.firstWhere((f) => f.name == 'xl/workbook.xml').content as List<int>,
      );
      expect(sheet1Xml, contains('<dataValidations count="18">'));
      expect(sheet1Xml, contains('S_DES_T'));
      expect(sheet1Xml, contains('S_DES_NT'));
      expect(sheet1Xml, contains('INDIRECT("SRG_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("SDW_"&amp;'));
      expect(sheet1Xml, contains('INDIRECT("SWS_"&amp;'));
      expect(sheet1Xml, contains('pane ySplit="1"'));
      expect(workbookXml, contains('name="S_NAT"'));
      expect(workbookXml, contains('name="SRG_PWANI"'));
      expect(workbookXml, contains('name="SDW_CHALINZE"'));

      final sheet = excel[HrStaffBatchService.dataSheetName];
      final headers = sheet.rows.first.map((c) => c?.value.toString() ?? '').toList();
      List<CellValue> buildRow(Map<String, String> values) => [
            for (final h in headers) TextCellValue(values[h] ?? ''),
          ];

      // Row 3: Valid Subject Teacher (Academics auto-inferred, Tanzanian NIDA & bank details)
      sheet.appendRow(buildRow({
        'firstName': 'Salma',
        'lastName': 'Hassan',
        'gender': 'FEMALE',
        'dateOfBirth': '1991-06-14',
        'nationality': 'Tanzanian',
        'phone': '+255712100200',
        'email': 'salma.hassan@school.tz',
        'nationalId': '19910614-12345-00001-12',
        'staffType': 'TEACHING',
        'designation': 'Subject Teacher',
        'employmentType': 'PERMANENT',
        'basicSalaryTzs': '950000',
        'bankName': 'CRDB Bank',
        'bankAccountNumber': '0152000123400',
        'region': 'Pwani',
        'district': 'Chalinze',
        'ward': 'Bwilingu',
        'villageStreet': 'Chalinze Junction',
        'teachingLevel': 'SECONDARY_O_LEVEL',
        'subjectsAssigned': 'Mathematics, Physics',
        'classesAssigned': 'Form 1',
      }));

      // Row 4: Valid Driver with valid Tanzanian driving license -> Transport department inferred
      sheet.appendRow(buildRow({
        'firstName': 'Rashid',
        'lastName': 'Mussa',
        'gender': 'MALE',
        'phone': '+255713300400',
        'email': 'rashid.mussa@school.tz',
        'drivingLicenseNumber': 'DL/TZ/123456789',
        'staffType': 'NON_TEACHING',
        'designation': 'Driver',
        'employmentType': 'CONTRACT',
      }));

      // Row 5: Invalid short NIDA -> should fail cleanly without aborting valid rows
      sheet.appendRow(buildRow({
        'firstName': 'Bad',
        'lastName': 'Nida',
        'gender': 'MALE',
        'phone': '+255714000999',
        'nationalId': '123',
        'staffType': 'NON_TEACHING',
        'designation': 'Matron',
        'employmentType': 'PERMANENT',
      }));

      final res = await staffBatch.registerFromExcelBytes(
        excel.encode()!,
        schoolId: 'sch-hr-test',
        actorUserId: 'hr-001',
        actorRole: 'hrStaff',
      );

      expect(res.created, 2);
      expect(res.failed, 1);
      expect(res.skipped, 1); // Example row skipped
      expect(res.errors.single.row, 5);
      expect(pendingNotifications.length, 2);

      final employees = await hrService.listEmployees('sch-hr-test');
      expect(employees.length, 2);

      final teacher = employees.firstWhere((e) => e['firstName'] == 'Salma');
      expect(teacher['roleId'], 'subjectTeacher');
      expect(teacher['departmentId'], 'sch-hr-test-dept-acad');
      expect((teacher['profile'] as Map)['accountStatus'], 'PENDING');
      expect((teacher['profile'] as Map)['region'], 'Pwani');
      expect((teacher['profile'] as Map)['district'], 'Chalinze');
      expect(teacher['userId'], isNull);

      final driver = employees.firstWhere((e) => e['firstName'] == 'Rashid');
      expect(driver['roleId'], 'driver');
      expect(driver['departmentId'], 'sch-hr-test-dept-transport');
      expect((driver['profile'] as Map)['accountStatus'], 'PENDING');
    });
  });
}
