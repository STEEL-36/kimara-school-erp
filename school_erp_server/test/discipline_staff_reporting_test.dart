import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/discipline_officer.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/head_boarding.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/boarding_guardian_repository.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/discipline_officer_repository.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/services/boarding_guardian_service.dart';
import 'package:school_erp_server/src/services/class_teacher_service.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/head_boarding_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/staff_scope_service.dart';
import 'package:school_erp_server/src/services/subject_teacher_service.dart';
import 'package:school_erp_server/src/tenant/academic_unit_context.dart';
import 'package:test/test.dart';

class _TestDisciplineRepo implements DisciplineOfficerRepository {
  final List<DisciplineCase> cases = [];
  @override
  Future<List<DisciplineCase>> listCases() async => List.from(cases);
  @override
  Future<DisciplineCase> saveCase(DisciplineCase record) async {
    cases.removeWhere((c) => c.id == record.id);
    cases.add(record);
    return record;
  }

  @override
  Future<List<StudentWarning>> listWarnings() async => const [];
  @override
  Future<StudentWarning> saveWarning(StudentWarning record) async => record;
  @override
  Future<List<SuspensionRecord>> listSuspensions() async => const [];
  @override
  Future<SuspensionRecord> saveSuspension(SuspensionRecord record) async => record;
  @override
  Future<List<ExpulsionRecommendation>> listExpulsions() async => const [];
  @override
  Future<ExpulsionRecommendation> saveExpulsion(ExpulsionRecommendation record) async => record;
  @override
  Future<List<CounselingReferral>> listReferrals() async => const [];
  @override
  Future<CounselingReferral> saveReferral(CounselingReferral record) async => record;
  @override
  Future<List<ParentDisciplineCommunication>> listCommunications() async => const [];
  @override
  Future<ParentDisciplineCommunication> saveCommunication(ParentDisciplineCommunication record) async => record;
  @override
  Future<List<PositiveConductRecord>> listPositiveConduct() async => const [];
  @override
  Future<PositiveConductRecord> savePositiveConduct(PositiveConductRecord record) async => record;
  @override
  Future<List<SchoolConductRule>> listRules() async => const [];
}

class _TestHeadBoardingRepo extends InMemoryHeadBoardingRepository {
  final List<HostelDisciplineRecord> _saved = [];

  @override
  Future<List<Hostel>> listHostels() async => const [
        Hostel(
          id: 'h-1',
          name: 'Kilimanjaro Dorm',
          gender: 'BOYS',
          totalRooms: 10,
          capacity: 40,
          occupiedBeds: 1,
          blocks: ['A'],
        ),
      ];

  @override
  Future<List<BoardingStudentProfile>> listStudents() async => const [
        BoardingStudentProfile(
          studentId: 'stu-g1',
          fullName: 'Zainab Said',
          classLabel: 'Form I',
          hostelName: 'Kilimanjaro Dorm',
          roomNumber: 'R1',
          bedNumber: 'B1',
          parentContact: '0700000000',
          medicalNotes: 'None',
          allergies: 'None',
          status: 'ACTIVE',
        ),
      ];

  @override
  Future<List<HostelDisciplineRecord>> listDiscipline() async => List.from(_saved);

  @override
  Future<HostelDisciplineRecord> saveDiscipline(HostelDisciplineRecord record) async {
    _saved.add(record);
    return record;
  }
}

class _TestGuardianRepo extends InMemoryBoardingGuardianRepository {
  @override
  Future<GuardianAssignment?> assignmentForUser(String userId) async =>
      userId == 'bg-1'
          ? const GuardianAssignment(
              hostelId: 'h-1',
              hostelName: 'Kilimanjaro Dorm',
              roleTitle: 'Dorm Matron',
              assignedRooms: ['R1'],
              assignedBlocks: ['A'],
            )
          : null;
}

