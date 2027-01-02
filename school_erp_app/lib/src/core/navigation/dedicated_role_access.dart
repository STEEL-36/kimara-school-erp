import 'package:flutter/material.dart' show IconData, Icons;
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/auth/role_aliases.dart';
import 'package:school_erp_app/src/features/academics/config/academic_master_modules.dart';
import 'package:school_erp_app/src/features/academics/config/academic_staff_modules.dart';
import 'package:school_erp_app/src/features/boarding_guardian/config/boarding_guardian_modules.dart';
import 'package:school_erp_app/src/features/class_teacher/config/class_teacher_modules.dart';
import 'package:school_erp_app/src/features/discipline_officer/config/discipline_officer_modules.dart';
import 'package:school_erp_app/src/features/driver/config/driver_modules.dart';
import 'package:school_erp_app/src/features/finance/config/finance_modules.dart';
import 'package:school_erp_app/src/features/head_boarding/config/head_boarding_modules.dart';
import 'package:school_erp_app/src/features/head_chef/config/head_chef_modules.dart';
import 'package:school_erp_app/src/features/head_driver/config/head_driver_modules.dart';
import 'package:school_erp_app/src/features/head_security/config/head_security_modules.dart';
import 'package:school_erp_app/src/features/headmaster/config/headmaster_modules.dart';
import 'package:school_erp_app/src/features/parent/config/parent_modules.dart';
import 'package:school_erp_app/src/features/printing_officer/config/printing_officer_modules.dart';
import 'package:school_erp_app/src/features/school_director/config/school_director_modules.dart';
import 'package:school_erp_app/src/features/school_doctor/config/school_doctor_modules.dart';
import 'package:school_erp_app/src/features/school_nurse/config/school_nurse_modules.dart';
import 'package:school_erp_app/src/features/school_secretary/config/school_secretary_modules.dart';
import 'package:school_erp_app/src/features/security_guard/config/security_guard_modules.dart';
import 'package:school_erp_app/src/features/subject_teacher/config/subject_teacher_modules.dart';

/// Platform / school admin roles see the full module catalog.
bool hasElevatedSchoolAccess(Set<UserRole> roles) =>
    roles.contains(UserRole.superAdmin) || roles.contains(UserRole.administration);

/// Priority matches [DashboardPage] — first dedicated role wins when user has several.
const dedicatedStaffRolePriority = [
  UserRole.parent,
  UserRole.student,
  UserRole.librarian,
  UserRole.storekeeper,
  UserRole.institutionDirector,
  UserRole.academicMaster,
  UserRole.academicMasterLower,
  UserRole.academicMasterSecondary,
  UserRole.classTeacher,
  UserRole.subjectTeacher,
  UserRole.headDriver,
  UserRole.driver,
  UserRole.headBoarding,
  UserRole.boardingGuardian,
  UserRole.disciplineOfficer,
  UserRole.headChef,
  UserRole.kitchenStaff,
  UserRole.schoolDoctor,
  UserRole.schoolNurse,
  UserRole.healthOfficer,
  UserRole.headSecurity,
  UserRole.securityGuard,
  UserRole.securityOfficer,
  UserRole.schoolSecretary,
  UserRole.headmaster,
  UserRole.headmasterLower,
  UserRole.headmasterSecondary,
  UserRole.schoolDirector,
  UserRole.printingOfficer,
  UserRole.chiefAccountant,
  UserRole.procurementAccountant,
  UserRole.cashier,
  UserRole.accountsStaff,
  UserRole.hrStaff,
  UserRole.academicStaff,
  UserRole.teacher,
  UserRole.teacherLower,
  UserRole.teacherSecondary,
];

UserRole? primaryDedicatedStaffRole(Set<UserRole> roles) {
  if (hasElevatedSchoolAccess(roles)) return null;

  for (final role in dedicatedStaffRolePriority) {
    if (roles.contains(role)) return role;
    if (roles.any((r) => canonicalDedicatedRole(r) == role)) return role;
  }
  return null;
}

class DedicatedRoleHub {
  const DedicatedRoleHub({
    required this.role,
    required this.label,
    required this.route,
    required this.icon,
    required this.sectionLabel,
  });

  final UserRole role;
  final String label;
  final String route;
  final IconData icon;
  final String sectionLabel;
}

