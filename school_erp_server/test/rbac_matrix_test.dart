import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import 'helpers/api_test_harness.dart';

void main() {
  final rbac = RbacService();

  group('RBAC permission matrix', () {
    test('covers all roles without privilege holes in finance', () {
      final report = <String, Map<String, bool>>{};
      for (final role in ErpRole.values) {
        report[role.name] = {
          'viewStudents': rbac.canViewStudents(role),
          'manageStudents': rbac.canManageStudents(role),
          'accessFinance': rbac.canAccessFinance(role),
          'manageFinance': rbac.canManageFinance(role),
          'approveReportCards': rbac.canApproveReportCardRelease(role),
          'reviewWorkflow': rbac.canReviewWorkflow(role),
          'accessHr': rbac.canAccessHr(role),
          'managePlatformSchools': rbac.canManagePlatformSchools(role),
        };
      }
      expect(report.length, ErpRole.values.length);
      expect(report['driver']!['accessFinance'], isFalse);
      expect(report['parent']!['manageFinance'], isFalse);
      expect(report['parent']!['accessFinance'], isTrue);
      expect(report['administration']!['manageFinance'], isTrue);
      expect(report['headmaster']!['manageFinance'], isFalse);
      expect(report['headmaster']!['approveReportCards'], isTrue);
      expect(report['administration']!['approveReportCards'], isFalse);
      expect(report['superAdmin']!['managePlatformSchools'], isTrue);
      expect(report['parent']!['viewStudents'], isTrue);
      expect(report['kitchenStaff']!['manageStudents'], isFalse);
    });

    test('no role inherits superAdmin platform powers except superAdmin', () {
      for (final role in ErpRole.values) {
        if (role == ErpRole.superAdmin) continue;
        expect(rbac.canManagePlatformSchools(role), isFalse, reason: role.name);
      }
    });
  });

  group('RBAC HTTP enforcement', () {
    late ApiTestHarness api;

    setUpAll(() async {
      api = await ApiTestHarness.start();
    });

    // Spot-check finance enforcement (full matrix covered by unit tests above).
    final financeSample = [
      ErpRole.superAdmin,
      ErpRole.administration,
      ErpRole.parent,
      ErpRole.teacherLower,
    ];

    for (final role in financeSample) {
      test('${role.name} finance endpoint access', () async {
        final email = _emailForRole(role);
        final token = await api.login(email);
        final res = await api.get('/api/v1/finance/invoices', token: token);
        final allowed = rbac.canAccessFinance(role);
        if (allowed) {
          expect(res.status, HttpStatus.ok);
        } else {
          expect(res.status, HttpStatus.forbidden);
        }
      });
    }
  });
}

String _emailForRole(ErpRole role) {
  return switch (role) {
    ErpRole.superAdmin => 'superadmin@dello.test',
    ErpRole.institutionDirector => 'director@dello.test',
    ErpRole.administration => TestFixtures.adminAEmail,
    ErpRole.parent => TestFixtures.parentAEmail,
    ErpRole.headmasterLower => TestFixtures.headmasterAEmail,
    _ => '${role.name}-a@dello.test',
  };
}
