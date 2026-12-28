import 'package:flutter/material.dart';

class HeadmasterModule {
  const HeadmasterModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class HeadmasterModules {
  static const all = [
    HeadmasterModule(id: 'admissions', title: 'Admissions', subtitle: 'Register & review admissions', icon: Icons.how_to_reg_outlined, route: '/headmaster/admissions'),
    HeadmasterModule(id: 'students', title: 'Students', subtitle: 'Student management', icon: Icons.school_outlined, route: '/headmaster/students'),
    HeadmasterModule(id: 'academics', title: 'Academics', subtitle: 'Academic oversight', icon: Icons.menu_book_outlined, route: '/headmaster/academics'),
    HeadmasterModule(id: 'necta-results', title: 'NECTA results', subtitle: 'Official national exam results & analytics', icon: Icons.verified_outlined, route: '/necta-results'),
    HeadmasterModule(id: 'timetable', title: 'Timetable status', subtitle: 'Published schedules & utilization', icon: Icons.calendar_month_outlined, route: '/academics/timetable-engine'),
    HeadmasterModule(id: 'staff', title: 'Staff', subtitle: 'Staff management', icon: Icons.groups_outlined, route: '/headmaster/staff'),
    HeadmasterModule(id: 'hr', title: 'Human resources', subtitle: 'Employees, payroll & leave', icon: Icons.badge_outlined, route: '/hr'),
    HeadmasterModule(id: 'discipline', title: 'Discipline', subtitle: 'Discipline management', icon: Icons.gavel_outlined, route: '/headmaster/discipline'),
    HeadmasterModule(id: 'automation', title: 'Automation', subtitle: 'No-code rules & scheduled jobs', icon: Icons.auto_awesome_outlined, route: '/automation'),
    HeadmasterModule(id: 'communication-center', title: 'Communication center', subtitle: 'Approvals, alerts, announcements & emergencies', icon: Icons.hub_outlined, route: '/communication-center'),
    HeadmasterModule(id: 'communications', title: 'Communications', subtitle: 'Parent communication', icon: Icons.campaign_outlined, route: '/headmaster/communications'),
    HeadmasterModule(id: 'hostel', title: 'Hostel', subtitle: 'Hostel oversight', icon: Icons.night_shelter_outlined, route: '/headmaster/hostel'),
    HeadmasterModule(id: 'security', title: 'Security', subtitle: 'Security oversight', icon: Icons.security_outlined, route: '/headmaster/security'),
    HeadmasterModule(id: 'health', title: 'Health', subtitle: 'School health oversight', icon: Icons.local_hospital_outlined, route: '/headmaster/health'),
    HeadmasterModule(id: 'transport', title: 'Transport', subtitle: 'Transport oversight', icon: Icons.directions_bus_outlined, route: '/headmaster/transport'),
    HeadmasterModule(id: 'kitchen', title: 'Kitchen', subtitle: 'Kitchen oversight', icon: Icons.restaurant_outlined, route: '/headmaster/kitchen'),
    HeadmasterModule(id: 'reports', title: 'Reports', subtitle: 'Reports module', icon: Icons.assessment_outlined, route: '/headmaster/reports'),
    HeadmasterModule(id: 'leave', title: 'Student leave', subtitle: 'Final approval for leave requests', icon: Icons.event_busy_outlined, route: '/student-leave/pending'),
    HeadmasterModule(id: 'statistics', title: 'School statistics', subtitle: 'Enrollment, academics, finance & ops', icon: Icons.analytics_outlined, route: '/headmaster/statistics'),
    HeadmasterModule(id: 'report-cards', title: 'Report cards', subtitle: 'Approve release to parents', icon: Icons.description_outlined, route: '/headmaster/report-cards'),
    HeadmasterModule(id: 'approvals', title: 'Approvals', subtitle: 'Approval center', icon: Icons.fact_check_outlined, route: '/headmaster/approvals'),
    HeadmasterModule(id: 'audit', title: 'Audit', subtitle: 'Audit logs', icon: Icons.history_outlined, route: '/headmaster/audit'),
  ];
}
