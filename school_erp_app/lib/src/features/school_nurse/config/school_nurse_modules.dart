import 'package:flutter/material.dart';

class SchoolNurseModule {
  const SchoolNurseModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class SchoolNurseModules {
  static const all = [
    SchoolNurseModule(id: 'visits', title: 'Clinic visits', subtitle: 'Register visits, vitals & first aid', icon: Icons.medical_information_outlined, route: '/school-nurse/visits'),
    SchoolNurseModule(id: 'sickbay', title: 'Sick bay', subtitle: 'Admit & monitor sick students', icon: Icons.single_bed_outlined, route: '/school-nurse/sick-bay'),
    SchoolNurseModule(id: 'medication', title: 'Medication', subtitle: 'Administer approved medication', icon: Icons.medication_liquid_outlined, route: '/school-nurse/medication'),
    SchoolNurseModule(id: 'profiles', title: 'Student profiles', subtitle: 'View health records & allergies', icon: Icons.person_outline, route: '/school-nurse/profiles'),
    SchoolNurseModule(id: 'referrals', title: 'Hospital referrals', subtitle: 'Create draft referrals for doctor', icon: Icons.local_hospital_outlined, route: '/school-nurse/referrals'),
    SchoolNurseModule(id: 'leave', title: 'Medical leave', subtitle: 'Recommend leave — doctor approves', icon: Icons.event_busy_outlined, route: '/school-nurse/medical-leave'),
    SchoolNurseModule(id: 'chronic', title: 'Chronic monitoring', subtitle: 'Track ongoing health conditions', icon: Icons.monitor_heart_outlined, route: '/school-nurse/chronic-conditions'),
    SchoolNurseModule(id: 'emergencies', title: 'First aid & emergencies', subtitle: 'Record accidents & urgent cases', icon: Icons.emergency_outlined, route: '/school-nurse/emergencies'),
    SchoolNurseModule(id: 'comms', title: 'Parent communication', subtitle: 'Notify parents on minor matters', icon: Icons.sms_outlined, route: '/school-nurse/communications'),
    SchoolNurseModule(id: 'daily', title: 'Daily medical log', subtitle: 'Clinic visits, sick bay & medication', icon: Icons.today_outlined, route: '/school-nurse/daily-log'),
  ];
}
