import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/models/discipline_officer.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/head_driver.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/catalog_discipline_officer_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/in_memory_catalog_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/headmaster_service.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';
import 'package:test/test.dart';

void main() {
  group('Multi-School Catalog Isolation & Headmaster Expulsion + Parent Dispatch', () {
    test('Catalog repositories isolate records per active school via TenantSchoolScope', () async {
      final store = InMemoryCatalogRepository();
      // Even though default schoolId is 'sch-1', TenantSchoolScope isolates per-school!
      final disciplineRepo = CatalogDisciplineOfficerRepository(store, schoolId: 'sch-1');
      final driverRepo = CatalogHeadDriverRepository(store);

      await TenantSchoolScope.runWithSchool('sch-alpha', () async {
        await disciplineRepo.saveCase(
          const DisciplineCase(
            id: 'dc-alpha',
            caseNumber: 'DISC-A-1',
            studentId: 'stu-a1',
            studentName: 'Alpha Student',
            classLabel: 'Form I',
            incidentDate: '2026-06-01',
            incidentCategory: 'TRUANCY',
            incidentDescription: 'Alpha incident',
            reportedBy: 'Teacher A',
            status: 'OPEN',
          ),
        );
        await driverRepo.assignDriver(
          const TransportDriver(
            id: 'drv-alpha',
            fullName: 'Driver Alpha',
            employeeNumber: 'EMP-A1',
            licenseNumber: 'LIC-001',
            licenseExpiry: '2028-12-31',
            phone: '+255700000001',
            status: 'ACTIVE',
          ),
        );
      });

      await TenantSchoolScope.runWithSchool('sch-beta', () async {
        await disciplineRepo.saveCase(
          const DisciplineCase(
            id: 'dc-beta',
            caseNumber: 'DISC-B-1',
            studentId: 'stu-b1',
            studentName: 'Beta Student',
            classLabel: 'Form II',
            incidentDate: '2026-06-01',
            incidentCategory: 'FIGHTING',
            incidentDescription: 'Beta incident',
            reportedBy: 'Teacher B',
            status: 'OPEN',
          ),
        );

        final betaCases = await disciplineRepo.listCases();
        final betaDrivers = await driverRepo.listDrivers();
        expect(betaCases.map((c) => c.studentName), ['Beta Student']);
        expect(betaDrivers, isEmpty);
      });

      await TenantSchoolScope.runWithSchool('sch-alpha', () async {
        final alphaCases = await disciplineRepo.listCases();
        final alphaDrivers = await driverRepo.listDrivers();
        expect(alphaCases.map((c) => c.studentName), ['Alpha Student']);
        expect(alphaDrivers.map((d) => d.fullName), ['Driver Alpha']);
      });
    });

    test('Discipline communication dispatches live SMS to guardian & Headmaster approves expulsion', () async {
      final store = InMemoryCatalogRepository();
      final students = InMemoryStudentRepository();
      await students.createStudent(
        StudentRegistration(
          id: 'stu-exp-1',
          schoolId: 'sch-alpha',
          admissionNo: 'ADM-EXP-1',
          firstName: 'Khalfan',
          lastName: 'Rashid',
          gender: 'M',
          className: 'Form III',
          streamName: 'A',
          academicYear: '2026',
          studentType: 'DAY',
          studentStatus: 'ACTIVE',
          guardianPhone: '+255712345678',
          guardianEmail: 'parent@example.tz',
        ),
      );

      final env = DotEnv()
        ..addAll({
          'SMS_PROVIDER_URL': 'https://sms.example.tz/send',
          'SMS_API_KEY': 'secret',
        });
      final delivered = <Map<String, dynamic>>[];
      final delivery = MessageDeliveryService(
        env,
        httpPost: (uri, headers, payload) async {
          delivered.add({'uri': '$uri', ...payload});
          return (statusCode: 200, body: '{"ok":true}');
        },
      );

      final discService = DisciplineOfficerService(
        CatalogDisciplineOfficerRepository(store),
        students: students,
        messageDelivery: delivery,
      );
      final hmService = HeadmasterService(InMemoryHeadmasterRepository.shared)
        ..bindDiscipline(discService);

      await TenantSchoolScope.runWithSchool('sch-alpha', () async {
        final dCase = await discService.createCase({
          'id': 'dc-exp-1',
          'studentId': 'stu-exp-1',
          'studentName': 'Khalfan Rashid',
          'classLabel': 'Form III A',
          'incidentCategory': 'FIGHTING',
          'incidentDescription': 'Repeated severe violence',
        });

        final comm = await discService.sendCommunication({
          'studentId': 'stu-exp-1',
          'studentName': 'Khalfan Rashid',
          'channel': 'SMS',
          'subject': 'Urgent Parent Summons',
          'message': 'Please report to the Discipline Office tomorrow at 08:00.',
          'relatedCaseId': dCase.id,
        });
        expect(comm.deliveryStatus, 'SENT');
        expect(comm.recipient, '+255712345678');
        expect(delivered, hasLength(1));

        final exp = await discService.recommendExpulsion({
          'id': 'exp-1',
          'studentId': 'stu-exp-1',
          'studentName': 'Khalfan Rashid',
          'caseId': dCase.id,
          'summary': 'Disciplinary board recommends expulsion.',
        });
        expect(exp.status, 'PENDING');

        final overview = await hmService.disciplineOverview('sch-alpha');
        expect(overview['expulsionsPending'], 1);
        expect((overview['expulsions'] as List), hasLength(1));

        final approved = await hmService.decideExpulsion(
          'sch-alpha',
          expulsionId: exp.id,
          approve: true,
          actor: const HeadmasterActor(userId: 'hm-1', displayName: 'Headmaster Mussa'),
          notes: 'Approved after hearing',
        );
        expect(approved['status'], 'APPROVED');
        expect(approved['decidedBy'], contains('hm-1'));

        final updatedCases = await discService.listCases();
        expect(updatedCases.single.status, 'EXPELLED');
        // Second SMS sent notifying parent of Headmaster expulsion approval
        expect(delivered, hasLength(2));
      });

      expect(ErpRole.headmaster.name, 'headmaster');
    });
  });
}
