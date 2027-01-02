import 'package:flutter/material.dart' show IconData, Icons;
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';

class ShellNavItem {
  const ShellNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
}

class ShellNavSection {
  const ShellNavSection({required this.label, required this.items});

  final String label;
  final List<ShellNavItem> items;
}

class ShellNavigation {
  const ShellNavigation({required this.primary, required this.sections});

  final List<ShellNavItem> primary;
  final List<ShellNavSection> sections;

  List<ShellNavItem> get allItems => [
        for (final section in sections) ...section.items,
      ];
}

/// Bottom-bar / sidebar entry for admin-granted [extraModuleAccess] codes.
ShellNavItem? shellNavItemForExtraModule(String moduleCode) {
  switch (moduleCode) {
    case 'hr':
      return const ShellNavItem(
        label: 'HR',
        icon: Icons.badge_outlined,
        selectedIcon: Icons.badge,
        route: '/hr',
      );
    case 'finance':
      return const ShellNavItem(
        label: 'Finance',
        icon: Icons.payments_outlined,
        selectedIcon: Icons.payments,
        route: '/finance',
      );
    case 'reports':
      return const ShellNavItem(
        label: 'Reports',
        icon: Icons.assessment_outlined,
        selectedIcon: Icons.assessment,
        route: '/reports',
      );
    case 'students':
      return const ShellNavItem(
        label: 'Students',
        icon: Icons.school_outlined,
        selectedIcon: Icons.school,
        route: '/students',
      );
    case 'parents':
      return const ShellNavItem(
        label: 'Parents',
        icon: Icons.family_restroom_outlined,
        selectedIcon: Icons.family_restroom,
        route: '/parents',
      );
    case 'academics':
      return const ShellNavItem(
        label: 'Academics',
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book,
        route: '/academics',
      );
    case 'boarding':
      return const ShellNavItem(
        label: 'Boarding',
        icon: Icons.night_shelter_outlined,
        selectedIcon: Icons.night_shelter,
        route: '/boarding',
      );
    case 'transport':
      return const ShellNavItem(
        label: 'Transport',
        icon: Icons.directions_bus_outlined,
        selectedIcon: Icons.directions_bus,
        route: '/transport',
      );
    case 'health':
      return const ShellNavItem(
        label: 'Health',
        icon: Icons.medical_services_outlined,
        selectedIcon: Icons.medical_services,
        route: '/health',
      );
    case 'security':
      return const ShellNavItem(
        label: 'Security',
        icon: Icons.shield_outlined,
        selectedIcon: Icons.shield,
        route: '/security',
      );
    case 'discipline':
      return const ShellNavItem(
        label: 'Discipline',
        icon: Icons.gavel_outlined,
        selectedIcon: Icons.gavel,
        route: '/discipline',
      );
    case 'kitchen':
      return const ShellNavItem(
        label: 'Kitchen',
        icon: Icons.restaurant_outlined,
        selectedIcon: Icons.restaurant,
        route: '/kitchen',
      );
    case 'workflow':
      return const ShellNavItem(
        label: 'Workflow',
        icon: Icons.hub_outlined,
        selectedIcon: Icons.hub,
        route: '/workflow',
      );
    case 'communication':
    case 'communication_center':
      return const ShellNavItem(
        label: 'Comms',
        icon: Icons.campaign_outlined,
        selectedIcon: Icons.campaign,
        route: '/communication-center',
      );
    default:
      return null;
  }
}

