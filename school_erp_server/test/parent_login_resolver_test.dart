import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/endpoints/auth_endpoint.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/login_attempt_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/token_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/parent_login_resolver.dart';
import 'package:test/test.dart';

void main() {
  test('looksLikeEmail distinguishes email from admission number', () {
    expect(ParentLoginResolver.looksLikeEmail('parent@demo.school.tz'), isTrue);
    expect(ParentLoginResolver.looksLikeEmail('LOWER/2026/001'), isFalse);
  });

  test('resolveUser finds parent by guardian email', () async {
    final users = InMemoryUserRepository();
    final students = InMemoryStudentRepository();
    await users.createUser(
      id: 'demo-parent',
      email: 'parent@demo.school.tz',
      fullName: 'Demo Parent',
      passwordHash: PasswordHasher.hash('DemoPass1!'),
    );
    await users.assignRole('demo-parent', 'parent');
    final student = StudentRegistration(
      id: 'std-lower-001',
      schoolId: Institution.id,
      admissionNo: 'LOWER/2026/001',
      firstName: 'Amina',
      lastName: 'Hassan',
      gender: 'FEMALE',
      className: 'Standard III',
      streamName: 'A',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'ACTIVE',
    );
    await students.createStudent(student);
    await students.linkParentToStudent(
      parentUserId: 'demo-parent',
      studentId: student.id,
      relationship: 'GUARDIAN',
    );

    final byEmail = await ParentLoginResolver.resolveUser(
      users: users,
      students: students,
      identifier: 'parent@demo.school.tz',
    );
    expect(byEmail?.id, 'demo-parent');

    final byAdmission = await ParentLoginResolver.resolveUser(
      users: users,
      students: students,
      identifier: 'LOWER/2026/001',
    );
    expect(byAdmission?.id, 'demo-parent');
  });

  test('loginWithEmail accepts admission number for linked parent', () async {
    final users = InMemoryUserRepository();
    final students = InMemoryStudentRepository();
    await users.createUser(
      id: 'demo-parent',
      email: 'parent@demo.school.tz',
      fullName: 'Demo Parent',
      passwordHash: PasswordHasher.hash('DemoPass1!'),
    );
    await users.assignRole('demo-parent', 'parent');
    await students.createStudent(
      StudentRegistration(
        id: 'std-lower-002',
        schoolId: Institution.id,
        admissionNo: 'LOWER/2026/002',
        firstName: 'Baraka',
        lastName: 'Mwangi',
        gender: 'MALE',
        className: 'Standard III',
        streamName: 'A',
        academicYear: '2026',
        studentType: 'DAY_SCHOLAR',
        studentStatus: 'ACTIVE',
      ),
    );
    await students.linkParentToStudent(
      parentUserId: 'demo-parent',
      studentId: 'std-lower-002',
      relationship: 'GUARDIAN',
    );

    final memberships = InMemoryUserSchoolMembershipRepository()
      ..register('demo-parent', [Institution.id]);

    final auth = AuthEndpoint(
      JwtService('test-secret-key-for-parent-login-tests'),
      _FakeTokens(),
      users,
      InMemoryLoginAttemptRepository(),
      InMemoryAcademicUnitAssignmentRepository.shared,
      studentRepository: students,
      memberships: memberships,
    );

    final result = await auth.loginWithEmail(
      email: 'LOWER/2026/002',
      password: 'DemoPass1!',
      lockKey: 'test',
    );

    expect(result.containsKey('error'), isFalse);
    expect(result['activeRole'], 'parent');
  });
}

class _FakeTokens implements TokenRepository {
  @override
  Future<void> save({required String userId, required String refreshToken, required DateTime expiresAt}) async {}

  @override
  Future<bool> validate(String refreshToken) async => false;

  @override
  Future<void> revoke(String refreshToken) async {}

  @override
  Future<String?> userIdFor(String refreshToken) async => null;
}
