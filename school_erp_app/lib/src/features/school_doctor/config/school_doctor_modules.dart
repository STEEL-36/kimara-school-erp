import 'package:flutter/material.dart';

class SchoolDoctorModule {
  const SchoolDoctorModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class SchoolDoctorModules {
  static const all = [
    SchoolDoctorModule(id: 'profiles', title: 'Student health profiles', subtitle: 'Medical history, allergies & chronic conditions', icon: Icons.person_outline, route: '/school-doctor/profiles'),
    SchoolDoctorModule(id: 'visits', title: 'Clinic visits', subtitle: 'Review, diagnose & prescribe treatment', icon: Icons.medical_services_outlined, route: '/school-doctor/visits'),
    SchoolDoctorModule(id: 'sickbay', title: 'Sick bay', subtitle: 'Observation, treatment & discharge', icon: Icons.single_bed_outlined, route: '/school-doctor/sick-bay'),
    SchoolDoctorModule(id: 'referrals', title: 'Hospital referrals', subtitle: 'Review & approve nurse referrals', icon: Icons.local_hospital_outlined, route: '/school-doctor/referrals'),
    SchoolDoctorModule(id: 'leave', title: 'Medical leave', subtitle: 'Approve leave recommendations', icon: Icons.event_busy_outlined, route: '/school-doctor/medical-leave'),
    SchoolDoctorModule(id: 'medication', title: 'Medication', subtitle: 'Inventory & administration records', icon: Icons.medication_outlined, route: '/school-doctor/medication'),
    SchoolDoctorModule(id: 'emergencies', title: 'Emergency cases', subtitle: 'Accidents, injuries & severe illness', icon: Icons.emergency_outlined, route: '/school-doctor/emergencies'),
    SchoolDoctorModule(id: 'screenings', title: 'Health screenings', subtitle: 'Vision, hearing, BMI & dental checks', icon: Icons.visibility_outlined, route: '/school-doctor/screenings'),
    SchoolDoctorModule(id: 'chronic', title: 'Chronic conditions', subtitle: 'Asthma, diabetes, epilepsy monitoring', icon: Icons.monitor_heart_outlined, route: '/school-doctor/chronic-conditions'),
    SchoolDoctorModule(id: 'sports', title: 'Sports clearance', subtitle: 'Approve fitness for activities', icon: Icons.sports_soccer_outlined, route: '/school-doctor/sports-clearance'),
    SchoolDoctorModule(id: 'comms', title: 'Parent communication', subtitle: 'Medical alerts & referral notices', icon: Icons.sms_outlined, route: '/school-doctor/communications'),
    SchoolDoctorModule(id: 'reports', title: 'Health reports', subtitle: 'Clinic, referrals & annual statistics', icon: Icons.assessment_outlined, route: '/school-doctor/reports'),
  ];
}