ShellNavigation mergeExtraModuleAccess(
  ShellNavigation nav,
  List<String> extraModuleAccess,
) {
  if (extraModuleAccess.isEmpty) return nav;

  final existingRoutes = {
    for (final item in nav.primary) item.route,
    for (final item in nav.allItems) item.route,
  };

  final extraItems = <ShellNavItem>[];
  for (final code in extraModuleAccess) {
    final item = shellNavItemForExtraModule(code);
    if (item == null || existingRoutes.contains(item.route)) continue;
    extraItems.add(item);
    existingRoutes.add(item.route);
  }
  if (extraItems.isEmpty) return nav;

  final primary = List<ShellNavItem>.from(nav.primary);
  final moreIndex = primary.indexWhere((item) => item.route == '__more__');
  if (moreIndex >= 0 && primary.length < 5) {
    primary.insertAll(moreIndex, extraItems.take(5 - primary.length));
  }

  final sections = List<ShellNavSection>.from(nav.sections);
  sections.add(ShellNavSection(label: 'Extra access', items: extraItems));

  return ShellNavigation(primary: primary, sections: sections);
}

bool _isHrOfficerOnly(Set<UserRole> roles) =>
    roles.contains(UserRole.hrStaff) &&
    !roles.contains(UserRole.accountsStaff) &&
    !roles.contains(UserRole.administration) &&
    !roles.contains(UserRole.superAdmin) &&
    !roles.contains(UserRole.headmaster);

const _hrOfficerShellNavigation = ShellNavigation(
  primary: [
    ShellNavItem(
      label: 'Dashboard',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard,
      route: '/hr/dashboard',
    ),
    ShellNavItem(
      label: 'Employees',
      icon: Icons.groups_outlined,
      selectedIcon: Icons.groups,
      route: '/hr/employees',
    ),
    ShellNavItem(
      label: 'Payroll',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      route: '/hr/payroll',
    ),
    ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
  ],
  sections: [
    ShellNavSection(
      label: 'HR',
      items: [
        ShellNavItem(
          label: 'All modules',
          icon: Icons.apps_outlined,
          selectedIcon: Icons.apps,
          route: '/hr/modules',
        ),
        ShellNavItem(
          label: 'Attendance',
          icon: Icons.fact_check_outlined,
          selectedIcon: Icons.fact_check,
          route: '/hr/attendance',
        ),
        ShellNavItem(
          label: 'Leave',
          icon: Icons.event_busy_outlined,
          selectedIcon: Icons.event_busy,
          route: '/hr/leave',
        ),
        ShellNavItem(
          label: 'Self service',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          route: '/hr/self-service',
        ),
        ShellNavItem(
          label: 'Reports',
          icon: Icons.assessment_outlined,
          selectedIcon: Icons.assessment,
          route: '/hr/reports',
        ),
        ShellNavItem(
          label: 'Report Student Case',
          icon: Icons.report_problem_outlined,
          selectedIcon: Icons.report_problem,
          route: '/discipline/report',
        ),
        ShellNavItem(
          label: 'Request Materials',
          icon: Icons.inventory_outlined,
          selectedIcon: Icons.inventory,
          route: '/store/request-materials',
        ),
      ],
    ),
  ],
);

ShellNavItem _sisToNavItem(SisNavEntry entry) => ShellNavItem(
      label: entry.label,
      icon: entry.icon,
      selectedIcon: entry.icon,
      route: entry.route,
    );

/// Build sidebar navigation from SIS catalog entries grouped by category.
ShellNavigation buildShellNavigationFromSisEntries(List<SisNavEntry> entries) {
  final seen = <String>{};
  final deduped = <SisNavEntry>[];
  for (final entry in entries) {
    if (seen.contains(entry.route)) continue;
    seen.add(entry.route);
    deduped.add(entry);
  }

  final primary = <ShellNavItem>[];
  for (final entry in deduped) {
    if (primary.length >= 3) break;
    primary.add(_sisToNavItem(entry));
  }
  if (primary.isEmpty) {
    primary.add(
      const ShellNavItem(
        label: 'Home',
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard,
        route: '/dashboard',
      ),
    );
  }
  if (primary.length < 4) {
    primary.add(
      const ShellNavItem(
        label: 'More',
        icon: Icons.apps_outlined,
        selectedIcon: Icons.apps,
        route: '__more__',
      ),
    );
  }

  final byCategory = <String, List<ShellNavItem>>{};
  for (final entry in deduped) {
    byCategory.putIfAbsent(entry.category, () => []).add(_sisToNavItem(entry));
  }

  final sections = byCategory.entries
      .map((e) => ShellNavSection(label: e.key, items: e.value))
      .toList();

  return ShellNavigation(primary: primary, sections: sections);
}

