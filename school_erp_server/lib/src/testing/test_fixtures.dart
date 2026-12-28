/// Deterministic single-institution fixtures for E2E / validation tests.
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/curriculum.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/models/invoice_summary.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';

abstract final class TestFixtures {
  /// Dedicated E2E school — avoids lower/secondary auto unit scoping on login.
  static const institution = 'sch-test-e2e';
  static const schoolA = institution;
  static const schoolB = institution;
  static const password = 'TestPass1!';

  static const adminAEmail = 'admin-a@dello.test';
  static const parentAEmail = 'parent-a@dello.test';
  static const headmasterAEmail = 'headmaster-a@dello.test';
  static const driverAEmail = 'driver-a@dello.test';
  static const classTeacherAEmail = 'classTeacher-a@dello.test';
  static const mfaTestEmail = 'mfa-test@dello.test';

  static const studentAId = 'std-a-001';
  static const studentBId = 'std-b-001';

  static Future<void> seed({
    required UserRepository users,
    required UserSchoolMembershipRepository memberships,
    required StudentRepository students,
    AcademicUnitAssignmentRepository? unitAssignments,
  }) async {
    final units = unitAssignments ?? InMemoryAcademicUnitAssignmentRepository.shared;
    await _seedActiveTestSchool();
    await _seedUser(users, memberships, id: 'usr-admin-a', email: adminAEmail, role: 'administration', schools: [institution]);
    await _seedUser(users, memberships, id: 'usr-parent-a', email: parentAEmail, role: 'parent', schools: [institution]);
    await _seedUser(users, memberships, id: 'usr-hm-a', email: headmasterAEmail, role: 'headmaster', schools: [institution]);
    await _seedUser(users, memberships, id: 'usr-driver-a', email: driverAEmail, role: 'driver', schools: [institution]);
    await _seedUser(users, memberships, id: 'usr-mfa-test', email: mfaTestEmail, role: 'administration', schools: [institution]);

    const skip = {'administration', 'headmaster', 'headmasterLower', 'headmasterSecondary', 'driver', 'parent', 'superAdmin', 'institutionDirector'};
    for (final role in ErpRole.values) {
      if (skip.contains(role.name)) continue;
      await _seedUser(
        users,
        memberships,
        id: 'usr-${role.name}-a',
        email: '${role.name}-a@dello.test',
        role: role.name,
        schools: [institution],
      );
      if (role.name.endsWith('Lower')) {
        await units.assign(userId: 'usr-${role.name}-a', academicUnit: 'LOWER');
      } else if (role.name.endsWith('Secondary')) {
        await units.assign(userId: 'usr-${role.name}-a', academicUnit: 'SECONDARY');
      }
    }
    await _seedUser(
      users,
      memberships,
      id: 'usr-super-admin',
      email: 'superadmin@dello.test',
      role: 'superAdmin',
      schools: [institution],
    );
    await _seedUser(
      users,
      memberships,
      id: 'usr-institution-director',
      email: 'director@dello.test',
      role: 'institutionDirector',
      schools: [institution],
    );

    await students.createStudent(_student(studentAId, institution, 'ADM-A-001', 'Amina', 'Juma', 'Form 1', division: 'SECONDARY', academicUnit: 'SECONDARY'));
    await students.createStudent(_student(studentBId, institution, 'ADM-B-001', 'Baraka', 'Moshi', 'Standard 3', division: 'PRIMARY', academicUnit: 'LOWER'));
    if (students is InMemoryStudentRepository) {
      InMemoryStudentRepository.linkParentStudent('usr-parent-a', studentAId);
      InMemoryStudentRepository.linkParentStudent('usr-parent-a', studentBId);
    }
    seedAcademicPipelineFixtures();
    seedFinanceFixtures();
    seedBoardingFixtures();
    seedClassTeacherFixtures();
  }

  static void seedClassTeacherFixtures() {
    InMemoryClassTeacherRepository.seedAssignment(
      userId: 'usr-classTeacher-a',
      teacherName: 'Test classTeacher',
      className: 'Form 1',
      streamName: 'A',
    );
  }

