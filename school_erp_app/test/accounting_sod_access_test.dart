import 'package:flutter_test/flutter_test.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';

void main() {
  group('Flutter Accounting SoD Role & Route Guards', () {
    test('parses cashier, procurementAccountant, and chiefAccountant role codes', () {
      expect(userRoleFromCode('cashier'), UserRole.cashier);
      expect(userRoleFromCode('procurementAccountant'), UserRole.procurementAccountant);
      expect(userRoleFromCode('procurement_accountant'), UserRole.procurementAccountant);
      expect(userRoleFromCode('chiefAccountant'), UserRole.chiefAccountant);
      expect(userRoleFromCode('chief_accountant'), UserRole.chiefAccountant);
    });

    test('assigns dedicated hubs and strict route boundaries', () {
      expect(dedicatedRoleHub(UserRole.cashier)?.route, '/finance/operations');
      expect(dedicatedRoleHub(UserRole.procurementAccountant)?.route, '/finance/operations');
      expect(dedicatedRoleHub(UserRole.chiefAccountant)?.route, '/finance/operations');

      // Cashier: fee receipts allowed; HR & fee-structure/GL routes denied
      expect(dedicatedRoleAllowsPath(UserRole.cashier, '/finance/payments'), isTrue);
      expect(dedicatedRoleAllowsPath(UserRole.cashier, '/finance/categories'), isFalse);
      expect(dedicatedRoleAllowsPath(UserRole.cashier, '/hr/payroll'), isFalse);

      // Procurement Accountant: procurement hub & enterprise suite allowed; student fee & payroll routes denied
      expect(dedicatedRoleAllowsPath(UserRole.procurementAccountant, '/finance/operations'), isTrue);
      expect(dedicatedRoleAllowsPath(UserRole.procurementAccountant, '/enterprise-suite'), isTrue);
      expect(dedicatedRoleAllowsPath(UserRole.procurementAccountant, '/finance/payments'), isFalse);
      expect(dedicatedRoleAllowsPath(UserRole.procurementAccountant, '/hr/payroll'), isFalse);

      // Chief Accountant: approvals, GL & payroll allowed
      expect(dedicatedRoleAllowsPath(UserRole.chiefAccountant, '/finance/operations'), isTrue);
      expect(dedicatedRoleAllowsPath(UserRole.chiefAccountant, '/finance/journal'), isTrue);
      expect(dedicatedRoleAllowsPath(UserRole.chiefAccountant, '/hr/payroll'), isTrue);
    });
  });
}
