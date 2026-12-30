import 'package:flutter/material.dart' show IconData, Icons;
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';

/// Fedena-style module registry + PowerSchool task-based navigation metadata.
class SisNavEntry {
  const SisNavEntry({
    required this.label,
    required this.route,
    required this.category,
    required this.keywords,
    required this.icon,
    this.roles,
  });

  final String label;
  final String route;
  final String category;
  final List<String> keywords;
  final IconData icon;
  final Set<UserRole>? roles;
}

const sisNavigationCatalog = <SisNavEntry>[
  SisNavEntry(
    label: 'Dashboard',
    route: '/dashboard',
    category: 'Overview',
    keywords: ['home', 'start', 'dashlet'],
    icon: Icons.space_dashboard_outlined,
  ),
  SisNavEntry(
    label: 'Students',
    route: '/students',
    category: 'People',
    keywords: ['admission', 'scholar', 'registry', 'batch'],
    icon: Icons.school_outlined,
  ),
  SisNavEntry(
    label: 'Parents',
    route: '/parents',
    category: 'People',
    keywords: ['guardian', 'family'],
    icon: Icons.family_restroom_outlined,
  ),
  SisNavEntry(
    label: 'Academics',
    route: '/academics',
    category: 'Academics',
    keywords: ['classes', 'subjects', 'timetable', 'exams', 'gradebook'],
    icon: Icons.menu_book_outlined,
  ),
  SisNavEntry(
    label: 'NECTA Results',
    route: '/necta-results',
    category: 'Academics',
    keywords: ['necta', 'csee', 'acsee', 'psle', 'sfna', 'ftna', 'division', 'national'],
    icon: Icons.verified_outlined,
  ),
  SisNavEntry(
    label: 'Attendance',
    route: '/academics',
    category: 'Academics',
    keywords: ['present', 'absent', 'roll call'],
    icon: Icons.fact_check_outlined,
  ),
  SisNavEntry(
    label: 'Finance',
    route: '/finance',
    category: 'Finance',
    keywords: ['fees', 'invoice', 'payment', 'billing'],
    icon: Icons.payments_outlined,
    roles: {
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.accountsStaff,
      UserRole.cashier,
      UserRole.procurementAccountant,
      UserRole.chiefAccountant,
      UserRole.parent,
    },
  ),
  SisNavEntry(
    label: 'Boarding',
    route: '/boarding',
    category: 'Operations',
    keywords: ['hostel', 'dorm', 'allocation'],
    icon: Icons.night_shelter_outlined,
  ),
  SisNavEntry(
    label: 'Health',
    route: '/health',
    category: 'Operations',
    keywords: ['clinic', 'medical', 'nurse'],
    icon: Icons.medical_services_outlined,
  ),
  SisNavEntry(
    label: 'Security',
    route: '/security',
    category: 'Operations',
    keywords: ['gate', 'visitor', 'pass'],
    icon: Icons.shield_outlined,
  ),
  SisNavEntry(
    label: 'Transport',
    route: '/transport',
    category: 'Operations',
    keywords: ['bus', 'route', 'driver'],
    icon: Icons.directions_bus_outlined,
  ),
  SisNavEntry(
    label: 'Kitchen',
    route: '/kitchen',
    category: 'Operations',
    keywords: ['meals', 'catering', 'inventory'],
    icon: Icons.restaurant_outlined,
  ),
  SisNavEntry(
    label: 'Discipline',
    route: '/discipline',
    category: 'Operations',
    keywords: ['conduct', 'incident'],
    icon: Icons.gavel_outlined,
  ),
  SisNavEntry(
    label: 'Enterprise Suite',
    route: '/enterprise-suite',
    category: 'Operations',
    keywords: ['library', 'lms', 'quiz', 'necta', 'telemetry', 'gps', 'procurement', 'assets', 'ledger'],
    icon: Icons.hub_outlined,
  ),
  SisNavEntry(
    label: 'Operations Hub',
    route: '/enterprise-hub',
    category: 'Operations',
    keywords: ['admissions', 'alumni', 'certificates', 'ptm', 'counseling', 'wallet', 'pos', 'store', 'facilities', 'budgets', 'statements', 'leave'],
    icon: Icons.workspaces_outlined,
  ),
  SisNavEntry(
    label: 'Workflow',
    route: '/workflow',
    category: 'Administration',
    keywords: ['approval', 'request', 'clearance'],
    icon: Icons.hub_outlined,
  ),
  SisNavEntry(
    label: 'Calendar',
    route: '/calendar',
    category: 'Academics',
    keywords: ['schedule', 'events', 'timetable'],
    icon: Icons.calendar_month_outlined,
    roles: {UserRole.administration, UserRole.superAdmin, UserRole.headmaster, UserRole.academicMaster, UserRole.teacher},
  ),
  SisNavEntry(
    label: 'Reports',
    route: '/reports',
    category: 'Administration',
    keywords: ['analytics', 'export', 'report card'],
    icon: Icons.assessment_outlined,
    roles: {
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.accountsStaff,
      UserRole.chiefAccountant,
      UserRole.academicMaster,
    },
  ),
  SisNavEntry(
    label: 'Settings',
    route: '/settings',
    category: 'Administration',
    keywords: ['configuration', 'branding', 'school', 'institution', 'modules', 'profile'],
    icon: Icons.settings_outlined,
    roles: {UserRole.superAdmin},
  ),
  SisNavEntry(
    label: 'Schools',
    route: '/system-owner/schools',
    category: 'Platform',
    keywords: ['platform', 'multi-school', 'create school', 'control panel'],
    icon: Icons.domain_outlined,
    roles: {UserRole.superAdmin},
  ),
  SisNavEntry(
    label: 'Admin console',
    route: '/school-admin',
    category: 'Administration',
    keywords: ['configuration', 'school', 'administration', 'school admin', 'monitor', 'oversight', 'identity', 'compliance', 'staff', 'logins'],
    icon: Icons.dashboard_customize_outlined,
    roles: {UserRole.administration, UserRole.superAdmin, UserRole.headmaster},
  ),
  SisNavEntry(
    label: 'Staff accounts',
    route: '/school-admin/staff-accounts',
    category: 'Administration',
    keywords: ['login', 'employee', 'access', 'roles', 'hr', 'password'],
    icon: Icons.manage_accounts_outlined,
    roles: {UserRole.administration, UserRole.superAdmin},
  ),
  SisNavEntry(
    label: 'Audit log',
    route: '/audit',
    category: 'Administration',
    keywords: ['security', 'compliance'],
    icon: Icons.fact_check_outlined,
    roles: {UserRole.administration, UserRole.superAdmin},
  ),
  SisNavEntry(
    label: 'Communication center',
    route: '/communication-center',
    category: 'Communication',
    keywords: ['alerts', 'sms', 'announcements', 'approvals', 'inbox', 'emergency'],
    icon: Icons.hub_outlined,
  ),
  SisNavEntry(
    label: 'Approval center',
    route: '/school-director/approvals',
    category: 'Executive',
    keywords: ['director', 'principal', 'approve', 'executive'],
    icon: Icons.fact_check_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Executive analytics',
    route: '/school-director/analytics',
    category: 'Executive',
    keywords: ['director', 'insights', 'performance', 'kpi'],
    icon: Icons.insights_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Department monitoring',
    route: '/school-director/departments',
    category: 'Executive',
    keywords: ['director', 'departments', 'oversight'],
    icon: Icons.domain_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Strategic goals',
    route: '/school-director/strategic-planning',
    category: 'Executive',
    keywords: ['director', 'planning', 'targets', 'goals'],
    icon: Icons.flag_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Risk & compliance',
    route: '/school-director/risk-compliance',
    category: 'Executive',
    keywords: ['director', 'risk', 'compliance', 'audit'],
    icon: Icons.gpp_maybe_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Executive reports',
    route: '/school-director/reports',
    category: 'Executive',
    keywords: ['director', 'export', 'pdf', 'excel', 'report'],
    icon: Icons.assessment_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Communication center',
    route: '/school-director/communications',
    category: 'Executive',
    keywords: ['director', 'announcements', 'policy', 'sms', 'email'],
    icon: Icons.campaign_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Admissions oversight',
    route: '/school-director/admissions',
    category: 'Executive',
    keywords: ['director', 'enrollment', 'applications', 'capacity'],
    icon: Icons.how_to_reg_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Executive audit logs',
    route: '/school-director/audit',
    category: 'Executive',
    keywords: ['director', 'activity', 'logs'],
    icon: Icons.history_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'All executive modules',
    route: '/school-director',
    category: 'Executive',
    keywords: ['director', 'principal', 'executive', 'hub'],
    icon: Icons.apps_outlined,
    roles: {UserRole.schoolDirector},
  ),
  SisNavEntry(
    label: 'Headmaster dashboard',
    route: '/headmaster',
    category: 'Leadership',
    keywords: ['headmaster', 'headmistress', 'operational'],
    icon: Icons.admin_panel_settings_outlined,
    roles: {UserRole.headmaster},
  ),
  SisNavEntry(
    label: 'Admissions',
    route: '/headmaster/admissions',
    category: 'Leadership',
    keywords: ['headmaster', 'register', 'admission', 'enrollment'],
    icon: Icons.how_to_reg_outlined,
    roles: {UserRole.headmaster},
  ),
  SisNavEntry(
    label: 'Student management',
    route: '/headmaster/students',
    category: 'Leadership',
    keywords: ['headmaster', 'students', 'promote', 'transfer'],
    icon: Icons.school_outlined,
    roles: {UserRole.headmaster},
  ),
  SisNavEntry(
    label: 'Approval center',
    route: '/headmaster/approvals',
    category: 'Leadership',
    keywords: ['headmaster', 'approve', 'suspension', 'expulsion'],
    icon: Icons.fact_check_outlined,
    roles: {UserRole.headmaster},
  ),
  SisNavEntry(
    label: 'Headmaster reports',
    route: '/headmaster/reports',
    category: 'Leadership',
    keywords: ['headmaster', 'export', 'pdf', 'excel'],
    icon: Icons.assessment_outlined,
    roles: {UserRole.headmaster},
  ),
];