  static void seedAcademicPipelineFixtures() {
    InMemorySubjectTeacherRepository.seedAssignment(
      'usr-subjectTeacher-a',
      const SubjectTeacherAssignment(subject: 'Mathematics', className: 'Form 1', streamName: 'A'),
    );
    final repo = InMemoryAcademicStructureRepository();
    repo.saveYear(
      AcademicYear.fromJson({
        'id': 'ay-test',
        'name': '2025/2026',
        'status': 'ACTIVE',
        'terms': [
          {'id': 't1', 'name': 'Term I', 'status': 'OPEN', 'startDate': '2025-01-01', 'endDate': '2025-04-30'},
        ],
      }),
    );
    repo.saveTeacherAllocation(
      TeacherAllocation.fromJson({
        'id': 'ta-test-1',
        'teacherId': 'usr-subjectTeacher-a',
        'teacherName': 'Test subjectTeacher',
        'subjectName': 'Mathematics',
        'className': 'Form 1',
        'streamName': 'A',
        'weeklyHours': 5,
        'academicYear': '2025/2026',
        'term': 'Term I',
        'status': 'ACTIVE',
        'academicUnit': 'SECONDARY',
      }),
    );
  }

  static void seedFinanceFixtures() {
    InMemoryFinanceRepository.seedInvoices([
      InvoiceSummary(
        id: 'inv-a-001',
        invoiceNo: 'INV-2026-001',
        studentId: studentAId,
        studentName: 'Amina Juma',
        amountDue: 850000,
        amountPaid: 400000,
        status: 'PARTIAL',
      ),
      InvoiceSummary(
        id: 'inv-b-001',
        invoiceNo: 'INV-2026-002',
        studentId: studentBId,
        studentName: 'Baraka Moshi',
        amountDue: 650000,
        amountPaid: 650000,
        status: 'PAID',
      ),
    ]);
  }

  static void seedBoardingFixtures() {
    InMemoryHeadBoardingRepository.seedDevFixtures();
  }

  static Future<void> _seedUser(
    UserRepository users,
    UserSchoolMembershipRepository memberships, {
    required String id,
    required String email,
    required String role,
    required List<String> schools,
  }) async {
    if (users is InMemoryUserRepository) {
      users.register(
        AuthUser(id: id, email: email, fullName: 'Test $role', roleCodes: [role]),
        password: password,
      );
    } else {
      final hash = PasswordHasher.hash(password);
      await users.createUser(id: id, email: email, fullName: 'Test $role', passwordHash: hash);
      await users.setUserRoles(id, [role]);
    }
    if (memberships is InMemoryUserSchoolMembershipRepository) {
      memberships.register(id, schools);
    }
  }

  static StudentRegistration _student(
    String id,
    String schoolId,
    String admissionNo,
    String firstName,
    String lastName,
    String className, {
    String division = 'PRIMARY',
    String academicUnit = 'LOWER',
    String boardingStatus = 'DAY',
  }) {
    return StudentRegistration(
      id: id,
      schoolId: schoolId,
      admissionNo: admissionNo,
      firstName: firstName,
      lastName: lastName,
      gender: 'FEMALE',
      className: className,
      streamName: 'A',
      academicYear: '2025/2026',
      studentType: boardingStatus == 'BOARDING' ? 'BOARDING' : 'DAY_SCHOLAR',
      studentStatus: 'ACTIVE',
      division: division,
      academicUnit: academicUnit,
      boardingStatus: boardingStatus,
    );
  }

  static Future<void> _seedActiveTestSchool() async {
    final repo = InMemorySchoolConfigRepository.shared;
    final existing = await repo.getSchool(institution);
    if (existing != null && existing.isActive) return;
    await repo.saveSchool(
      SchoolConfig(
        id: institution,
        code: 'TEST-E2E',
        name: 'E2E Combined Test School',
        registrationNumber: 'TEST-001',
        region: 'Dar es Salaam',
        district: 'Kinondoni',
        ward: 'Test',
        phone: '+255700000000',
        email: 'test@school.local',
        structureType: SchoolStructureType.primarySecondary,
        isActive: true,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}

