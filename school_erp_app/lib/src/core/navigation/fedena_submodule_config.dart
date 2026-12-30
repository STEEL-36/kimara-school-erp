import 'package:flutter/material.dart' show IconData, Icons;

/// Fedena-style sub-menu entry inside a main module (Finance, Academics, etc.).
class FedenaSubmodule {
  const FedenaSubmodule({
    required this.label,
    required this.icon,
    required this.route,
    this.subtitle,
  });

  final String label;
  final IconData icon;
  final String route;
  final String? subtitle;
}

class FedenaSubmoduleArea {
  const FedenaSubmoduleArea({
    required this.title,
    required this.subtitle,
    required this.baseRoute,
    required this.submodules,
  });

  final String title;
  final String subtitle;
  final String baseRoute;
  final List<FedenaSubmodule> submodules;
}

abstract final class FedenaSubmoduleAreas {
  static const finance = FedenaSubmoduleArea(
    title: 'Finance',
    subtitle: 'Fees, invoices, collections, and receipts',
    baseRoute: '/finance',
    submodules: [
      FedenaSubmodule(
        label: 'Accounting control center',
        icon: Icons.verified_user_outlined,
        route: '/finance/operations',
        subtitle: 'Cashier, procurement, vouchers, petty cash & reconciliations',
      ),
      FedenaSubmodule(
        label: 'Pending fee assignment',
        icon: Icons.how_to_reg_outlined,
        route: '/finance/pending-admissions',
        subtitle: 'Accept students & assign installments',
      ),
      FedenaSubmodule(
        label: 'Fee collection',
        icon: Icons.payments_outlined,
        route: '/finance/invoices',
        subtitle: 'Invoices and outstanding balances',
      ),
      FedenaSubmodule(
        label: 'Record payment',
        icon: Icons.point_of_sale_outlined,
        route: '/finance/payments',
        subtitle: 'Cash, bank transfer, or cheque',
      ),
      FedenaSubmodule(
        label: 'Fee categories',
        icon: Icons.category_outlined,
        route: '/finance/categories',
        subtitle: 'Tuition, transport, boarding fees',
      ),
      FedenaSubmodule(
        label: 'Scholarships & waivers',
        icon: Icons.school_outlined,
        route: '/finance/scholarships',
        subtitle: 'Discounts applied during billing',
      ),
      FedenaSubmodule(
        label: 'Billing runs',
        icon: Icons.receipt_long_outlined,
        route: '/finance/billing-runs',
        subtitle: 'Generate term invoices',
      ),
      FedenaSubmodule(
        label: 'General ledger',
        icon: Icons.account_balance_outlined,
        route: '/finance/journal',
        subtitle: 'Posted journal entries',
      ),
      FedenaSubmodule(
        label: 'Chart of accounts',
        icon: Icons.list_alt_outlined,
        route: '/finance/chart-of-accounts',
        subtitle: 'Ledger account codes',
      ),
      FedenaSubmodule(
        label: 'Fee reports',
        icon: Icons.assessment_outlined,
        route: '/reports',
        subtitle: 'Collection and defaulter reports',
      ),
    ],
  );

