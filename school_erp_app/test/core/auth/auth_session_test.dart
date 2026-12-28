import 'package:flutter_test/flutter_test.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';

void main() {
  group('AuthSession', () {
    test('fromLoginResponse maps tokens and tenant context', () {
      final session = AuthSession.fromLoginResponse({
        'accessToken': 'access-1',
        'refreshToken': 'refresh-1',
        'roles': ['administration'],
        'schoolIds': ['sch-a'],
        'activeSchoolId': 'sch-a',
        'activeRole': 'administration',
        'mustChangePassword': true,
        'user': {
          'id': 'usr-1',
          'email': 'admin@school.test',
          'fullName': 'Admin User',
        },
      });

      expect(session.userId, 'usr-1');
      expect(session.accessToken, 'access-1');
      expect(session.refreshToken, 'refresh-1');
      expect(session.activeSchoolId, 'sch-a');
      expect(session.mustChangePassword, isTrue);
      expect(session.roles, contains(UserRole.administration));
    });

    test('copyWith preserves unchanged fields', () {
      const session = AuthSession(
        userId: 'u1',
        email: 'a@b.c',
        fullName: 'User',
        roles: {UserRole.parent},
        accessToken: 't1',
        refreshToken: 'r1',
        institutionId: 'sch-a',
        schoolIds: ['sch-a'],
        activeSchoolId: 'sch-a',
        activeRoleCode: 'parent',
      );
      final updated = session.copyWith(accessToken: 't2');
      expect(updated.accessToken, 't2');
      expect(updated.refreshToken, 'r1');
    });
  });
}
