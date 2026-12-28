// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

/// Generates a JSON permissions matrix for all 27 ERP roles.
void main() {
  final rbac = RbacService();
  final roles = ErpRole.values.map((role) {
    return {
      'role': role.name,
      'permissions': {
        'viewStudents': rbac.canViewStudents(role),
        'manageStudents': rbac.canManageStudents(role),
        'accessFinance': rbac.canAccessFinance(role),
        'reviewWorkflow': rbac.canReviewWorkflow(role),
        'accessHr': rbac.canAccessHr(role),
        'managePlatformSchools': rbac.canManagePlatformSchools(role),
        'accessAcademics': rbac.canAccessAcademics(role),
        'accessBoarding': rbac.canAccessBoarding(role),
        'accessHealth': rbac.canAccessHealth(role),
        'accessSecurity': rbac.canAccessSecurity(role),
      },
    };
  }).toList();

  final report = {
    'roleCount': roles.length,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'roles': roles,
    'privilegeEscalationChecks': {
      'onlySuperAdminManagesPlatform': roles
          .where((r) => r['role'] != 'superAdmin' && r['permissions']['managePlatformSchools'] == true)
          .isEmpty,
    },
  };

  print(jsonEncode(report));
}