  static const academics = FedenaSubmoduleArea(
    title: 'Academics',
    subtitle: 'Classes, subjects, timetable, attendance, and exams',
    baseRoute: '/academics',
    submodules: [
      FedenaSubmodule(
        label: 'Pending admissions',
        icon: Icons.how_to_reg_outlined,
        route: '/academics/pending-admissions',
        subtitle: 'Accept students and assign class & stream',
      ),
      FedenaSubmodule(
        label: 'Student academic management',
        icon: Icons.school_outlined,
        route: '/academics/students',
        subtitle: 'Profiles, placement, transfers, report cards',
      ),
      FedenaSubmodule(
        label: 'Academic year & terms',
        icon: Icons.calendar_month_outlined,
        route: '/academics/academic-year',
        subtitle: 'Years, terms, open/close/lock',
      ),
      FedenaSubmodule(
        label: 'Classes',
        icon: Icons.class_outlined,
        route: '/academics/classes',
        subtitle: 'Sections and class teachers',
      ),
      FedenaSubmodule(
        label: 'Curriculum & subjects',
        icon: Icons.auto_stories_outlined,
        route: '/academics/curriculum',
        subtitle: 'Subjects, categories, compulsory/elective',
      ),
      FedenaSubmodule(
        label: 'Subjects catalog',
        icon: Icons.subject_outlined,
        route: '/academics/subjects',
        subtitle: 'Subject centre and allocations',
      ),
      FedenaSubmodule(
        label: 'Teacher allocation',
        icon: Icons.person_search_outlined,
        route: '/academics/teachers',
        subtitle: 'Subject-class assignment & syllabus',
      ),
      FedenaSubmodule(
        label: 'Timetable builder',
        icon: Icons.schedule_outlined,
        route: '/academics/timetable-builder',
        subtitle: 'Class, teacher & room timetables',
      ),
      FedenaSubmodule(
        label: 'Timetable catalog',
        icon: Icons.view_timeline_outlined,
        route: '/academics/timetable',
        subtitle: 'Published period schedules',
      ),
      FedenaSubmodule(
        label: 'Examination management',
        icon: Icons.quiz_outlined,
        route: '/academics/examinations',
        subtitle: 'Setup, scheduling, invigilation',
      ),
      FedenaSubmodule(
        label: 'Exams catalog',
        icon: Icons.assignment_outlined,
        route: '/academics/exams',
        subtitle: 'Scheduled examinations list',
      ),
      FedenaSubmodule(
        label: 'Marks & approval',
        icon: Icons.fact_check_outlined,
        route: '/academics/marks',
        subtitle: 'Teacher → HOD → Academic Master',
      ),
      FedenaSubmodule(
        label: 'Grading schemes',
        icon: Icons.grade_outlined,
        route: '/academics/grading',
        subtitle: 'A–F scales, national schemes',
      ),
      FedenaSubmodule(
        label: 'Result processing',
        icon: Icons.leaderboard_outlined,
        route: '/academics/results',
        subtitle: 'Rankings, GPA, divisions',
      ),
      FedenaSubmodule(
        label: 'Report cards',
        icon: Icons.description_outlined,
        route: '/academics/report-cards',
        subtitle: 'Generate & publish PDF/Excel',
      ),
      FedenaSubmodule(
        label: 'Promotion management',
        icon: Icons.trending_up_outlined,
        route: '/academics/promotions',
        subtitle: 'Automatic & manual promotion rules',
      ),
      FedenaSubmodule(
        label: 'Alumni & graduates',
        icon: Icons.school_outlined,
        route: '/academics/alumni',
        subtitle: 'Graduated students and academic history',
      ),
      FedenaSubmodule(
        label: 'Attendance register',
        icon: Icons.event_available_outlined,
        route: '/academics/attendance/register',
        subtitle: 'Daily roll call — mark P / A / L',
      ),
      FedenaSubmodule(
        label: 'Attendance report',
        icon: Icons.summarize_outlined,
        route: '/academics/attendance',
        subtitle: 'Class-wise attendance summary',
      ),
      FedenaSubmodule(
        label: 'Academic analytics',
        icon: Icons.insights_outlined,
        route: '/academics/analytics',
        subtitle: 'Performance dashboards',
      ),
      FedenaSubmodule(
        label: 'Academic communications',
        icon: Icons.campaign_outlined,
        route: '/academics/communications',
        subtitle: 'SMS, email, app, parent portal',
      ),
    ],
  );

  static const students = FedenaSubmoduleArea(
    title: 'Students',
    subtitle: 'Admissions, directory, and student records',
    baseRoute: '/students',
    submodules: [
      FedenaSubmodule(
        label: 'Student directory',
        icon: Icons.groups_outlined,
        route: '/students/directory',
        subtitle: 'Search and open student 360°',
      ),
      FedenaSubmodule(
        label: 'Admission',
        icon: Icons.person_add_alt_1_outlined,
        route: '/students/admit',
        subtitle: 'New student registration',
      ),
      FedenaSubmodule(
        label: 'Batch registration',
        icon: Icons.upload_file_outlined,
        route: '/students/batch',
        subtitle: 'Excel template upload for bulk admission',
      ),
      FedenaSubmodule(
        label: 'Student reports',
        icon: Icons.description_outlined,
        route: '/reports',
        subtitle: 'Roster and export',
      ),
    ],
  );

