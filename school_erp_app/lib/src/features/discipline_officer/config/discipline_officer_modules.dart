import 'package:flutter/material.dart';

class DisciplineOfficerModule {
  const DisciplineOfficerModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class DisciplineOfficerModules {
  static const all = [
    DisciplineOfficerModule(id: 'cases', title: 'Discipline cases', subtitle: 'Open, investigate & close misconduct cases', icon: Icons.folder_open_outlined, route: '/discipline-officer/cases'),
    DisciplineOfficerModule(id: 'investigations', title: 'Investigations', subtitle: 'Notes, statements & evidence tracking', icon: Icons.manage_search_outlined, route: '/discipline-officer/investigations'),
    DisciplineOfficerModule(id: 'behavior', title: 'Student behavior records', subtitle: 'Warnings, suspensions & case history', icon: Icons.history_edu_outlined, route: '/discipline-officer/behavior'),
    DisciplineOfficerModule(id: 'warnings', title: 'Warnings', subtitle: 'Verbal, written & final warnings', icon: Icons.warning_amber_outlined, route: '/discipline-officer/warnings'),
    DisciplineOfficerModule(id: 'suspensions', title: 'Suspensions', subtitle: 'In-school & out-of-school suspensions', icon: Icons.block_outlined, route: '/discipline-officer/suspensions'),
    DisciplineOfficerModule(id: 'expulsions', title: 'Expulsion recommendations', subtitle: 'Submit severe cases to headmaster', icon: Icons.report_outlined, route: '/discipline-officer/expulsions'),
    DisciplineOfficerModule(id: 'referrals', title: 'Counseling referrals', subtitle: 'Counselor, matron & parent meetings', icon: Icons.psychology_outlined, route: '/discipline-officer/referrals'),
    DisciplineOfficerModule(id: 'communications', title: 'Parent communication', subtitle: 'SMS, email & portal notifications', icon: Icons.sms_outlined, route: '/discipline-officer/communications'),
    DisciplineOfficerModule(id: 'positive', title: 'Positive conduct', subtitle: 'Leadership, awards & community service', icon: Icons.emoji_events_outlined, route: '/discipline-officer/positive-conduct'),
    DisciplineOfficerModule(id: 'rules', title: 'School rules & policies', subtitle: 'Code of conduct & punishment guidelines', icon: Icons.menu_book_outlined, route: '/discipline-officer/rules'),
    DisciplineOfficerModule(id: 'reports', title: 'Discipline reports', subtitle: 'Trends, repeat offenders & summaries', icon: Icons.assessment_outlined, route: '/discipline-officer/reports'),
  ];
}
