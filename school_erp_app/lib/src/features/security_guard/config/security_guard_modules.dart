import 'package:flutter/material.dart';

class SecurityGuardModule {
  const SecurityGuardModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class SecurityGuardModules {
  static const all = [
    SecurityGuardModule(id: 'duty', title: 'Today\'s duties', subtitle: 'Assigned post, shift & patrol schedule', icon: Icons.assignment_outlined, route: '/security-guard/duty'),
    SecurityGuardModule(id: 'visitors', title: 'Visitor management', subtitle: 'Register visitors & record exits', icon: Icons.badge_outlined, route: '/security-guard/visitors'),
    SecurityGuardModule(id: 'student-exits', title: 'Student exit control', subtitle: 'Verify gate passes & record exit/return', icon: Icons.exit_to_app_outlined, route: '/security/gate-passes'),
    SecurityGuardModule(id: 'vehicles', title: 'Vehicle logs', subtitle: 'Record vehicle entry & exit', icon: Icons.directions_car_outlined, route: '/security-guard/vehicles'),
    SecurityGuardModule(id: 'patrols', title: 'Patrol reporting', subtitle: 'Submit patrol checklist & findings', icon: Icons.route_outlined, route: '/security-guard/patrols'),
    SecurityGuardModule(id: 'incidents', title: 'Incident reporting', subtitle: 'Theft, fighting, trespassing & hazards', icon: Icons.report_problem_outlined, route: '/security-guard/incidents'),
    SecurityGuardModule(id: 'emergencies', title: 'Emergency response', subtitle: 'Respond & notify Head of Security', icon: Icons.emergency_outlined, route: '/security-guard/emergencies'),
    SecurityGuardModule(id: 'missing-students', title: 'Missing student alerts', subtitle: 'Assist with searches & reporting', icon: Icons.child_care_outlined, route: '/security-guard/missing-students'),
    SecurityGuardModule(id: 'lost-found', title: 'Lost & found', subtitle: 'Record found and returned items', icon: Icons.search_outlined, route: '/security-guard/lost-found'),
    SecurityGuardModule(id: 'equipment', title: 'My equipment', subtitle: 'Radios, keys & report issues', icon: Icons.build_outlined, route: '/security-guard/equipment'),
    SecurityGuardModule(id: 'comms', title: 'Communications', subtitle: 'Alerts & messages to Head of Security', icon: Icons.campaign_outlined, route: '/security-guard/communications'),
    SecurityGuardModule(id: 'reports', title: 'My reports', subtitle: 'Shifts, patrols & daily logs', icon: Icons.assessment_outlined, route: '/security-guard/reports'),
  ];
}