  static const systemOwner = FedenaSubmoduleArea(
    title: 'Platform administration',
    subtitle: 'Kimara administers all schools — create, configure, and control each institution',
    baseRoute: '/system-owner',
    submodules: [
      FedenaSubmodule(
        label: 'Schools',
        icon: Icons.domain_outlined,
        route: '/system-owner/schools',
        subtitle: 'Create schools and open each school control panel',
      ),
      FedenaSubmodule(
        label: 'Platform analytics',
        icon: Icons.analytics_outlined,
        route: '/system-owner/analytics',
        subtitle: 'Multi-school KPIs and breakdown',
      ),
      FedenaSubmodule(
        label: 'Platform dashboard',
        icon: Icons.admin_panel_settings_outlined,
        route: '/system-owner/dashboard',
        subtitle: 'System-wide health and oversight',
      ),
    ],
  );

  static const boarding = FedenaSubmoduleArea(
    title: 'Boarding',
    subtitle: 'Hostels, rooms, and allocations',
    baseRoute: '/boarding',
    submodules: [
      FedenaSubmodule(
        label: 'Pending admissions (head matron)',
        icon: Icons.how_to_reg_outlined,
        route: '/boarding/pending-admissions',
        subtitle: 'Accept boarding students and assign dormitory',
      ),
      FedenaSubmodule(
        label: 'Pending bed assignments',
        icon: Icons.bed_outlined,
        route: '/boarding-guardian/pending-admissions',
        subtitle: 'Dormitory matron assigns room and bed',
      ),
      FedenaSubmodule(
        label: 'Dormitories',
        icon: Icons.night_shelter_outlined,
        route: '/boarding/dormitories',
        subtitle: 'Capacity and occupancy',
      ),
      FedenaSubmodule(
        label: 'Room allocation',
        icon: Icons.bed_outlined,
        route: '/boarding/allocations',
        subtitle: 'Assign beds to students',
      ),
    ],
  );

  static const health = FedenaSubmoduleArea(
    title: 'Health',
    subtitle: 'Clinic and medical records',
    baseRoute: '/health',
    submodules: [
      FedenaSubmodule(
        label: 'Medical records',
        icon: Icons.folder_shared_outlined,
        route: '/health/records',
        subtitle: 'Allergies and chronic conditions',
      ),
      FedenaSubmodule(
        label: 'Clinic visits',
        icon: Icons.medical_services_outlined,
        route: '/health/visits',
        subtitle: "Today's visits and outcomes",
      ),
    ],
  );

  static const security = FedenaSubmoduleArea(
    title: 'Security',
    subtitle: 'Gate passes and visitors',
    baseRoute: '/security',
    submodules: [
      FedenaSubmodule(
        label: 'Gate passes',
        icon: Icons.badge_outlined,
        route: '/security/gate-passes',
        subtitle: 'Student exit permissions',
      ),
      FedenaSubmodule(
        label: 'Visitors',
        icon: Icons.people_outline,
        route: '/security/visitors',
        subtitle: 'Check-in and check-out',
      ),
    ],
  );

  static const transport = FedenaSubmoduleArea(
    title: 'Transport',
    subtitle: 'Fleet and routes',
    baseRoute: '/transport',
    submodules: [
      FedenaSubmodule(
        label: 'Pending admissions',
        icon: Icons.how_to_reg_outlined,
        route: '/transport/pending-admissions',
        subtitle: 'Head driver: assign bus, driver & route',
      ),
      FedenaSubmodule(
        label: 'Vehicles',
        icon: Icons.directions_bus_outlined,
        route: '/transport/vehicles',
        subtitle: 'Buses and drivers',
      ),
      FedenaSubmodule(
        label: 'Routes',
        icon: Icons.route_outlined,
        route: '/transport/routes',
        subtitle: 'Stops and student lists',
      ),
    ],
  );

  static const kitchen = FedenaSubmoduleArea(
    title: 'Kitchen',
    subtitle: 'Meals and inventory',
    baseRoute: '/kitchen',
    submodules: [
      FedenaSubmodule(
        label: 'Meal schedule',
        icon: Icons.restaurant_outlined,
        route: '/kitchen/meals',
        subtitle: 'Daily menus',
      ),
      FedenaSubmodule(
        label: 'Inventory',
        icon: Icons.inventory_2_outlined,
        route: '/kitchen/inventory',
        subtitle: 'Stock and reorder levels',
      ),
    ],
  );

