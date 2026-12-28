import 'package:flutter/material.dart' show IconData;
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/school_module_visibility.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';

/// Modules shown on Fedena-style dashboard launcher (role-filtered, de-duplicated by route).
List<({String label, IconData icon, String route, String? subtitle})> fedenaDashboardModules(
  Set<UserRole> roles, {
  Set<String> enabledModules = const {},
}) {
  final seen = <String>{};
  final out = <({String label, IconData icon, String route, String? subtitle})>[];
  for (final e in filterSisEntries(sisEntriesForRoles(roles), enabledModules)) {
    if (e.route == '/dashboard' || seen.contains(e.route)) continue;
    seen.add(e.route);
    out.add((label: e.label, icon: e.icon, route: e.route, subtitle: e.category));
  }
  return out;
}
