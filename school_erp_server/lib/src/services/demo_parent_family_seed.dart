import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';

/// Demo guardian emails: siblings share one parent account (two students per family).
class DemoParentFamilySeed {
  DemoParentFamilySeed._();

  static const demoPassword = 'DemoPass1!';

  static const _schoolByUserId = <String, String>{
    'demo-par-hassan': Institution.lowerSchoolId,
    'demo-par-mwangi': Institution.lowerSchoolId,
    'demo-par-joseph': Institution.lowerSchoolId,
    'demo-par-kimaro': Institution.lowerSchoolId,
    'demo-par-mollel': Institution.secondarySchoolId,
    'demo-par-nyoni': Institution.secondarySchoolId,
    'demo-par-mushi': Institution.secondarySchoolId,
    'demo-par-omary': Institution.secondarySchoolId,
  };

  static const _guardianByStudentId = <String, _GuardianContact>{
    'std-lower-001': _GuardianContact(
      email: 'hassan.family@demo.school.tz',
      firstName: 'Ali',
      lastName: 'Hassan',
      userId: 'demo-par-hassan',
    ),
    'std-lower-002': _GuardianContact(
      email: 'hassan.family@demo.school.tz',
      firstName: 'Ali',
      lastName: 'Hassan',
      userId: 'demo-par-hassan',
    ),
    'std-lower-003': _GuardianContact(
      email: 'mwangi.family@demo.school.tz',
      firstName: 'John',
      lastName: 'Mwangi',
      userId: 'demo-par-mwangi',
    ),
    'std-lower-004': _GuardianContact(
      email: 'mwangi.family@demo.school.tz',
      firstName: 'John',
      lastName: 'Mwangi',
      userId: 'demo-par-mwangi',
    ),
    'std-lower-005': _GuardianContact(
      email: 'joseph.family@demo.school.tz',
      firstName: 'Mary',
      lastName: 'Joseph',
      userId: 'demo-par-joseph',
    ),
    'std-lower-006': _GuardianContact(
      email: 'joseph.family@demo.school.tz',
      firstName: 'Mary',
      lastName: 'Joseph',
      userId: 'demo-par-joseph',
    ),
    'std-lower-007': _GuardianContact(
      email: 'kimaro.family@demo.school.tz',
      firstName: 'Peter',
      lastName: 'Kimaro',
      userId: 'demo-par-kimaro',
    ),
    'std-lower-008': _GuardianContact(
      email: 'kimaro.family@demo.school.tz',
      firstName: 'Peter',
      lastName: 'Kimaro',
      userId: 'demo-par-kimaro',
    ),
    'std-rc-001': _GuardianContact(
      email: 'mollel.family@demo.school.tz',
      firstName: 'Grace',
      lastName: 'Mollel',
      userId: 'demo-par-mollel',
    ),
    'std-rc-002': _GuardianContact(
      email: 'mollel.family@demo.school.tz',
      firstName: 'Grace',
      lastName: 'Mollel',
      userId: 'demo-par-mollel',
    ),
    'std-rc-003': _GuardianContact(
      email: 'nyoni.family@demo.school.tz',
      firstName: 'James',
      lastName: 'Nyoni',
      userId: 'demo-par-nyoni',
    ),
    'std-rc-004': _GuardianContact(
      email: 'nyoni.family@demo.school.tz',
      firstName: 'James',
      lastName: 'Nyoni',
      userId: 'demo-par-nyoni',
    ),
    'std-rc-005': _GuardianContact(
      email: 'mushi.family@demo.school.tz',
      firstName: 'Anna',
      lastName: 'Mushi',
      userId: 'demo-par-mushi',
    ),
    'std-rc-006': _GuardianContact(
      email: 'mushi.family@demo.school.tz',
      firstName: 'Anna',
      lastName: 'Mushi',
      userId: 'demo-par-mushi',
    ),
    'std-rc-007': _GuardianContact(
      email: 'omary.family@demo.school.tz',
      firstName: 'Hassan',
      lastName: 'Omary',
      userId: 'demo-par-omary',
    ),
    'std-rc-008': _GuardianContact(
      email: 'omary.family@demo.school.tz',
      firstName: 'Hassan',
      lastName: 'Omary',
      userId: 'demo-par-omary',
    ),
  };

  static StudentRegistration? applyGuardian(StudentRegistration student) {
    final contact = _guardianByStudentId[student.id];
    if (contact == null) return null;
    return StudentRegistration.fromJson({
      ...student.toJson(),
      'primaryContact': 'GUARDIAN',
      'guardianFirstName': contact.firstName,
      'guardianLastName': contact.lastName,
      'guardianPhone': '+255712000999',
      'guardianEmail': contact.email,
    });
  }

  static List<_GuardianContact> uniqueFamilies() {
    final seen = <String>{};
    final families = <_GuardianContact>[];
    for (final contact in _guardianByStudentId.values) {
      if (!seen.add(contact.userId)) continue;
      families.add(contact);
    }
    return families;
  }

  static Future<void> ensureDemoParentUsers({
    required UserRepository users,
    required UserSchoolMembershipRepository memberships,
  }) async {
    for (final family in uniqueFamilies()) {
      final existing = await users.findByEmail(family.email);
      if (existing != null) {
        if (!existing.roleCodes.contains('parent')) {
          await users.assignRole(existing.id, 'parent');
        }
        final schoolId = _schoolByUserId[family.userId] ?? Institution.lowerSchoolId;
        await memberships.addMembership(userId: existing.id, schoolId: schoolId);
        continue;
      }
      await users.createUser(
        id: family.userId,
        email: family.email,
        fullName: '${family.firstName} ${family.lastName}',
        passwordHash: PasswordHasher.hash(demoPassword),
      );
      await users.assignRole(family.userId, 'parent');
      final schoolId = _schoolByUserId[family.userId] ?? Institution.lowerSchoolId;
      await memberships.addMembership(userId: family.userId, schoolId: schoolId);
    }
  }
}

class _GuardianContact {
  const _GuardianContact({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.userId,
  });

  final String email;
  final String firstName;
  final String lastName;
  final String userId;
}
