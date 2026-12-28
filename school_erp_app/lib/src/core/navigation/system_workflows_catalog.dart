import 'package:flutter/material.dart' show Color, IconData, Icons;

/// A single step in an operational workflow pipeline.
class WorkflowStepDef {
  const WorkflowStepDef({
    required this.order,
    required this.title,
    required this.description,
    required this.route,
    this.roleLabel,
    this.optional = false,
  });

  final int order;
  final String title;
  final String description;
  final String route;
  final String? roleLabel;
  final bool optional;
}

/// End-to-end workflow pipeline (admission, enrollment, leave, etc.).
class WorkflowPipelineDef {
  const WorkflowPipelineDef({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.systemLabel,
    required this.steps,
    this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String systemLabel;
  final List<WorkflowStepDef> steps;
  final Color? color;
}

/// School ERP module / system area for navigation.
class ErpSystemArea {
  const ErpSystemArea({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.hubRoute,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String hubRoute;
}

/// Catalog of Dello systems and operational workflows.
abstract final class SystemWorkflowsCatalog {
  static const systems = <ErpSystemArea>[
    ErpSystemArea(
      title: 'Students',
      subtitle: 'Admission, directory, student 360°',
      icon: Icons.school_outlined,
      hubRoute: '/students',
    ),
    ErpSystemArea(
      title: 'Academics',
      subtitle: 'Classes, timetable, exams, attendance',
      icon: Icons.menu_book_outlined,
      hubRoute: '/academics',
    ),
    ErpSystemArea(
      title: 'Finance',
      subtitle: 'Fees, invoices, payments, reports',
      icon: Icons.payments_outlined,
      hubRoute: '/finance',
    ),
    ErpSystemArea(
      title: 'Human resources',
      subtitle: 'Employees, payroll, leave, attendance',
      icon: Icons.badge_outlined,
      hubRoute: '/hr',
    ),
    ErpSystemArea(
      title: 'Transport',
      subtitle: 'Fleet, routes, student assignments',
      icon: Icons.directions_bus_outlined,
      hubRoute: '/transport',
    ),
    ErpSystemArea(
      title: 'Boarding',
      subtitle: 'Dormitories, rooms, bed allocation',
      icon: Icons.night_shelter_outlined,
      hubRoute: '/boarding',
    ),
    ErpSystemArea(
      title: 'Health',
      subtitle: 'Clinic visits and medical records',
      icon: Icons.local_hospital_outlined,
      hubRoute: '/health',
    ),
    ErpSystemArea(
      title: 'Security',
      subtitle: 'Gate passes and visitors',
      icon: Icons.security_outlined,
      hubRoute: '/security',
    ),
    ErpSystemArea(
      title: 'Parents',
      subtitle: 'Guardian accounts and portal',
      icon: Icons.family_restroom_outlined,
      hubRoute: '/parents',
    ),
    ErpSystemArea(
      title: 'Discipline',
      subtitle: 'Conduct cases and incidents',
      icon: Icons.gavel_outlined,
      hubRoute: '/discipline',
    ),
    ErpSystemArea(
      title: 'Kitchen',
      subtitle: 'Meals and inventory',
      icon: Icons.restaurant_outlined,
      hubRoute: '/kitchen',
    ),
    ErpSystemArea(
      title: 'Workflow',
      subtitle: 'Approvals, requests, policy chains',
      icon: Icons.hub_outlined,
      hubRoute: '/workflow',
    ),
    ErpSystemArea(
      title: 'School administration',
      subtitle: 'Staff accounts, monitoring, settings',
      icon: Icons.admin_panel_settings_outlined,
      hubRoute: '/school-admin',
    ),
  ];

  static const pipelines = <WorkflowPipelineDef>[
    WorkflowPipelineDef(
      id: 'student_admission',
      title: 'Student admission',
      subtitle: 'From registration to fully active enrolment',
      icon: Icons.person_add_alt_1_outlined,
      systemLabel: 'Students',
      color: Color(0xFF1565C0),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Register student',
          description: 'Complete Tanzania admission form — identity, parents, documents, health & transport.',
          route: '/students/admit',
          roleLabel: 'Registry / Administration',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'Admission confirmation',
          description: 'Interactive summary and downloadable PDF for parents and school records.',
          route: '/students/directory',
          roleLabel: 'Registry',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Academic approval',
          description: 'Assign or confirm class and stream — required before transport, boarding, or fees.',
          route: '/academics/pending-admissions',
          roleLabel: 'Academic office',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Transport assignment',
          description: 'Head driver assigns bus, driver, route, and pickup point for day scholars.',
          route: '/transport/pending-admissions',
          roleLabel: 'Head driver',
          optional: true,
        ),
        WorkflowStepDef(
          order: 5,
          title: 'Boarding — dormitory',
          description: 'Head matron accepts boarding students and assigns a dormitory.',
          route: '/head-boarding/pending-admissions',
          roleLabel: 'Head matron',
          optional: true,
        ),
        WorkflowStepDef(
          order: 6,
          title: 'Boarding — room & bed',
          description: 'Dormitory matron assigns room and bed within the dormitory.',
          route: '/boarding-guardian/pending-admissions',
          roleLabel: 'Dormitory matron',
          optional: true,
        ),
        WorkflowStepDef(
          order: 7,
          title: 'Fee assignment',
          description: 'Accounts assigns tuition installments and other charges.',
          route: '/finance/pending-admissions',
          roleLabel: 'Accounts / Finance',
        ),
        WorkflowStepDef(
          order: 8,
          title: 'Student active',
          description: 'Student status becomes ACTIVE — full access to academics, finance, and portals.',
          route: '/students/directory',
          roleLabel: 'All departments',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'employee_enrollment',
      title: 'Employee enrollment',
      subtitle: 'From HR registration to onboarded staff member',
      icon: Icons.badge_outlined,
      systemLabel: 'Human resources',
      color: Color(0xFF6A1B9A),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Create employee record',
          description: 'Basic info, employment, payroll, academic (teachers), medical, and document uploads.',
          route: '/hr/employees/new',
          roleLabel: 'HR staff',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'Enrollment confirmation',
          description: 'Interactive onboarding packet and downloadable PDF.',
          route: '/hr/employees',
          roleLabel: 'HR staff',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Teaching qualifications',
          description: 'Add subject qualifications and teaching licence for teaching staff.',
          route: '/hr/employees',
          roleLabel: 'HR / Academic',
          optional: true,
        ),
        WorkflowStepDef(
          order: 4,
          title: 'System account',
          description: 'Administrator creates login, assigns role, and links to employee profile.',
          route: '/school-admin/staff-accounts',
          roleLabel: 'School administrator',
        ),
        WorkflowStepDef(
          order: 5,
          title: 'Payroll setup',
          description: 'Confirm bank details, statutory numbers, and salary for payroll runs.',
          route: '/hr/payroll',
          roleLabel: 'HR / Finance',
        ),
        WorkflowStepDef(
          order: 6,
          title: 'Induction complete',
          description: 'Employee is active — attendance, leave, and self-service available.',
          route: '/hr/employees',
          roleLabel: 'Department head',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'student_leave',
      title: 'Student leave & gate pass',
      subtitle: 'Parent request through clearance to exit',
      icon: Icons.exit_to_app_outlined,
      systemLabel: 'Workflow / Security',
      color: Color(0xFFEF6C00),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Leave request',
          description: 'Parent or guardian submits leave request via portal or class teacher.',
          route: '/student-leave/pending',
          roleLabel: 'Parent / Class teacher',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'Class teacher review',
          description: 'Class teacher confirms attendance impact and forwards request.',
          route: '/student-leave/pending',
          roleLabel: 'Class teacher',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Approval chain',
          description: 'Headmaster, boarding, health, or security review depending on leave type.',
          route: '/workflow/requests',
          roleLabel: 'Approvers',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Gate pass issued',
          description: 'Security issues gate pass for student exit and return.',
          route: '/security/gate-passes',
          roleLabel: 'Security',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'hr_leave',
      title: 'Staff leave',
      subtitle: 'Employee leave request and approval',
      icon: Icons.beach_access_outlined,
      systemLabel: 'Human resources',
      color: Color(0xFF00838F),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Request leave',
          description: 'Employee submits annual, sick, maternity, or other leave with dates and reason.',
          route: '/hr/leave',
          roleLabel: 'Employee / HR',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'HR review',
          description: 'HR verifies balance, coverage, and forwards to headmaster if required.',
          route: '/hr/leave',
          roleLabel: 'HR staff',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Headmaster approval',
          description: 'Final approval for extended or sensitive leave types.',
          route: '/workflow/requests',
          roleLabel: 'Headmaster',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Leave recorded',
          description: 'Approved leave updates balances and attendance expectations.',
          route: '/hr/leave',
          roleLabel: 'HR',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'marks_results',
      title: 'Marks & report cards',
      subtitle: 'From teacher entry to published results',
      icon: Icons.fact_check_outlined,
      systemLabel: 'Academics',
      color: Color(0xFF2E7D32),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Enter marks',
          description: 'Subject teachers record continuous assessment and exam scores.',
          route: '/academics/marks',
          roleLabel: 'Subject teacher',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'HOD approval',
          description: 'Head of department reviews and approves class marks.',
          route: '/academics/marks',
          roleLabel: 'Head of department',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Result processing',
          description: 'Academic master computes rankings, GPA, and divisions.',
          route: '/academics/results',
          roleLabel: 'Academic master',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Generate report cards',
          description: 'Academic office generates draft report cards from approved results.',
          route: '/academics/report-cards',
          roleLabel: 'Academic office',
        ),
        WorkflowStepDef(
          order: 5,
          title: 'Headmaster approval',
          description: 'Headmaster reviews and approves — report cards are then released to parents automatically.',
          route: '/headmaster/report-cards',
          roleLabel: 'Headmaster',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'fee_collection',
      title: 'Fee collection',
      subtitle: 'Assign charges, invoice, and collect payment',
      icon: Icons.account_balance_wallet_outlined,
      systemLabel: 'Finance',
      color: Color(0xFFC62828),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'Fee assignment',
          description: 'Assign fee structure during admission or at term start.',
          route: '/finance/pending-admissions',
          roleLabel: 'Accounts',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'Invoices',
          description: 'Generate invoices and track outstanding balances per student.',
          route: '/finance/invoices',
          roleLabel: 'Accounts',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Record payment',
          description: 'Collect cash, mobile money, or bank transfer and issue receipt.',
          route: '/finance/payments',
          roleLabel: 'Cashier / Accounts',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Reports',
          description: 'Collection summaries, defaulters, and financial reports.',
          route: '/reports',
          roleLabel: 'Finance / Director',
        ),
      ],
    ),
    WorkflowPipelineDef(
      id: 'approvals_hub',
      title: 'Central approvals',
      subtitle: 'All pending workflow requests in one place',
      icon: Icons.hub_outlined,
      systemLabel: 'Workflow',
      color: Color(0xFF455A64),
      steps: [
        WorkflowStepDef(
          order: 1,
          title: 'My requests',
          description: 'View requests you submitted and their current stage.',
          route: '/workflow/requests',
          roleLabel: 'Any staff',
        ),
        WorkflowStepDef(
          order: 2,
          title: 'Act on pending items',
          description: 'Approve, reject, or forward items assigned to your role.',
          route: '/workflow/requests',
          roleLabel: 'Approvers',
        ),
        WorkflowStepDef(
          order: 3,
          title: 'Workflow analytics',
          description: 'SLA, throughput, and backlog monitoring.',
          route: '/workflow/analytics',
          roleLabel: 'Administration',
        ),
        WorkflowStepDef(
          order: 4,
          title: 'Policy settings',
          description: 'Configure approval chains per school structure.',
          route: '/workflow/policy-settings',
          roleLabel: 'School administrator',
        ),
      ],
    ),
  ];

  static WorkflowPipelineDef? pipelineById(String id) {
    for (final p in pipelines) {
      if (p.id == id) return p;
    }
    return null;
  }
}
