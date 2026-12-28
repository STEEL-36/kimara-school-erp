import 'package:flutter/material.dart';

/// Role workspaces the headmaster can open when operational support is needed.
class HeadmasterSupportModule {
  const HeadmasterSupportModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.roleLabel,
    required this.group,
    this.staffRoleCode,
  });

  final String id;
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final String roleLabel;
  final String group;

  /// When set, headmaster must pick a staff account with this ERP role before entering.
  final String? staffRoleCode;

  bool get requiresStaffAccount => staffRoleCode != null && staffRoleCode!.isNotEmpty;
}

abstract final class HeadmasterSupportModules {
  static const groups = [
    'Academic & teaching',
    'Finance & human resources',
    'Transport & boarding',
    'Health & security',
    'Operations & support',
    'School-wide systems',
  ];

  static const all = <HeadmasterSupportModule>[
    // Academic & teaching
    HeadmasterSupportModule(
      id: 'academic_master',
      title: 'Academic master',
      subtitle: 'Curriculum, exams, marks, promotions, pending admissions',
      icon: Icons.menu_book_outlined,
      route: '/academic-master',
      roleLabel: 'Academic master',
      group: 'Academic & teaching',
      staffRoleCode: 'academicMaster',
    ),
    HeadmasterSupportModule(
      id: 'academics_hub',
      title: 'Academics hub',
      subtitle: 'Classes, timetable, attendance, exams, report cards',
      icon: Icons.school_outlined,
      route: '/academics',
      roleLabel: 'Academic office',
      group: 'Academic & teaching',
    ),
    HeadmasterSupportModule(
      id: 'class_teacher',
      title: 'Class teacher workspace',
      subtitle: 'Class attendance, welfare, discipline, parent contact',
      icon: Icons.class_outlined,
      route: '/class-teacher/dashboard',
      roleLabel: 'Class teacher',
      group: 'Academic & teaching',
      staffRoleCode: 'classTeacher',
    ),
    HeadmasterSupportModule(
      id: 'subject_teacher',
      title: 'Subject teacher workspace',
      subtitle: 'Marks entry, lesson planning, subject attendance',
      icon: Icons.person_outline,
      route: '/subject-teacher/dashboard',
      roleLabel: 'Subject teacher',
      group: 'Academic & teaching',
      staffRoleCode: 'subjectTeacher',
    ),
    HeadmasterSupportModule(
      id: 'students_hub',
      title: 'Students hub',
      subtitle: 'Directory, admission, batch registration, student 360°',
      icon: Icons.groups_outlined,
      route: '/students',
      roleLabel: 'Registry',
      group: 'Academic & teaching',
    ),

    // Finance & HR
    HeadmasterSupportModule(
      id: 'finance',
      title: 'Finance hub',
      subtitle: 'Fee assignment, invoices, payments, categories',
      icon: Icons.payments_outlined,
      route: '/finance',
      roleLabel: 'Accounts staff',
      group: 'Finance & human resources',
      staffRoleCode: 'accountsStaff',
    ),
    HeadmasterSupportModule(
      id: 'hr',
      title: 'Human resources',
      subtitle: 'Employees, payroll, leave, attendance',
      icon: Icons.badge_outlined,
      route: '/hr',
      roleLabel: 'HR staff',
      group: 'Finance & human resources',
      staffRoleCode: 'hrStaff',
    ),

    // Transport & boarding
    HeadmasterSupportModule(
      id: 'head_driver',
      title: 'Head driver / transport',
      subtitle: 'Fleet, routes, drivers, transport admissions',
      icon: Icons.directions_bus_outlined,
      route: '/head-driver',
      roleLabel: 'Head driver',
      group: 'Transport & boarding',
      staffRoleCode: 'headDriver',
    ),
    HeadmasterSupportModule(
      id: 'driver',
      title: 'Driver workspace',
      subtitle: 'Daily trips, inspections, passenger lists',
      icon: Icons.local_taxi_outlined,
      route: '/driver',
      roleLabel: 'Driver',
      group: 'Transport & boarding',
      staffRoleCode: 'driver',
    ),
    HeadmasterSupportModule(
      id: 'transport_hub',
      title: 'Transport hub',
      subtitle: 'Vehicles, routes, operations overview',
      icon: Icons.route_outlined,
      route: '/transport',
      roleLabel: 'Transport',
      group: 'Transport & boarding',
    ),
    HeadmasterSupportModule(
      id: 'head_boarding',
      title: 'Head matron / boarding',
      subtitle: 'Boarding admissions, dormitories, hostel operations',
      icon: Icons.night_shelter_outlined,
      route: '/head-boarding',
      roleLabel: 'Head matron',
      group: 'Transport & boarding',
      staffRoleCode: 'headBoarding',
    ),
    HeadmasterSupportModule(
      id: 'boarding_guardian',
      title: 'Boarding guardian',
      subtitle: 'Bed assignments, roll call, welfare',
      icon: Icons.bed_outlined,
      route: '/boarding-guardian',
      roleLabel: 'Matron / patron',
      group: 'Transport & boarding',
      staffRoleCode: 'boardingGuardian',
    ),
    HeadmasterSupportModule(
      id: 'boarding_hub',
      title: 'Boarding hub',
      subtitle: 'Dormitories, room allocation',
      icon: Icons.hotel_outlined,
      route: '/boarding',
      roleLabel: 'Boarding',
      group: 'Transport & boarding',
    ),

    // Health & security
    HeadmasterSupportModule(
      id: 'school_doctor',
      title: 'School doctor',
      subtitle: 'Clinic, medical leave, referrals, screenings',
      icon: Icons.medical_services_outlined,
      route: '/school-doctor',
      roleLabel: 'School doctor',
      group: 'Health & security',
      staffRoleCode: 'schoolDoctor',
    ),
    HeadmasterSupportModule(
      id: 'school_nurse',
      title: 'School nurse',
      subtitle: 'Clinic visits, sick bay, first aid',
      icon: Icons.healing_outlined,
      route: '/school-nurse',
      roleLabel: 'School nurse',
      group: 'Health & security',
      staffRoleCode: 'schoolNurse',
    ),
    HeadmasterSupportModule(
      id: 'health_hub',
      title: 'Health hub',
      subtitle: 'Medical records and clinic overview',
      icon: Icons.local_hospital_outlined,
      route: '/health',
      roleLabel: 'Health',
      group: 'Health & security',
    ),
    HeadmasterSupportModule(
      id: 'head_security',
      title: 'Head of security',
      subtitle: 'Gate passes, incidents, rosters, emergencies',
      icon: Icons.shield_outlined,
      route: '/head-security',
      roleLabel: 'Head of security',
      group: 'Health & security',
      staffRoleCode: 'headSecurity',
    ),
    HeadmasterSupportModule(
      id: 'security_guard',
      title: 'Security guard',
      subtitle: 'Visitors, student exits, patrols',
      icon: Icons.security_outlined,
      route: '/security-guard',
      roleLabel: 'Security guard',
      group: 'Health & security',
      staffRoleCode: 'securityGuard',
    ),
    HeadmasterSupportModule(
      id: 'security_hub',
      title: 'Security hub',
      subtitle: 'Gate passes and visitor management',
      icon: Icons.admin_panel_settings_outlined,
      route: '/security',
      roleLabel: 'Security',
      group: 'Health & security',
    ),

    // Operations & support
    HeadmasterSupportModule(
      id: 'discipline_officer',
      title: 'Discipline officer',
      subtitle: 'Cases, investigations, warnings, suspensions',
      icon: Icons.gavel_outlined,
      route: '/discipline-officer/dashboard',
      roleLabel: 'Discipline officer',
      group: 'Operations & support',
      staffRoleCode: 'disciplineOfficer',
    ),
    HeadmasterSupportModule(
      id: 'discipline_hub',
      title: 'Discipline hub',
      subtitle: 'Conduct cases overview',
      icon: Icons.rule_outlined,
      route: '/discipline',
      roleLabel: 'Discipline',
      group: 'Operations & support',
    ),
    HeadmasterSupportModule(
      id: 'head_chef',
      title: 'Head chef / kitchen',
      subtitle: 'Meals, inventory, hygiene, kitchen staff',
      icon: Icons.restaurant_outlined,
      route: '/head-chef',
      roleLabel: 'Head chef',
      group: 'Operations & support',
      staffRoleCode: 'headChef',
    ),
    HeadmasterSupportModule(
      id: 'kitchen_hub',
      title: 'Kitchen hub',
      subtitle: 'Meal schedule and inventory',
      icon: Icons.restaurant_menu_outlined,
      route: '/kitchen',
      roleLabel: 'Kitchen',
      group: 'Operations & support',
    ),
    HeadmasterSupportModule(
      id: 'school_secretary',
      title: 'School secretary',
      subtitle: 'Records, correspondence, admissions paperwork',
      icon: Icons.description_outlined,
      route: '/school-secretary',
      roleLabel: 'School secretary',
      group: 'Operations & support',
      staffRoleCode: 'schoolSecretary',
    ),
    HeadmasterSupportModule(
      id: 'printing_officer',
      title: 'Printing officer',
      subtitle: 'Print queue, printers, scanning',
      icon: Icons.print_outlined,
      route: '/printing-officer',
      roleLabel: 'Printing officer',
      group: 'Operations & support',
      staffRoleCode: 'printingOfficer',
    ),

    // School-wide
    HeadmasterSupportModule(
      id: 'school_statistics',
      title: 'School statistics',
      subtitle: 'Enrollment, academics, finance, staff & operations KPIs',
      icon: Icons.analytics_outlined,
      route: '/headmaster/statistics',
      roleLabel: 'Headmaster',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'parents',
      title: 'Parents hub',
      subtitle: 'Guardian directory and family links',
      icon: Icons.family_restroom_outlined,
      route: '/parents',
      roleLabel: 'Parents',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'workflow',
      title: 'Workflow & approvals',
      subtitle: 'Pending requests and approval chains',
      icon: Icons.hub_outlined,
      route: '/workflow',
      roleLabel: 'Workflow',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'systems_guide',
      title: 'Systems & workflows guide',
      subtitle: 'Module map, pipelines, and role responsibilities',
      icon: Icons.account_tree_outlined,
      route: '/workflow/systems',
      roleLabel: 'Reference',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'reports',
      title: 'Reports',
      subtitle: 'School-wide reporting and exports',
      icon: Icons.assessment_outlined,
      route: '/reports',
      roleLabel: 'Reports',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'communication_center',
      title: 'Communication center',
      subtitle: 'Announcements, alerts, and emergencies',
      icon: Icons.campaign_outlined,
      route: '/communication-center',
      roleLabel: 'Communications',
      group: 'School-wide systems',
    ),
    HeadmasterSupportModule(
      id: 'staff_accounts',
      title: 'Staff accounts',
      subtitle: 'System logins, roles, and profile assignment',
      icon: Icons.manage_accounts_outlined,
      route: '/school-admin/staff-accounts',
      roleLabel: 'Administration',
      group: 'School-wide systems',
    ),
  ];

  static List<HeadmasterSupportModule> byGroup(String group) =>
      all.where((m) => m.group == group).toList();

  static HeadmasterSupportModule? findById(String id) {
    for (final module in all) {
      if (module.id == id) return module;
    }
    return null;
  }

  static HeadmasterSupportModule? moduleForRoute(String route) {
    final normalized = route.endsWith('/') && route.length > 1 ? route.substring(0, route.length - 1) : route;
    HeadmasterSupportModule? best;
    for (final module in all) {
      if (!module.requiresStaffAccount) continue;
      final moduleRoute = module.route;
      if (normalized == moduleRoute || normalized.startsWith('$moduleRoute/')) {
        if (best == null || moduleRoute.length > best.route.length) {
          best = module;
        }
      }
    }
    return best;
  }
}