const _hubByRole = {
  UserRole.headmaster: DedicatedRoleHub(
    role: UserRole.headmaster,
    label: 'Headmaster',
    route: '/headmaster',
    icon: Icons.admin_panel_settings_outlined,
    sectionLabel: 'Leadership',
  ),
  UserRole.headmasterLower: DedicatedRoleHub(
    role: UserRole.headmasterLower,
    label: 'Headmaster (Lower)',
    route: '/headmaster',
    icon: Icons.admin_panel_settings_outlined,
    sectionLabel: 'Lower leadership',
  ),
  UserRole.headmasterSecondary: DedicatedRoleHub(
    role: UserRole.headmasterSecondary,
    label: 'Headmaster (Secondary)',
    route: '/headmaster',
    icon: Icons.admin_panel_settings_outlined,
    sectionLabel: 'Secondary leadership',
  ),
  UserRole.institutionDirector: DedicatedRoleHub(
    role: UserRole.institutionDirector,
    label: 'Institution',
    route: '/institution-director',
    icon: Icons.corporate_fare_outlined,
    sectionLabel: 'Institution',
  ),
  UserRole.schoolDirector: DedicatedRoleHub(
    role: UserRole.schoolDirector,
    label: 'Executive',
    route: '/school-director',
    icon: Icons.corporate_fare_outlined,
    sectionLabel: 'Executive',
  ),
  UserRole.classTeacher: DedicatedRoleHub(
    role: UserRole.classTeacher,
    label: 'Dashboard',
    route: '/class-teacher/dashboard',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Class teacher',
  ),
  UserRole.subjectTeacher: DedicatedRoleHub(
    role: UserRole.subjectTeacher,
    label: 'Dashboard',
    route: '/subject-teacher/dashboard',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Subject teacher',
  ),
  UserRole.academicMaster: DedicatedRoleHub(
    role: UserRole.academicMaster,
    label: 'Dashboard',
    route: '/academic-master',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Academic master',
  ),
  UserRole.academicMasterLower: DedicatedRoleHub(
    role: UserRole.academicMasterLower,
    label: 'Dashboard (Lower)',
    route: '/academic-master',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Lower academics',
  ),
  UserRole.academicMasterSecondary: DedicatedRoleHub(
    role: UserRole.academicMasterSecondary,
    label: 'Dashboard (Secondary)',
    route: '/academic-master',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Secondary academics',
  ),
  UserRole.headDriver: DedicatedRoleHub(
    role: UserRole.headDriver,
    label: 'Transport',
    route: '/head-driver',
    icon: Icons.directions_bus_outlined,
    sectionLabel: 'Transport',
  ),
  UserRole.driver: DedicatedRoleHub(
    role: UserRole.driver,
    label: 'Trips',
    route: '/driver',
    icon: Icons.local_taxi_outlined,
    sectionLabel: 'Driver',
  ),
  UserRole.headBoarding: DedicatedRoleHub(
    role: UserRole.headBoarding,
    label: 'Boarding',
    route: '/head-boarding',
    icon: Icons.night_shelter_outlined,
    sectionLabel: 'Boarding',
  ),
  UserRole.boardingGuardian: DedicatedRoleHub(
    role: UserRole.boardingGuardian,
    label: 'Hostel',
    route: '/boarding-guardian',
    icon: Icons.bed_outlined,
    sectionLabel: 'Matron / patron',
  ),
  UserRole.disciplineOfficer: DedicatedRoleHub(
    role: UserRole.disciplineOfficer,
    label: 'Dashboard',
    route: '/discipline-officer/dashboard',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Discipline',
  ),
  UserRole.headChef: DedicatedRoleHub(
    role: UserRole.headChef,
    label: 'Kitchen',
    route: '/head-chef',
    icon: Icons.restaurant_outlined,
    sectionLabel: 'Kitchen',
  ),
  UserRole.schoolDoctor: DedicatedRoleHub(
    role: UserRole.schoolDoctor,
    label: 'Clinic',
    route: '/school-doctor',
    icon: Icons.medical_services_outlined,
    sectionLabel: 'School doctor',
  ),
  UserRole.schoolNurse: DedicatedRoleHub(
    role: UserRole.schoolNurse,
    label: 'Nurse',
    route: '/school-nurse',
    icon: Icons.healing_outlined,
    sectionLabel: 'School nurse',
  ),
  UserRole.headSecurity: DedicatedRoleHub(
    role: UserRole.headSecurity,
    label: 'Security',
    route: '/head-security',
    icon: Icons.shield_outlined,
    sectionLabel: 'Security',
  ),
  UserRole.securityGuard: DedicatedRoleHub(
    role: UserRole.securityGuard,
    label: 'Duty',
    route: '/security-guard',
    icon: Icons.security_outlined,
    sectionLabel: 'Security guard',
  ),
  UserRole.schoolSecretary: DedicatedRoleHub(
    role: UserRole.schoolSecretary,
    label: 'Office',
    route: '/school-secretary',
    icon: Icons.description_outlined,
    sectionLabel: 'Secretary',
  ),
  UserRole.printingOfficer: DedicatedRoleHub(
    role: UserRole.printingOfficer,
    label: 'Print',
    route: '/printing-officer',
    icon: Icons.print_outlined,
    sectionLabel: 'Printing',
  ),
  UserRole.accountsStaff: DedicatedRoleHub(
    role: UserRole.accountsStaff,
    label: 'Finance',
    route: '/finance',
    icon: Icons.account_balance_outlined,
    sectionLabel: 'Accounts',
  ),
  UserRole.cashier: DedicatedRoleHub(
    role: UserRole.cashier,
    label: 'Cashier Desk',
    route: '/finance/operations',
    icon: Icons.point_of_sale_outlined,
    sectionLabel: 'Fee Collection & Cash',
  ),
  UserRole.procurementAccountant: DedicatedRoleHub(
    role: UserRole.procurementAccountant,
    label: 'Procurement',
    route: '/finance/operations',
    icon: Icons.shopping_cart_outlined,
    sectionLabel: 'Purchasing & Payables',
  ),
  UserRole.chiefAccountant: DedicatedRoleHub(
    role: UserRole.chiefAccountant,
    label: 'Chief Accountant',
    route: '/finance/operations',
    icon: Icons.account_balance_outlined,
    sectionLabel: 'Approvals & Accounting',
  ),
  UserRole.parent: DedicatedRoleHub(
    role: UserRole.parent,
    label: 'Home',
    route: '/parent',
    icon: Icons.home_outlined,
    sectionLabel: 'Parent portal',
  ),
  UserRole.student: DedicatedRoleHub(
    role: UserRole.student,
    label: 'Student Hub',
    route: '/student',
    icon: Icons.school_outlined,
    sectionLabel: 'Student portal',
  ),
  UserRole.librarian: DedicatedRoleHub(
    role: UserRole.librarian,
    label: 'Library',
    route: '/librarian',
    icon: Icons.local_library_outlined,
    sectionLabel: 'Library',
  ),
  UserRole.storekeeper: DedicatedRoleHub(
    role: UserRole.storekeeper,
    label: 'Store & Fixes',
    route: '/storekeeper',
    icon: Icons.inventory_2_outlined,
    sectionLabel: 'Central store',
  ),
  UserRole.hrStaff: DedicatedRoleHub(
    role: UserRole.hrStaff,
    label: 'Dashboard',
    route: '/hr/dashboard',
    icon: Icons.space_dashboard_outlined,
    sectionLabel: 'Human resources',
  ),
};