void main() {
  group('Universal Staff-to-Discipline Reporting & Escalation', () {
    test('RBAC allows every non-parent/non-student staff role to report student cases', () {
      final rbac = RbacService();
      for (final role in ErpRole.values) {
        if (role == ErpRole.parent || role == ErpRole.student) {
          expect(rbac.canReportStudentToDiscipline(role), isFalse, reason: '${role.name} must not report');
        } else {
          expect(rbac.canReportStudentToDiscipline(role), isTrue, reason: '${role.name} should be allowed to report');
        }
      }
    });

    test('submitStaffReport enriches student info, sets reporter metadata, and opens case for Discipline Officer', () async {
      final discRepo = _TestDisciplineRepo();
      final students = InMemoryStudentRepository();
      final createdStudent = await students.createStudent(
        StudentRegistration(
          id: 'stu-disc-1',
          schoolId: 'sch-1',
          admissionNo: 'ADM-505',
          firstName: 'Juma',
          lastName: 'Hassan',
          dateOfBirth: '2012-03-04',
          gender: 'M',
          className: 'Standard VI',
          streamName: 'A',
          academicYear: '2026',
          studentType: 'DAY',
          studentStatus: 'ACTIVE',
        ),
      );

      final discService = DisciplineOfficerService(discRepo, students: students);
      final matches = await discService.searchStudentsForReport('sch-1', query: 'ADM-505');
      expect(matches.single['id'], createdStudent.id);

      final reported = await discService.submitStaffReport(
        schoolId: 'sch-1',
        reporterUserId: 'drv-1',
        reporterName: 'Rajabu Bakari',
        reporterRole: 'driver',
        body: {
          'admissionNo': 'ADM-505',
          'incidentCategory': 'BUS_MISCONDUCT',
          'severity': 'HIGH',
          'incidentDescription': 'Refused seat belt and fought on Bus 2.',
        },
      );

      expect(reported.studentId, createdStudent.id);
      expect(reported.studentName, 'Juma Hassan');
      expect(reported.classLabel, 'Standard VI A');
      expect(reported.reportedBy, 'Rajabu Bakari (driver)');
      expect(reported.status, 'OPEN');
      expect(reported.toJson()['className'], 'Standard VI A');
      expect(reported.toJson()['description'], 'Refused seat belt and fought on Bus 2.');

      final mine = await discService.listCasesByReporter('drv-1');
      expect(mine, hasLength(1));
    });

    test('Class Teacher, Subject Teacher, Boarding Guardian & Head Boarding forward reports into Discipline Officer queue', () async {
      final discRepo = _TestDisciplineRepo();
      final discService = DisciplineOfficerService(discRepo);

      InMemoryClassTeacherRepository.seedAssignment(
        userId: 'ct-1',
        teacherName: 'Teacher Asha',
        className: 'Form I',
        streamName: 'B',
      );
      final classRepo = InMemoryClassTeacherRepository();
      InMemorySubjectTeacherRepository.seedAssignment(
        'st-1',
        const SubjectTeacherAssignment(
          subject: 'Mathematics',
          className: 'Form I',
          streamName: 'B',
        ),
      );
      final subjectRepo = InMemorySubjectTeacherRepository();
      final headBoardingRepo = _TestHeadBoardingRepo();
      final guardianRepo = _TestGuardianRepo();

      final scope = StaffScopeService(classRepo, subjectRepo);
      final ctService = ClassTeacherService(classRepo, InMemoryStudentRepository(), scope)
        ..bindDisciplineOfficer(discService);
      final stService = SubjectTeacherService(subjectRepo, InMemoryStudentRepository(), scope)
        ..bindDisciplineOfficer(discService);
      final hbService = HeadBoardingService(headBoardingRepo)
        ..bindDisciplineOfficer(discService);
      final bgService = BoardingGuardianService(headBoardingRepo, guardianRepo)
        ..bindDisciplineOfficer(discService);

      await ctService.createDiscipline(
        TenantContext(
          user: const AuthUser(
            id: 'ct-1',
            email: 'ct1@school.tz',
            fullName: 'Teacher Asha',
            roleCodes: ['classTeacher'],
          ),
          claims: JwtClaims(
            userId: 'ct-1',
            roles: const ['classTeacher'],
            institutionId: 'sch-1',
            activeRole: 'classTeacher',
            expiresAtEpoch: DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
          ),
          activeRole: ErpRole.classTeacher,
        ),
        {
          'studentName': 'Asha Ali',
          'incidentType': 'TRUANCY',
          'description': 'Missed morning assembly twice',
          'actionTaken': 'Referred',
        },
      );

      await stService.createDisciplineReferral('st-1', {
        'studentName': 'Musa Peter',
        'className': 'Form I',
        'streamName': 'B',
        'subject': 'Mathematics',
        'description': 'Disrupted class during test',
        'severity': 'HIGH',
      });

      await hbService.saveDiscipline({
        'studentId': 'stu-b1',
        'studentName': 'Salim Omary',
        'incidentType': 'CURFEW',
        'description': 'Out after lights out',
        'actionTaken': 'Escalated',
      });

      await bgService.saveDiscipline('bg-1', {
        'studentId': 'stu-g1',
        'studentName': 'Zainab Said',
        'incidentType': 'CONTRABAND',
        'description': 'Unauthorized electrical appliance in dorm',
        'actionTaken': 'Referral to Head Matron/Patron',
      });

      final cases = await discService.listCases();
      expect(cases.length, 4);
      expect(cases.map((c) => c.studentName), containsAll(['Asha Ali', 'Musa Peter', 'Salim Omary', 'Zainab Said']));
    });
  });
}