List<SisNavEntry> sisEntriesForRoles(Set<UserRole> roles) {
  final dedicated = primaryDedicatedStaffRole(roles);
  if (dedicated != null) {
    return sisNavigationCatalog.where((e) => dedicatedRoleAllowsPath(dedicated, e.route)).toList();
  }

  final hrOnly = roles.contains(UserRole.hrStaff) &&
      !roles.contains(UserRole.accountsStaff) &&
      !roles.contains(UserRole.administration) &&
      !roles.contains(UserRole.superAdmin) &&
      !roles.contains(UserRole.headmaster);
  const hrBlockedRoutes = {'/students', '/parents', '/finance'};

  return sisNavigationCatalog.where((e) {
    if (hrOnly && hrBlockedRoutes.contains(e.route)) return false;
    if (e.roles == null) return true;
    return e.roles!.any(roles.contains);
  }).toList();
}

List<BreadcrumbSegment> breadcrumbsForPath(String path) {
  if (path.startsWith('/finance/receipt/')) {
    return const [
      BreadcrumbSegment(label: 'Finance', route: '/finance'),
      BreadcrumbSegment(label: 'Fee collection', route: '/finance/invoices'),
      BreadcrumbSegment(label: 'Receipt'),
    ];
  }
  if (path.startsWith('/finance/') && path != '/finance') {
    final sub = _fedenaSubmoduleLabel(FedenaSubmoduleAreas.finance, path);
    if (sub != null) {
      return [
        const BreadcrumbSegment(label: 'Finance', route: '/finance'),
        BreadcrumbSegment(label: sub),
      ];
    }
  }
  if (path.startsWith('/academics/') && path != '/academics') {
    final sub = _fedenaSubmoduleLabel(FedenaSubmoduleAreas.academics, path) ??
        (path.contains('register') ? 'Attendance register' : null);
    if (sub != null) {
      return [
        const BreadcrumbSegment(label: 'Academics', route: '/academics'),
        BreadcrumbSegment(label: sub),
      ];
    }
  }
  if (path.startsWith('/students/') &&
      path != '/students' &&
      path != '/students/directory' &&
      path != '/students/admit' &&
      path != '/students/batch') {
    if (path.endsWith('/edit')) {
      return const [
        BreadcrumbSegment(label: 'Students', route: '/students'),
        BreadcrumbSegment(label: 'Edit student'),
      ];
    }
    return const [
      BreadcrumbSegment(label: 'Students', route: '/students'),
      BreadcrumbSegment(label: 'Student record'),
    ];
  }
  if (path == '/students/directory' || path == '/students/admit' || path == '/students/batch') {
    final label = switch (path) {
      '/students/admit' => 'Admission',
      '/students/batch' => 'Batch registration',
      _ => 'Student directory',
    };
    return [
      const BreadcrumbSegment(label: 'Students', route: '/students'),
      BreadcrumbSegment(label: label),
    ];
  }
  final area = FedenaSubmoduleAreas.forBaseRoute(path);
  if (area != null && path != area.baseRoute) {
    final sub = _fedenaSubmoduleLabel(area, path);
    if (sub != null) {
      return [
        BreadcrumbSegment(label: area.title, route: area.baseRoute),
        BreadcrumbSegment(label: sub),
      ];
    }
  }
  if (path == '/workflow/requests') {
    return const [
      BreadcrumbSegment(label: 'Workflow', route: '/workflow'),
      BreadcrumbSegment(label: 'My requests'),
    ];
  }
  if (path.startsWith('/workflow/timeline/')) {
    return const [
      BreadcrumbSegment(label: 'Workflow', route: '/workflow'),
      BreadcrumbSegment(label: 'Request timeline'),
    ];
  }
  if (path.startsWith('/workflow/analytics')) {
    return const [
      BreadcrumbSegment(label: 'Workflow', route: '/workflow'),
      BreadcrumbSegment(label: 'Analytics'),
    ];
  }
  if (path.startsWith('/workflow/policy-settings')) {
    return const [
      BreadcrumbSegment(label: 'Workflow', route: '/workflow'),
      BreadcrumbSegment(label: 'Policy settings'),
    ];
  }
  if (path.startsWith('/school-director/') && path != '/school-director') {
    final sub = _schoolDirectorSubmoduleLabel(path);
    if (sub != null) {
      return [
        const BreadcrumbSegment(label: 'Executive', route: '/school-director'),
        BreadcrumbSegment(label: sub),
      ];
    }
  }
  if (path == '/headmaster') {
    return const [BreadcrumbSegment(label: 'Headmaster modules')];
  }
  if (path.startsWith('/headmaster/') && path != '/headmaster') {
    final sub = _headmasterSubmoduleLabel(path);
    if (sub != null) {
      return [
        const BreadcrumbSegment(label: 'Headmaster', route: '/headmaster'),
        BreadcrumbSegment(label: sub),
      ];
    }
  }
  if (path == '/school-director') {
    return const [BreadcrumbSegment(label: 'Executive modules')];
  }
  for (final entry in sisNavigationCatalog) {
    if (entry.route == path) {
      return [BreadcrumbSegment(label: entry.label)];
    }
  }
  return const [BreadcrumbSegment(label: 'Home', route: '/dashboard')];
}