ShellNavigation shellNavigationForRoles(
  Set<UserRole> roles, {
  List<String> extraModuleAccess = const [],
}) {
  if (roles.contains(UserRole.superAdmin)) {
    final platformPrimary = [
      const ShellNavItem(
        label: 'Platform',
        icon: Icons.cloud_outlined,
        selectedIcon: Icons.cloud,
        route: '/system-owner/dashboard',
      ),
      if (!DeploymentConfig.singleInstitution)
        const ShellNavItem(
          label: 'Schools',
          icon: Icons.domain_outlined,
          selectedIcon: Icons.domain,
          route: '/system-owner/schools',
        ),
      const ShellNavItem(
        label: 'Home',
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard,
        route: '/dashboard',
      ),
      const ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
    ];
    final platformSections = [
      const ShellNavSection(
        label: 'Platform',
        items: [
          ShellNavItem(
            label: 'System owner',
            icon: Icons.admin_panel_settings_outlined,
            selectedIcon: Icons.admin_panel_settings,
            route: '/system-owner',
          ),
          ShellNavItem(
            label: 'Platform dashboard',
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights,
            route: '/system-owner/dashboard',
          ),
          if (!DeploymentConfig.singleInstitution)
            ShellNavItem(
              label: 'Schools',
              icon: Icons.domain_outlined,
              selectedIcon: Icons.domain,
              route: '/system-owner/schools',
            ),
          ShellNavItem(
            label: 'Enterprise suite',
            icon: Icons.hub_outlined,
            selectedIcon: Icons.hub,
            route: '/enterprise-suite',
          ),
        ],
      ),
    ];
    return mergeExtraModuleAccess(
      ShellNavigation(primary: platformPrimary, sections: platformSections),
      extraModuleAccess,
    );
  }

  if (roles.contains(UserRole.administration) && !roles.contains(UserRole.superAdmin)) {
    return mergeExtraModuleAccess(
      const ShellNavigation(
        primary: [
          ShellNavItem(
            label: 'Monitor',
            icon: Icons.monitor_heart_outlined,
            selectedIcon: Icons.monitor_heart,
            route: '/school-admin',
          ),
          ShellNavItem(
            label: 'Staff access',
            icon: Icons.manage_accounts_outlined,
            selectedIcon: Icons.manage_accounts,
            route: '/school-admin/staff-accounts',
          ),
          ShellNavItem(
            label: 'Audit',
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
            route: '/audit',
          ),
          ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
        ],
        sections: [
          ShellNavSection(
            label: 'Administration',
            items: [
              ShellNavItem(
                label: 'Admin console',
                icon: Icons.dashboard_customize_outlined,
                selectedIcon: Icons.dashboard_customize,
                route: '/school-admin',
              ),
              ShellNavItem(
                label: 'Staff accounts',
                icon: Icons.manage_accounts_outlined,
                selectedIcon: Icons.manage_accounts,
                route: '/school-admin/staff-accounts',
              ),
              ShellNavItem(
                label: 'Audit log',
                icon: Icons.fact_check_outlined,
                selectedIcon: Icons.fact_check,
                route: '/audit',
              ),
              ShellNavItem(
                label: 'Enterprise suite',
                icon: Icons.hub_outlined,
                selectedIcon: Icons.hub,
                route: '/enterprise-suite',
              ),
              ShellNavItem(
                label: 'Operations hub',
                icon: Icons.workspaces_outlined,
                selectedIcon: Icons.workspaces,
                route: '/enterprise-hub',
              ),
              ShellNavItem(
                label: 'NECTA results',
                icon: Icons.verified_outlined,
                selectedIcon: Icons.verified,
                route: '/necta-results',
              ),
            ],
          ),
        ],
      ),
      extraModuleAccess,
    );
  }

  if (_isHrOfficerOnly(roles)) {
    return mergeExtraModuleAccess(_hrOfficerShellNavigation, extraModuleAccess);
  }

  if (roles.contains(UserRole.parent) &&
      !roles.contains(UserRole.administration) &&
      !roles.contains(UserRole.superAdmin)) {
    return mergeExtraModuleAccess(
      const ShellNavigation(
        primary: [
          ShellNavItem(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            route: '/parent',
          ),
          ShellNavItem(
            label: 'Academics',
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book,
            route: '/parent/academics',
          ),
          ShellNavItem(
            label: 'Fees',
            icon: Icons.payments_outlined,
            selectedIcon: Icons.payments,
            route: '/parent/fees',
          ),
          ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
        ],
        sections: [
          ShellNavSection(
            label: 'Parent portal',
            items: [
              ShellNavItem(label: 'Leave', icon: Icons.event_busy_outlined, selectedIcon: Icons.event_busy, route: '/parent/leave'),
              ShellNavItem(label: 'Attendance', icon: Icons.fact_check_outlined, selectedIcon: Icons.fact_check, route: '/parent/attendance'),
              ShellNavItem(label: 'Messages', icon: Icons.mail_outline, selectedIcon: Icons.mail, route: '/parent/messages'),
              ShellNavItem(label: 'Contact', icon: Icons.contact_phone_outlined, selectedIcon: Icons.contact_phone, route: '/parent/contact'),
            ],
          ),
        ],
      ),
      extraModuleAccess,
    );
  }

  final roleHub = _dedicatedRoleHub(roles);
  if (roleHub != null) {
    return mergeExtraModuleAccess(roleHub, extraModuleAccess);
  }

  return mergeExtraModuleAccess(
    buildShellNavigationFromSisEntries(sisEntriesForRoles(roles)),
    extraModuleAccess,
  );
}

