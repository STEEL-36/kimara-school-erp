import 'package:flutter/material.dart';

class BoardingGuardianModule {
  const BoardingGuardianModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class BoardingGuardianModules {
  static const all = [
    BoardingGuardianModule(id: 'pending', title: 'Pending bed assignments', subtitle: 'Assign room & bed after head matron placement', icon: Icons.bed_outlined, route: '/boarding-guardian/pending-admissions'),
    BoardingGuardianModule(id: 'students', title: 'Assigned students', subtitle: 'Students under your hostel care', icon: Icons.groups_outlined, route: '/boarding-guardian/students'),
    BoardingGuardianModule(id: 'attendance', title: 'Roll call', subtitle: 'Morning, evening & night attendance', icon: Icons.fact_check_outlined, route: '/boarding-guardian/attendance'),
    BoardingGuardianModule(id: 'welfare', title: 'Welfare monitoring', subtitle: 'Complaints, concerns & referrals', icon: Icons.favorite_outline, route: '/boarding-guardian/welfare'),
    BoardingGuardianModule(id: 'health', title: 'Health monitoring', subtitle: 'Sick students & medical escalation', icon: Icons.local_hospital_outlined, route: '/boarding-guardian/health'),
    BoardingGuardianModule(id: 'discipline', title: 'Discipline cases', subtitle: 'Record incidents & warnings', icon: Icons.gavel_outlined, route: '/boarding-guardian/discipline'),
    BoardingGuardianModule(id: 'inspection', title: 'Room inspection', subtitle: 'Cleanliness, safety & bed checks', icon: Icons.cleaning_services_outlined, route: '/boarding-guardian/inspection'),
    BoardingGuardianModule(id: 'leave', title: 'Leave monitoring', subtitle: 'View leave status & verify return', icon: Icons.event_available_outlined, route: '/boarding-guardian/leave'),
    BoardingGuardianModule(id: 'visitors', title: 'Visitor monitoring', subtitle: 'Record parent & guest visits', icon: Icons.people_outline, route: '/boarding-guardian/visitors'),
    BoardingGuardianModule(id: 'maintenance', title: 'Maintenance requests', subtitle: 'Report hostel facility issues', icon: Icons.build_outlined, route: '/boarding-guardian/maintenance'),
    BoardingGuardianModule(id: 'reports', title: 'My reports', subtitle: 'Attendance, welfare & inspection summaries', icon: Icons.assessment_outlined, route: '/boarding-guardian/reports'),
  ];
}