DedicatedRoleHub? dedicatedRoleHub(UserRole role) =>
    _hubByRole[role] ?? _hubByRole[canonicalDedicatedRole(role)];

DedicatedRoleHub? primaryDedicatedRoleHub(Set<UserRole> roles) {
  final role = primaryDedicatedStaffRole(roles);
  if (role == null) return null;
  return dedicatedRoleHub(role);
}

class DedicatedRoleNavLink {
  const DedicatedRoleNavLink({required this.label, required this.route, required this.icon});
  final String label;
  final String route;
  final IconData icon;
}

bool matchesDedicatedRoute(String path, Iterable<String> routes) {
  for (final route in routes) {
    if (path == route || path.startsWith('$route/')) return true;
  }
  return false;
}

Set<String> _routes(String hub, Iterable<String> moduleRoutes) => {
      '/dashboard',
      hub,
      ...moduleRoutes,
    };

Set<String> allowedRoutesForDedicatedRole(UserRole role) {
  final canonical = canonicalDedicatedRole(role);
  switch (canonical) {
    case UserRole.hrStaff:
      return {'/dashboard', '/hr'};
    case UserRole.parent:
      return {
        ..._routes('/parent', ParentModules.all.map((m) => m.route)),
        '/finance/receipt',
        '/finance/invoices',
      };
    case UserRole.student:
      return {'/dashboard', '/student'};
    case UserRole.librarian:
      return {'/dashboard', '/librarian', '/enterprise-suite', '/enterprise-hub'};
    case UserRole.storekeeper:
      return {'/dashboard', '/storekeeper', '/enterprise-hub', '/enterprise-suite'};
    case UserRole.academicMasterLower:
    case UserRole.academicMasterSecondary:
    case UserRole.academicMaster:
      return {
        '/dashboard',
        '/academic-master',
        '/academics',
        ...AcademicMasterModules.all.map((m) => m.route),
      };
    case UserRole.classTeacher:
      return {
        '/dashboard',
        '/class-teacher',
        '/class-teacher/dashboard',
        '/class-teacher/modules',
        ...ClassTeacherModules.all.map((m) => m.route),
      };
    case UserRole.subjectTeacher:
      return {
        '/dashboard',
        '/subject-teacher',
        '/subject-teacher/dashboard',
        '/subject-teacher/modules',
        ...SubjectTeacherModules.all.map((m) => m.route),
      };
    case UserRole.headDriver:
      return _routes('/head-driver', HeadDriverModules.all.map((m) => m.route));
    case UserRole.driver:
      return _routes('/driver', DriverModules.all.map((m) => m.route));
    case UserRole.headBoarding:
      return _routes('/head-boarding', HeadBoardingModules.all.map((m) => m.route));
    case UserRole.boardingGuardian:
      return _routes('/boarding-guardian', BoardingGuardianModules.all.map((m) => m.route));
    case UserRole.disciplineOfficer:
      return {
        '/dashboard',
        '/discipline-officer',
        '/discipline-officer/dashboard',
        '/discipline-officer/modules',
        ...DisciplineOfficerModules.all.map((m) => m.route),
      };
    case UserRole.headChef:
      return _routes('/head-chef', HeadChefModules.all.map((m) => m.route));
    case UserRole.kitchenStaff:
      return {'/dashboard', '/kitchen'};
    case UserRole.schoolDoctor:
      return _routes('/school-doctor', SchoolDoctorModules.all.map((m) => m.route));
    case UserRole.schoolNurse:
      return _routes('/school-nurse', SchoolNurseModules.all.map((m) => m.route));
    case UserRole.healthOfficer:
      return {'/dashboard', '/health', '/school-doctor', '/school-nurse'};
    case UserRole.headSecurity:
      return _routes('/head-security', HeadSecurityModules.all.map((m) => m.route));
    case UserRole.securityGuard:
      return _routes('/security-guard', SecurityGuardModules.all.map((m) => m.route));
    case UserRole.securityOfficer:
      return {'/dashboard', '/security', '/head-security', '/security-guard'};
    case UserRole.schoolSecretary:
      return _routes('/school-secretary', SchoolSecretaryModules.all.map((m) => m.route));
    case UserRole.headmasterLower:
    case UserRole.headmasterSecondary:
    case UserRole.headmaster:
      return _routes('/headmaster', HeadmasterModules.all.map((m) => m.route));
    case UserRole.institutionDirector:
    case UserRole.schoolDirector:
      return {
        ..._routes('/school-director', SchoolDirectorModules.all.map((m) => m.route)),
        '/institution-director',
      };
    case UserRole.printingOfficer:
      return _routes('/printing-officer', PrintingOfficerModules.all.map((m) => m.route));
    case UserRole.accountsStaff:
      return {
        ..._routes('/finance', FinanceModules.all.map((m) => m.route)),
        '/finance/operations',
      };
    case UserRole.cashier:
      return {
        '/dashboard',
        '/finance/operations',
        '/finance/invoices',
        '/finance/payments',
        '/finance/receipt',
      };
    case UserRole.procurementAccountant:
      return {
        '/dashboard',
        '/finance/operations',
        '/enterprise-suite',
        '/enterprise-hub',
      };
    case UserRole.chiefAccountant:
      return {
        ..._routes('/finance', FinanceModules.all.map((m) => m.route)),
        '/finance/operations',
        '/hr/payroll',
        '/hr/dashboard',
        '/enterprise-suite',
        '/enterprise-hub',
      };
    case UserRole.academicStaff:
      return {
        '/dashboard',
        '/academics',
        ...AcademicStaffModules.all.map((m) => m.route),
      };
    case UserRole.teacherLower:
    case UserRole.teacherSecondary:
    case UserRole.teacher:
      return {'/dashboard', '/academics'};
    case UserRole.administration:
    case UserRole.superAdmin:
      return {};
  }
}

