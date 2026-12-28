import 'package:flutter/material.dart';

class HeadSecurityModule {
  const HeadSecurityModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class HeadSecurityModules {
  static const all = [
    HeadSecurityModule(id: 'personnel', title: 'Security personnel', subtitle: 'Guards, supervisors & duty assignments', icon: Icons.groups_outlined, route: '/head-security/personnel'),
    HeadSecurityModule(id: 'rosters', title: 'Duty rosters', subtitle: 'Shift schedules & patrol assignments', icon: Icons.calendar_month_outlined, route: '/head-security/rosters'),
    HeadSecurityModule(id: 'gate-passes', title: 'Gate passes', subtitle: 'Approved leave exits & student returns', icon: Icons.badge_outlined, route: '/security/gate-passes'),
    HeadSecurityModule(id: 'access', title: 'Access control', subtitle: 'Gate logs & unauthorized entry attempts', icon: Icons.door_front_door_outlined, route: '/head-security/access-control'),
    HeadSecurityModule(id: 'visitors', title: 'Visitor management', subtitle: 'Register, approve & track visitors', icon: Icons.badge_outlined, route: '/head-security/visitors'),
    HeadSecurityModule(id: 'vehicles', title: 'Vehicle logs', subtitle: 'School buses, staff & visitor vehicles', icon: Icons.directions_car_outlined, route: '/head-security/vehicles'),
    HeadSecurityModule(id: 'incidents', title: 'Security incidents', subtitle: 'Report & track campus incidents', icon: Icons.report_problem_outlined, route: '/head-security/incidents'),
    HeadSecurityModule(id: 'investigations', title: 'Investigations', subtitle: 'Case notes & investigation progress', icon: Icons.manage_search_outlined, route: '/head-security/investigations'),
    HeadSecurityModule(id: 'student-safety', title: 'Student safety', subtitle: 'Missing students & safety alerts', icon: Icons.child_care_outlined, route: '/head-security/student-safety'),
    HeadSecurityModule(id: 'emergencies', title: 'Emergencies', subtitle: 'Active emergency response records', icon: Icons.emergency_outlined, route: '/head-security/emergencies'),
    HeadSecurityModule(id: 'drills', title: 'Emergency drills', subtitle: 'Fire, lockdown & evacuation drills', icon: Icons.fire_extinguisher_outlined, route: '/head-security/drills'),
    HeadSecurityModule(id: 'cctv', title: 'CCTV monitoring', subtitle: 'Camera status & recording health', icon: Icons.videocam_outlined, route: '/head-security/cctv'),
    HeadSecurityModule(id: 'patrols', title: 'Patrol records', subtitle: 'Perimeter & campus patrol logs', icon: Icons.route_outlined, route: '/head-security/patrols'),
    HeadSecurityModule(id: 'lost-found', title: 'Lost & found', subtitle: 'Lost and recovered items on campus', icon: Icons.search_outlined, route: '/head-security/lost-found'),
    HeadSecurityModule(id: 'equipment', title: 'Security equipment', subtitle: 'Radios, detectors & access systems', icon: Icons.build_outlined, route: '/head-security/equipment'),
    HeadSecurityModule(id: 'comms', title: 'Communications', subtitle: 'Alerts & instructions to guards', icon: Icons.campaign_outlined, route: '/head-security/communications'),
    HeadSecurityModule(id: 'reports', title: 'Security reports', subtitle: 'Daily, incident & patrol analytics', icon: Icons.assessment_outlined, route: '/head-security/reports'),
  ];
}
