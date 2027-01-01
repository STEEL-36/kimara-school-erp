import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/head_driver.dart';
import 'package:school_erp_server/src/models/student_leave_enums.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/school_driver_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/services/head_driver_service.dart';
import 'package:school_erp_server/src/services/school_driver_service.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:test/test.dart';

class _TestHeadDriverRepo extends InMemoryHeadDriverRepository {
  _TestHeadDriverRepo({
    required this.drivers,
    required this.routes,
    required this.vehicles,
    required this.assignments,
  });

  final List<TransportDriver> drivers;
  final List<TransportRoute> routes;
  final List<TransportVehicle> vehicles;
  final List<StudentTransportAssignment> assignments;

  @override
  Future<List<TransportDriver>> listDrivers() async => drivers;

  @override
  Future<List<TransportRoute>> listRoutes() async => routes;

  @override
  Future<List<TransportVehicle>> listVehicles() async => vehicles;

  @override
  Future<List<StudentTransportAssignment>> listStudentAssignments() async => assignments;
}

class _TestSchoolDriverRepo extends InMemorySchoolDriverRepository {
  _TestSchoolDriverRepo(this.userToDriverId);
  final Map<String, String> userToDriverId;

  @override
  Future<String?> driverIdForUser(String userId) async => userToDriverId[userId];
}

