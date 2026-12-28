import 'package:flutter/material.dart';

class SchoolDirectorModule {
  const SchoolDirectorModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class SchoolDirectorModules {
  static const all = [
    SchoolDirectorModule(id: 'approvals', title: 'Approval center', subtitle: 'Review & decide executive requests', icon: Icons.fact_check_outlined, route: '/school-director/approvals'),
    SchoolDirectorModule(id: 'analytics', title: 'Executive analytics', subtitle: 'Academic, financial & HR insights', icon: Icons.insights_outlined, route: '/school-director/analytics'),
    SchoolDirectorModule(id: 'necta-results', title: 'NECTA results', subtitle: 'Official national exam results & pass rates', icon: Icons.verified_outlined, route: '/necta-results'),
    SchoolDirectorModule(id: 'departments', title: 'Department monitoring', subtitle: 'Status across school departments', icon: Icons.domain_outlined, route: '/school-director/departments'),
    SchoolDirectorModule(id: 'communications', title: 'Communication center', subtitle: 'Send announcements to staff & parents', icon: Icons.campaign_outlined, route: '/school-director/communications'),
    SchoolDirectorModule(id: 'strategic-planning', title: 'Strategic goals', subtitle: 'Track goals & institutional targets', icon: Icons.flag_outlined, route: '/school-director/strategic-planning'),
    SchoolDirectorModule(id: 'risk-compliance', title: 'Risk & compliance', subtitle: 'Open risks & regulatory documents', icon: Icons.gpp_maybe_outlined, route: '/school-director/risk-compliance'),
    SchoolDirectorModule(id: 'admissions', title: 'Admissions oversight', subtitle: 'Enrollment capacity & applications', icon: Icons.how_to_reg_outlined, route: '/school-director/admissions'),
    SchoolDirectorModule(id: 'reports', title: 'Executive reports', subtitle: 'Academic, financial & operational summaries', icon: Icons.assessment_outlined, route: '/school-director/reports'),
    SchoolDirectorModule(id: 'audit', title: 'Audit logs', subtitle: 'System activity & executive actions', icon: Icons.history_outlined, route: '/school-director/audit'),
  ];
}