ShellNavigation? _dedicatedRoleHub(Set<UserRole> roles) {
  final hub = primaryDedicatedRoleHub(roles);
  if (hub == null) return null;

  final sectionItems = [
    for (final link in dedicatedRoleNavLinks(hub.role))
      ShellNavItem(
        label: link.label,
        icon: link.icon,
        selectedIcon: link.icon,
        route: link.route,
      ),
  ];

  if (hub.role == UserRole.academicMaster) {
    return ShellNavigation(
      primary: const [
        ShellNavItem(
          label: 'Dashboard',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard,
          route: '/academic-master',
        ),
        ShellNavItem(
          label: 'All modules',
          icon: Icons.apps_outlined,
          selectedIcon: Icons.apps,
          route: '/academics',
        ),
        ShellNavItem(label: 'More', icon: Icons.more_horiz_outlined, selectedIcon: Icons.more_horiz, route: '__more__'),
      ],
      sections: [
        ShellNavSection(label: hub.sectionLabel, items: sectionItems),
      ],
    );
  }

  if (hub.role == UserRole.disciplineOfficer) {
    return ShellNavigation(
      primary: const [
        ShellNavItem(
          label: 'Dashboard',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard,
          route: '/discipline-officer/dashboard',
        ),
        ShellNavItem(
          label: 'All modules',
          icon: Icons.apps_outlined,
          selectedIcon: Icons.apps,
          route: '/discipline-officer/modules',
        ),
        ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
      ],
      sections: [
        ShellNavSection(label: hub.sectionLabel, items: sectionItems),
      ],
    );
  }

  if (hub.role == UserRole.classTeacher) {
    return ShellNavigation(
      primary: const [
        ShellNavItem(
          label: 'Dashboard',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard,
          route: '/class-teacher/dashboard',
        ),
        ShellNavItem(
          label: 'All modules',
          icon: Icons.apps_outlined,
          selectedIcon: Icons.apps,
          route: '/class-teacher/modules',
        ),
        ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
      ],
      sections: [
        ShellNavSection(label: hub.sectionLabel, items: sectionItems),
      ],
    );
  }

  if (hub.role == UserRole.subjectTeacher) {
    return ShellNavigation(
      primary: const [
        ShellNavItem(
          label: 'Dashboard',
          icon: Icons.space_dashboard_outlined,
          selectedIcon: Icons.space_dashboard,
          route: '/subject-teacher/dashboard',
        ),
        ShellNavItem(
          label: 'All modules',
          icon: Icons.apps_outlined,
          selectedIcon: Icons.apps,
          route: '/subject-teacher/modules',
        ),
        ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
      ],
      sections: [
        ShellNavSection(label: hub.sectionLabel, items: sectionItems),
      ],
    );
  }

  return ShellNavigation(
    primary: [
      ShellNavItem(
        label: hub.label,
        icon: hub.icon,
        selectedIcon: hub.icon,
        route: hub.route,
      ),
      const ShellNavItem(
        label: 'Home',
        icon: Icons.space_dashboard_outlined,
        selectedIcon: Icons.space_dashboard,
        route: '/dashboard',
      ),
      const ShellNavItem(label: 'More', icon: Icons.apps_outlined, selectedIcon: Icons.apps, route: '__more__'),
    ],
    sections: [
      ShellNavSection(label: hub.sectionLabel, items: sectionItems),
    ],
  );
}

