import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/legacy_hr_role_service.dart';
import 'package:test/test.dart';

void main() {
  group('LegacyHrRoleService', () {
    late InMemoryUserRepository users;
    late InMemoryHrRepository hr;
    late LegacyHrRoleService service;

    setUp(() {
      users = InMemoryUserRepository();
      hr = InMemoryHrRepository.test();
      InMemoryHrRepository.seedDemo(hr);
      service = LegacyHrRoleService(users: users, hr: hr);
    });

    test('keeps dedicated demo finance login unchanged', () async {
      users.register(
        const AuthUser(
          id: 'demo-accountsStaff',
          email: 'accountsStaff@demo.school.tz',
          fullName: 'Demo Accounts / Finance',
          roleCodes: ['accountsStaff'],
        ),
        password: 'DemoPass1!',
      );

      final result = await service.normalizeIfLegacyHr(
        (await users.findById('demo-accountsStaff'))!,
      );

      expect(result.roleCodes, ['accountsStaff']);
    });

    test('keeps accountsStaff when no HR employee exists', () async {
      users.register(
        const AuthUser(
          id: 'usr-fin-1',
          email: 'finance@school.tz',
          fullName: 'Finance Officer',
          roleCodes: ['accountsStaff'],
        ),
        password: 'DemoPass1!',
      );

      final result = await service.normalizeIfLegacyHr(
        (await users.findById('usr-fin-1'))!,
      );

      expect(result.roleCodes, ['accountsStaff']);
    });

    test('migrates legacy HR employee still tagged accountsStaff in admin dept', () async {
      users.register(
        const AuthUser(
          id: 'usr-hr-legacy',
          email: 'legacy.hr@school.tz',
          fullName: 'Legacy HR',
          roleCodes: ['accountsStaff'],
        ),
        password: 'DemoPass1!',
      );
      await hr.saveEmployee(
        Employee.fromBody(
          'sch-1',
          {
            'id': 'emp-legacy-hr',
            'userId': 'usr-hr-legacy',
            'employeeNumber': 'EMP-9001',
            'firstName': 'Legacy',
            'lastName': 'HR',
            'departmentId': 'dept-admin',
            'roleId': 'accountsStaff',
            'profile': {'systemRole': 'accountsStaff'},
          },
        ),
      );

      final result = await service.normalizeIfLegacyHr(
        (await users.findById('usr-hr-legacy'))!,
      );

      expect(result.roleCodes, ['hrStaff']);
    });

    test('keeps accountsStaff when HR employee is finance affiliated', () async {
      users.register(
        const AuthUser(
          id: 'usr-fin-2',
          email: 'accountant@school.tz',
          fullName: 'Accountant',
          roleCodes: ['accountsStaff'],
        ),
        password: 'DemoPass1!',
      );
      await hr.saveEmployee(
        Employee.fromBody(
          'sch-1',
          {
            'id': 'emp-fin-2',
            'userId': 'usr-fin-2',
            'employeeNumber': 'EMP-9002',
            'firstName': 'School',
            'lastName': 'Accountant',
            'departmentId': 'dept-fin',
            'roleId': 'accountsStaff',
            'profile': {'systemRole': 'accountsStaff'},
          },
        ),
      );

      final result = await service.normalizeIfLegacyHr(
        (await users.findById('usr-fin-2'))!,
      );

      expect(result.roleCodes, ['accountsStaff']);
    });
  });
}