class BreadcrumbSegment {
  const BreadcrumbSegment({required this.label, this.route});
  final String label;
  final String? route;
}

String? _fedenaSubmoduleLabel(FedenaSubmoduleArea area, String path) {
  FedenaSubmodule? best;
  for (final s in area.submodules) {
    if (path == s.route || path.startsWith('${s.route}/')) {
      if (best == null || s.route.length > best.route.length) best = s;
    }
  }
  return best?.label;
}

String? _headmasterSubmoduleLabel(String path) {
  const labels = <String, String>{
    '/headmaster/admissions': 'Admissions',
    '/headmaster/students': 'Students',
    '/headmaster/academics': 'Academics',
    '/headmaster/staff': 'Staff',
    '/headmaster/discipline': 'Discipline',
    '/headmaster/communications': 'Communications',
    '/headmaster/hostel': 'Hostel',
    '/headmaster/security': 'Security',
    '/headmaster/health': 'Health',
    '/headmaster/transport': 'Transport',
    '/headmaster/kitchen': 'Kitchen',
    '/headmaster/reports': 'Reports',
    '/headmaster/approvals': 'Approval center',
    '/headmaster/audit': 'Audit logs',
  };
  for (final entry in labels.entries) {
    if (path == entry.key || path.startsWith('${entry.key}/')) return entry.value;
  }
  return null;
}

String? _schoolDirectorSubmoduleLabel(String path) {
  const labels = <String, String>{
    '/school-director/approvals': 'Approval center',
    '/school-director/analytics': 'Executive analytics',
    '/school-director/departments': 'Department monitoring',
    '/school-director/communications': 'Communication center',
    '/school-director/strategic-planning': 'Strategic goals',
    '/school-director/risk-compliance': 'Risk & compliance',
    '/school-director/admissions': 'Admissions oversight',
    '/school-director/reports': 'Executive reports',
    '/school-director/audit': 'Audit logs',
  };
  for (final entry in labels.entries) {
    if (path == entry.key || path.startsWith('${entry.key}/')) return entry.value;
  }
  return null;
}
