import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:test/test.dart';

void main() {
  late InMemoryUserRepository users;
  late InMemoryStudentRepository students;
  late ParentProvisioningService service;

  setUp(() {
    users = InMemoryUserRepository();
    students = InMemoryStudentRepository();
    service = ParentProvisioningService(
      users: users,
      provisioning: SchoolUserProvisioningService(
        users: users,
        memberships: InMemoryUserSchoolMembershipRepository(),
      ),
      students: students,
    );
  });

  StudentRegistration _student({
    required String id,
    required String admissionNo,
    String? guardianEmail,
    String primaryContact = 'GUARDIAN',
  }) {
    return StudentRegistration(
      id: id,
      schoolId: Institution.id,
      admissionNo: admissionNo,
      firstName: 'Asha',
      lastName: 'Mwangi',
      gender: 'FEMALE',
      dateOfBirth: '2015-01-01',
      className: 'Form 1',
      streamName: 'A',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'PENDING_APPROVAL',
      primaryContact: primaryContact,
      guardianFirstName: 'Grace',
      guardianLastName: 'Mwangi',
      guardianPhone: '+255700000001',
      guardianEmail: guardianEmail,
      fatherPhone: '+255700000002',
    );
  }

  test('creates parent account from guardian email and links student', () async {
    final student = _student(id: 'std-test-1', admissionNo: 'ADM-TEST-001', guardianEmail: 'guardian.new@dello.test');
    await students.createStudent(student);

    final result = await service.ensureParentForStudent(student);

    expect(result.status, 'created');
    expect(result.email, 'guardian.new@dello.test');
    expect(result.temporaryPassword, isNotEmpty);

    final linked = await students.listStudentsForParent(result.parentUserId!);
    expect(linked.map((s) => s.id), contains('std-test-1'));
  });

  test('links existing parent account by email', () async {
    await users.createUser(
      id: 'usr-existing-parent',
      email: 'existing.parent@dello.test',
      fullName: 'Existing Parent',
      passwordHash: PasswordHasher.hash('TestPass1!'),
    );
    await users.assignRole('usr-existing-parent', 'parent');
    final student = _student(id: 'std-test-2', admissionNo: 'ADM-TEST-002', guardianEmail: 'existing.parent@dello.test');
    await students.createStudent(student);

    final result = await service.ensureParentForStudent(student);

    expect(result.status, 'linked');
    expect(result.parentUserId, 'usr-existing-parent');
    expect(result.temporaryPassword, isNull);
  });

  test('skips when no parent email is available', () async {
    final result = await service.ensureParentForStudent(
      _student(id: 'std-test-3', admissionNo: 'ADM-TEST-003'),
    );
    expect(result.status, 'skipped_no_email');
  });
}