bool dedicatedRoleAllowsPath(UserRole role, String path) {
  if (path == '/change-password') return true;
  if (role != UserRole.parent &&
      role != UserRole.student &&
      (path == '/discipline/report' ||
          path.startsWith('/discipline/report?') ||
          path == '/store/request-materials' ||
          path.startsWith('/store/request-materials?'))) {
    return true;
  }
  final allowed = allowedRoutesForDedicatedRole(role);
  if (allowed.isEmpty) return false;
  return matchesDedicatedRoute(path, allowed);
}

List<DedicatedRoleNavLink> dedicatedRoleNavLinks(UserRole role) {
  final hub = dedicatedRoleHub(role);
  if (hub == null) return const [];

  if (role == UserRole.academicMaster ||
      role == UserRole.academicMasterLower ||
      role == UserRole.academicMasterSecondary) {
    return [
      const DedicatedRoleNavLink(
        label: 'Dashboard',
        route: '/academic-master',
        icon: Icons.space_dashboard_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'All modules',
        route: '/academics',
        icon: Icons.apps_outlined,
      ),
      for (final m in AcademicMasterModules.all)
        DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon),
      const DedicatedRoleNavLink(
        label: 'Report Student Case',
        route: '/discipline/report',
        icon: Icons.report_problem_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    ];
  }

  if (role == UserRole.disciplineOfficer) {
    return [
      const DedicatedRoleNavLink(
        label: 'Dashboard',
        route: '/discipline-officer/dashboard',
        icon: Icons.space_dashboard_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'All modules',
        route: '/discipline-officer/modules',
        icon: Icons.apps_outlined,
      ),
      for (final m in DisciplineOfficerModules.all)
        DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon),
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    ];
  }

  if (role == UserRole.classTeacher) {
    return [
      const DedicatedRoleNavLink(
        label: 'Dashboard',
        route: '/class-teacher/dashboard',
        icon: Icons.space_dashboard_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'All modules',
        route: '/class-teacher/modules',
        icon: Icons.apps_outlined,
      ),
      for (final m in ClassTeacherModules.all)
        DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon),
      const DedicatedRoleNavLink(
        label: 'Report Student Case',
        route: '/discipline/report',
        icon: Icons.report_problem_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    ];
  }

  if (role == UserRole.subjectTeacher) {
    return [
      const DedicatedRoleNavLink(
        label: 'Dashboard',
        route: '/subject-teacher/dashboard',
        icon: Icons.space_dashboard_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'All modules',
        route: '/subject-teacher/modules',
        icon: Icons.apps_outlined,
      ),
      for (final m in SubjectTeacherModules.all)
        DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon),
      const DedicatedRoleNavLink(
        label: 'Report Student Case',
        route: '/discipline/report',
        icon: Icons.report_problem_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    ];
  }

  if (role == UserRole.academicStaff) {
    return [
      const DedicatedRoleNavLink(
        label: 'Academics',
        route: '/academics',
        icon: Icons.school_outlined,
      ),
      for (final m in AcademicStaffModules.all)
        DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon),
      const DedicatedRoleNavLink(
        label: 'Report Student Case',
        route: '/discipline/report',
        icon: Icons.report_problem_outlined,
      ),
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    ];
  }

  final links = <DedicatedRoleNavLink>[
    DedicatedRoleNavLink(label: hub.label, route: hub.route, icon: hub.icon),
  ];

  void addModuleLinks(Iterable<({String title, String route, IconData icon})> modules) {
    for (final m in modules) {
      links.add(DedicatedRoleNavLink(label: m.title, route: m.route, icon: m.icon));
    }
  }

  switch (role) {
    case UserRole.headDriver:
      addModuleLinks(HeadDriverModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.driver:
      addModuleLinks(DriverModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.headBoarding:
      addModuleLinks(HeadBoardingModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.boardingGuardian:
      addModuleLinks(BoardingGuardianModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.headChef:
      addModuleLinks(HeadChefModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.schoolDoctor:
      addModuleLinks(SchoolDoctorModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.schoolNurse:
      addModuleLinks(SchoolNurseModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.headSecurity:
      addModuleLinks(HeadSecurityModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.securityGuard:
      addModuleLinks(SecurityGuardModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.schoolSecretary:
      addModuleLinks(SchoolSecretaryModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.headmasterLower:
    case UserRole.headmasterSecondary:
    case UserRole.headmaster:
      addModuleLinks(HeadmasterModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
      links.add(const DedicatedRoleNavLink(
        label: 'Support modules',
        route: '/headmaster/modules',
        icon: Icons.support_agent_outlined,
      ));
    case UserRole.institutionDirector:
    case UserRole.schoolDirector:
      addModuleLinks(SchoolDirectorModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.printingOfficer:
      addModuleLinks(PrintingOfficerModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.accountsStaff:
      addModuleLinks(FinanceModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.cashier:
      links.addAll(const [
        DedicatedRoleNavLink(label: 'Cashier Desk', route: '/finance/operations', icon: Icons.point_of_sale_outlined),
        DedicatedRoleNavLink(label: 'Fee Collection', route: '/finance/invoices', icon: Icons.payments_outlined),
        DedicatedRoleNavLink(label: 'Record Payment', route: '/finance/payments', icon: Icons.receipt_long_outlined),
      ]);
    case UserRole.procurementAccountant:
      links.addAll(const [
        DedicatedRoleNavLink(label: 'Procurement Desk', route: '/finance/operations', icon: Icons.shopping_cart_outlined),
        DedicatedRoleNavLink(label: 'Assets & POs', route: '/enterprise-suite', icon: Icons.inventory_2_outlined),
        DedicatedRoleNavLink(label: 'Central Store', route: '/enterprise-hub', icon: Icons.store_outlined),
      ]);
    case UserRole.chiefAccountant:
      links.addAll(const [
        DedicatedRoleNavLink(label: 'Chief Control Desk', route: '/finance/operations', icon: Icons.verified_user_outlined),
        DedicatedRoleNavLink(label: 'Billing & Fees', route: '/finance', icon: Icons.category_outlined),
        DedicatedRoleNavLink(label: 'General Ledger', route: '/finance/journal', icon: Icons.account_balance_outlined),
        DedicatedRoleNavLink(label: 'Statements & AR', route: '/finance/statements', icon: Icons.analytics_outlined),
        DedicatedRoleNavLink(label: 'Payroll & Statutory', route: '/hr/payroll', icon: Icons.payments_outlined),
        DedicatedRoleNavLink(label: 'Financial Reports', route: '/reports', icon: Icons.assessment_outlined),
      ]);
    case UserRole.parent:
      addModuleLinks(ParentModules.all.map((m) => (title: m.title, route: m.route, icon: m.icon)));
    case UserRole.student:
      links.add(const DedicatedRoleNavLink(label: 'My Portal', route: '/student', icon: Icons.school_outlined));
    case UserRole.librarian:
      links.add(const DedicatedRoleNavLink(label: 'Library & LMS', route: '/enterprise-suite', icon: Icons.local_library_outlined));
      links.add(const DedicatedRoleNavLink(label: 'Operations Hub', route: '/enterprise-hub', icon: Icons.hub_outlined));
    case UserRole.storekeeper:
      links.add(const DedicatedRoleNavLink(label: 'Store & Fixes', route: '/enterprise-hub', icon: Icons.inventory_2_outlined));
      links.add(const DedicatedRoleNavLink(label: 'Assets & GL', route: '/enterprise-suite', icon: Icons.account_balance_outlined));
    case UserRole.hrStaff:
      links.addAll(const [
        DedicatedRoleNavLink(label: 'Dashboard', route: '/hr/dashboard', icon: Icons.space_dashboard_outlined),
        DedicatedRoleNavLink(label: 'All modules', route: '/hr/modules', icon: Icons.apps_outlined),
        DedicatedRoleNavLink(label: 'Employees', route: '/hr/employees', icon: Icons.groups_outlined),
        DedicatedRoleNavLink(label: 'Leave', route: '/hr/leave', icon: Icons.event_busy_outlined),
        DedicatedRoleNavLink(label: 'Attendance', route: '/hr/attendance', icon: Icons.fact_check_outlined),
        DedicatedRoleNavLink(label: 'Payroll', route: '/hr/payroll', icon: Icons.payments_outlined),
      ]);
    default:
      break;
  }

  if (role != UserRole.parent && role != UserRole.student) {
    links.add(
      const DedicatedRoleNavLink(
        label: 'Report Student Case',
        route: '/discipline/report',
        icon: Icons.report_problem_outlined,
      ),
    );
    links.add(
      const DedicatedRoleNavLink(
        label: 'Request Materials',
        route: '/store/request-materials',
        icon: Icons.inventory_outlined,
      ),
    );
  }

  return links;
}