void main() {
  group('StudentLeaveService', () {
    late InMemoryStudentLeaveRepository leaveRepo;
    late InMemoryStudentRepository studentRepo;
    late StudentService students;
    late StudentLeaveService service;

    setUp(() {
      leaveRepo = InMemoryStudentLeaveRepository.test();
      studentRepo = InMemoryStudentRepository();
      students = StudentService(studentRepo);
      final wf = WorkflowActionService(
        RbacService(),
        WorkflowTransitionService(InMemoryWorkflowStateRepository()),
        InMemoryWorkflowActionRepository(),
      );
      service = StudentLeaveService(leaveRepo, students, wf);
    });

    test('reports filters medical leaves', () async {
      final report = await service.reports(reportType: 'medical');
      expect(report['reportType'], 'medical');
      expect(report['items'], isA<List>());
    });

    test('LeaveReason detects medical', () {
      expect(LeaveReason.isMedical('MEDICAL_APPOINTMENT'), isTrue);
      expect(LeaveReason.isMedical('FUNERAL'), isFalse);
    });

    test('boarding leave includes Head Matron review stage before Headmaster approval', () async {
      final boarder = StudentRegistration(
        id: 'std-brd-1',
        schoolId: 'sch-1',
        admissionNo: 'ADM-BRD-01',
        firstName: 'Zainab',
        lastName: 'Ally',
        gender: 'FEMALE',
        dateOfBirth: '2012-03-01',
        className: 'Form 2',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'BOARDING',
        studentStatus: 'ACTIVE',
      );
      await studentRepo.createStudent(boarder);
      await studentRepo.linkParentToStudent(parentUserId: 'par-1', studentId: 'std-brd-1', relationship: 'MOTHER');

      final created = await service.createLeave(
        'par-1',
        {
          'studentId': 'std-brd-1',
          'reason': 'FAMILY_EVENT',
          'departureDate': '2026-06-10',
          'returnDate': '2026-06-12',
          'details': 'Family celebration',
        },
        schoolId: 'sch-1',
      );
      final leaveId = created['id'] as String;
      expect(created['currentStage'], 'classTeacherReview');

      await service.reviewLeave(
        leaveId: leaveId,
        actorUserId: 'ct-1',
        actorRole: ErpRole.classTeacher,
        actionType: 'REVIEW',
        notes: 'Class teacher reviewed',
      );
      await service.reviewLeave(
        leaveId: leaveId,
        actorUserId: 'am-1',
        actorRole: ErpRole.academicMaster,
        actionType: 'REVIEW',
        notes: 'Academic master reviewed',
      );

      final matronPending = await service.listPendingForRole(ErpRole.headBoarding, schoolId: 'sch-1');
      expect(matronPending.map((e) => e['id']), contains(leaveId));
      expect(matronPending.single['currentStage'], 'boardingGuardianReview');

      final afterMatron = await service.reviewLeave(
        leaveId: leaveId,
        actorUserId: 'hb-1',
        actorRole: ErpRole.headBoarding,
        actionType: 'RECOMMEND',
        notes: 'Matron cleared hostel exit',
      );
      expect(afterMatron['leave']['currentStage'], 'headmasterApproval');
      final historyStages = (afterMatron['leave']['workflowHistory'] as List)
          .map((e) => (e as Map)['stage'])
          .toList();
      expect(historyStages, contains('boardingGuardianReview'));

      final approved = await service.reviewLeave(
        leaveId: leaveId,
        actorUserId: 'hm-1',
        actorRole: ErpRole.headmaster,
        actionType: 'FINAL_APPROVE',
        notes: 'Approved',
      );
      final recipients = (approved['leave']['notifications'] as List)
          .map((n) => (n as Map)['recipient'])
          .toList();
      expect(recipients, containsAll(['HEAD_MATRON', 'MATRON', 'HEAD_SECURITY', 'SECURITY_GUARD']));
    });

    test('approved day-scholar leave notifies driver & Head Driver and marks passenger leave status', () async {
      final dayStudent = StudentRegistration(
        id: 'std-day-1',
        schoolId: 'sch-1',
        admissionNo: 'ADM-DAY-01',
        firstName: 'Omary',
        lastName: 'Juma',
        gender: 'MALE',
        dateOfBirth: '2016-05-01',
        className: 'Standard IV',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        studentStatus: 'ACTIVE',
        transportRequired: true,
        assignedTransportRoute: 'Chalinze Route',
        assignedTransportVehicle: 'T 100 CHZ',
        assignedTransportDriver: 'Hassan Driver',
        assignedTransportPickupPoint: 'Bwilingu Junction',
      );
      await studentRepo.createStudent(dayStudent);
      await studentRepo.linkParentToStudent(parentUserId: 'par-2', studentId: 'std-day-1', relationship: 'FATHER');

      final headDriverRepo = _TestHeadDriverRepo(
        drivers: const [
          TransportDriver(
            id: 'drv-1',
            fullName: 'Hassan Driver',
            employeeNumber: 'EMP-D1',
            licenseNumber: 'DL-4001001001',
            licenseExpiry: '2028-12-31',
            phone: '+255712000111',
            status: 'ACTIVE',
          ),
        ],
        routes: const [
          TransportRoute(
            id: 'rte-1',
            name: 'Chalinze Route',
            pickupLocations: ['Bwilingu Junction'],
            dropOffLocation: 'School Gate',
            distanceKm: 12,
            estimatedMinutes: 30,
            capacity: 40,
            occupancy: 1,
            assignedVehicleId: 'veh-1',
            assignedDriverId: 'drv-1',
          ),
        ],
        vehicles: const [
          TransportVehicle(
            id: 'veh-1',
            plateNumber: 'T 100 CHZ',
            vehicleType: 'BUS',
            capacity: 40,
            model: 'Coaster',
            year: 2022,
            status: 'ACTIVE',
            insuranceExpiry: '2028-12-31',
            licenseExpiry: '2028-12-31',
          ),
        ],
        assignments: const [
          StudentTransportAssignment(
            id: 'sta-1',
            studentId: 'std-day-1',
            studentName: 'Omary Juma',
            routeName: 'Chalinze Route',
            pickupPoint: 'Bwilingu Junction',
            dropOffPoint: 'School Gate',
            status: 'ACTIVE',
          ),
        ],
      );
      final schoolDriverRepo = _TestSchoolDriverRepo({'usr-drv-1': 'drv-1'});
      final driverSvc = SchoolDriverService(headDriverRepo, schoolDriverRepo)
        ..bindLeaveRepository(leaveRepo, students: students);
      final headDriverSvc = HeadDriverService(headDriverRepo)
        ..bindLeaveRepository(leaveRepo, students: students);

      final created = await service.createLeave(
        'par-2',
        {
          'studentId': 'std-day-1',
          'reason': 'MEDICAL_APPOINTMENT',
          'startDate': '2026-07-03',
          'endDate': '2026-07-04',
        },
        schoolId: 'sch-1',
      );
      final leaveId = created['id'] as String;

      await service.reviewLeave(leaveId: leaveId, actorUserId: 'ct-1', actorRole: ErpRole.classTeacher, actionType: 'REVIEW');
      await service.reviewLeave(leaveId: leaveId, actorUserId: 'doc-1', actorRole: ErpRole.schoolDoctor, actionType: 'REVIEW');
      final approved = await service.reviewLeave(
        leaveId: leaveId,
        actorUserId: 'hm-1',
        actorRole: ErpRole.headmaster,
        actionType: 'FINAL_APPROVE',
      );

      final recipients = (approved['leave']['notifications'] as List)
          .map((n) => (n as Map)['recipient'])
          .toList();
      expect(recipients, containsAll(['DRIVER', 'HEAD_DRIVER']));

      final driverNotifs = await driverSvc.listNotifications('usr-drv-1');
      expect(driverNotifs.any((n) => n.category == 'STUDENT_LEAVE' && n.title.contains('Omary Juma')), isTrue);

      final passengers = await driverSvc.passengerList('usr-drv-1');
      expect(passengers.single['onApprovedLeave'], isTrue);
      expect(passengers.single['leaveDepartureDate'], '2026-07-03');

      final hdOverview = await headDriverSvc.dashboardOverview();
      final alerts = hdOverview['alerts'] as List;
      expect(alerts.any((a) => (a as Map)['type'] == 'STUDENT_LEAVE' && '${a['title']}'.contains('Omary Juma')), isTrue);
    });
  });
}
