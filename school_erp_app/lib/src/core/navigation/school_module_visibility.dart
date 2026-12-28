import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';
import 'package:school_erp_app/src/shared/navigation/shell_navigation.dart';

/// Routes under a dedicated staff workspace — never hide when school toggles modules.
bool isDedicatedWorkspaceRoute(String route) {
  if (route == '__more__') return false;
  const prefixes = [
    '/subject-teacher',
    '/class-teacher',
    '/discipline-officer',
    '/academic-master',
    '/head-driver',
    '/driver',
    '/head-boarding',
    '/boarding-guardian',
    '/head-chef',
    '/kitchen',
    '/school-doctor',
    '/school-nurse',
    '/head-security',
    '/security-guard',
    '/school-secretary',
    '/headmaster',
    '/school-director',
    '/printing-officer',
    '/hr',
    '/parent',
  ];
  for (final prefix in prefixes) {
    if (route == prefix || route.startsWith('$prefix/')) return true;
  }
  return false;
}

/// Maps shell / module routes to runtime module codes from [SchoolStructureCatalog].
String? moduleCodeForRoute(String route) {
  if (isDedicatedWorkspaceRoute(route)) return null;
  if (route.startsWith('/boarding') ||
      route.startsWith('/head-boarding') ||
      route.startsWith('/boarding-guardian')) {
    return 'boarding';
  }
  if (route.startsWith('/security') || route.startsWith('/head-security')) {
    return 'security';
  }
  if (route.startsWith('/transport') ||
      route.startsWith('/head-driver') ||
      route.startsWith('/driver')) {
    return 'transport';
  }
  if (route.startsWith('/health') ||
      route.startsWith('/school-doctor') ||
      route.startsWith('/school-nurse')) {
    return 'health';
  }
  if (route.startsWith('/discipline')) {
    return 'discipline';
  }
  if (route.contains('combinations')) return 'subject_combinations';
  if (route.startsWith('/academic-master') || route.contains('teacher-allocation')) {
    return 'academic_master';
  }
  if (route.contains('advanced') && route.contains('report')) {
    return 'advanced_reporting';
  }
  return null;
}

bool isRouteEnabledForSchool(String route, Set<String> enabledModules) {
  if (enabledModules.isEmpty) return true;
  final code = moduleCodeForRoute(route);
  if (code == null) return true;
  return enabledModules.contains(code);
}

ShellNavigation filterShellNavigation(ShellNavigation nav, Set<String> enabledModules) {
  if (enabledModules.isEmpty) return nav;

  ShellNavItem? filterItem(ShellNavItem item) {
    if (item.route == '__more__' || isDedicatedWorkspaceRoute(item.route)) return item;
    return isRouteEnabledForSchool(item.route, enabledModules) ? item : null;
  }

  final primary = nav.primary.map(filterItem).whereType<ShellNavItem>().toList();
  final sections = nav.sections
      .map((section) {
        final items = section.items.map(filterItem).whereType<ShellNavItem>().toList();
        if (items.isEmpty) return null;
        return ShellNavSection(label: section.label, items: items);
      })
      .whereType<ShellNavSection>()
      .toList();

  return ShellNavigation(primary: primary, sections: sections);
}

List<SisNavEntry> filterSisEntries(List<SisNavEntry> entries, Set<String> enabledModules) {
  if (enabledModules.isEmpty) return entries;
  return entries
      .where((e) => isRouteEnabledForSchool(e.route, enabledModules))
      .toList();
}