ShellNavigation shellNavigationForSession(AuthSession session) {
  return shellNavigationForRoles(
    session.roles,
    extraModuleAccess: extraModuleAccessForRoles(session.roles, session.extraModuleAccess),
  );
}

List<String> extraModuleAccessForRoles(Set<UserRole> roles, List<String> modules) {
  if (!_isHrOfficerOnly(roles)) return modules;
  const blocked = {'students', 'parents', 'finance'};
  return modules.where((m) => !blocked.contains(m)).toList();
}

int shellSelectedIndex(ShellNavigation nav, String path) {
  var effectivePath = path;
  if (path == '/dashboard' && nav.primary.any((item) => item.route == '/academic-master')) {
    effectivePath = '/academic-master';
  }
  if (nav.primary.any((item) => item.route == '/hr/dashboard') &&
      (path == '/hr' || path == '/hr/dashboard' || path == '/hr/modules')) {
    effectivePath = '/hr/dashboard';
  }
  if (nav.primary.any((item) => item.route == '/discipline-officer/dashboard')) {
    if (path == '/discipline-officer' || path == '/discipline-officer/dashboard') {
      effectivePath = '/discipline-officer/dashboard';
    } else if (path.startsWith('/discipline-officer/')) {
      effectivePath = '/discipline-officer/modules';
    }
  }
  if (nav.primary.any((item) => item.route == '/class-teacher/dashboard')) {
    if (path == '/class-teacher' || path == '/class-teacher/dashboard') {
      effectivePath = '/class-teacher/dashboard';
    } else if (path.startsWith('/class-teacher/')) {
      effectivePath = '/class-teacher/modules';
    }
  }
  if (nav.primary.any((item) => item.route == '/subject-teacher/dashboard')) {
    if (path == '/subject-teacher' || path == '/subject-teacher/dashboard') {
      effectivePath = '/subject-teacher/dashboard';
    } else if (path.startsWith('/subject-teacher/')) {
      effectivePath = '/subject-teacher/modules';
    }
  }
  for (var i = 0; i < nav.primary.length; i++) {
    final route = nav.primary[i].route;
    if (route == '__more__') continue;
    if (effectivePath == route || effectivePath.startsWith('$route/')) return i;
  }
  return nav.primary.indexWhere((item) => item.route == '__more__');
}