  static const discipline = FedenaSubmoduleArea(
    title: 'Discipline',
    subtitle: 'Conduct and incidents',
    baseRoute: '/discipline',
    submodules: [
      FedenaSubmodule(
        label: 'Discipline cases',
        icon: Icons.gavel_outlined,
        route: '/discipline/cases',
        subtitle: 'Open and closed incidents',
      ),
    ],
  );

  static const parents = FedenaSubmoduleArea(
    title: 'Parents',
    subtitle: 'Guardians and family links',
    baseRoute: '/parents',
    submodules: [
      FedenaSubmodule(
        label: 'Parent directory',
        icon: Icons.family_restroom_outlined,
        route: '/parents/directory',
        subtitle: 'Guardian accounts',
      ),
    ],
  );

  static const hr = FedenaSubmoduleArea(
    title: 'Human resources',
    subtitle: 'Employees, payroll, leave, and attendance',
    baseRoute: '/hr',
    submodules: [
      FedenaSubmodule(
        label: 'Employees',
        icon: Icons.badge_outlined,
        route: '/hr/employees',
        subtitle: 'Staff records and profiles',
      ),
      FedenaSubmodule(
        label: 'Batch staff registration',
        icon: Icons.upload_file_outlined,
        route: '/hr/employees/batch',
        subtitle: 'Excel template upload for bulk staff onboarding',
      ),
      FedenaSubmodule(
        label: 'Payroll',
        icon: Icons.payments_outlined,
        route: '/hr/payroll',
        subtitle: 'Salary runs and payslips',
      ),
      FedenaSubmodule(
        label: 'Leave',
        icon: Icons.beach_access_outlined,
        route: '/hr/leave',
        subtitle: 'Applications and approvals',
      ),
      FedenaSubmodule(
        label: 'Attendance',
        icon: Icons.schedule_outlined,
        route: '/hr/attendance',
        subtitle: 'Daily staff attendance',
      ),
      FedenaSubmodule(
        label: 'Performance',
        icon: Icons.star_outline,
        route: '/hr/performance',
        subtitle: 'Reviews and appraisals',
      ),
      FedenaSubmodule(
        label: 'Disciplinary',
        icon: Icons.warning_amber_outlined,
        route: '/hr/disciplinary',
        subtitle: 'Staff conduct records',
      ),
      FedenaSubmodule(
        label: 'Training',
        icon: Icons.school_outlined,
        route: '/hr/training',
        subtitle: 'Courses and certifications',
      ),
      FedenaSubmodule(
        label: 'Self service',
        icon: Icons.person_outline,
        route: '/hr/self-service',
        subtitle: 'Payslips and leave balances',
      ),
      FedenaSubmodule(
        label: 'Reports',
        icon: Icons.assessment_outlined,
        route: '/hr/reports',
        subtitle: 'HR analytics and exports',
      ),
    ],
  );

  static const workflow = FedenaSubmoduleArea(
    title: 'Workflow',
    subtitle: 'Approvals and requests',
    baseRoute: '/workflow',
    submodules: [
      FedenaSubmodule(
        label: 'Systems & workflows',
        icon: Icons.account_tree_outlined,
        route: '/workflow/systems',
        subtitle: 'Modules, pipelines, and role responsibilities',
      ),
      FedenaSubmodule(
        label: 'My requests',
        icon: Icons.hub_outlined,
        route: '/workflow/requests',
        subtitle: 'Pending and completed',
      ),
      FedenaSubmodule(
        label: 'Analytics',
        icon: Icons.insights_outlined,
        route: '/workflow/analytics',
        subtitle: 'SLA and throughput',
      ),
      FedenaSubmodule(
        label: 'Policy settings',
        icon: Icons.tune_outlined,
        route: '/workflow/policy-settings',
        subtitle: 'Approval chains',
      ),
    ],
  );

  static FedenaSubmoduleArea? forBaseRoute(String path) {
    const areas = [
      systemOwner,
      finance,
      academics,
      students,
      boarding,
      health,
      security,
      transport,
      kitchen,
      discipline,
      parents,
      hr,
      workflow,
    ];
    for (final area in areas) {
      if (path == area.baseRoute || path.startsWith('${area.baseRoute}/')) {
        return area;
      }
    }
    return null;
  }
}
