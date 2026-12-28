import 'package:flutter/material.dart';

class SchoolSecretaryModule {
  const SchoolSecretaryModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class SchoolSecretaryModules {
  static const all = [
    SchoolSecretaryModule(id: 'students', title: 'Student records', subtitle: 'View profiles & update parent contacts', icon: Icons.school_outlined, route: '/school-secretary/students'),
    SchoolSecretaryModule(id: 'staff', title: 'Staff records', subtitle: 'Employment files & contact details', icon: Icons.groups_outlined, route: '/school-secretary/staff'),
    SchoolSecretaryModule(id: 'correspondence', title: 'Correspondence', subtitle: 'Incoming & outgoing letters', icon: Icons.mail_outline, route: '/school-secretary/correspondence'),
    SchoolSecretaryModule(id: 'meetings', title: 'Meetings', subtitle: 'Schedule meetings & manage agendas', icon: Icons.event_outlined, route: '/school-secretary/meetings'),
    SchoolSecretaryModule(id: 'visitors', title: 'Visitors', subtitle: 'Register office visitors & record exits', icon: Icons.badge_outlined, route: '/school-secretary/visitors'),
    SchoolSecretaryModule(id: 'documents', title: 'Documents', subtitle: 'Upload & verify administrative files', icon: Icons.folder_outlined, route: '/school-secretary/documents'),
    SchoolSecretaryModule(id: 'certificates', title: 'Certificates', subtitle: 'Draft letters & submit for approval', icon: Icons.verified_outlined, route: '/school-secretary/certificates'),
    SchoolSecretaryModule(id: 'communications', title: 'Communications', subtitle: 'Messages, inquiries & announcements', icon: Icons.campaign_outlined, route: '/school-secretary/communications'),
    SchoolSecretaryModule(id: 'admissions', title: 'Admissions', subtitle: 'Review applications & document status', icon: Icons.how_to_reg_outlined, route: '/school-secretary/admissions'),
    SchoolSecretaryModule(id: 'reports', title: 'Office reports', subtitle: 'Visitors, correspondence & records', icon: Icons.assessment_outlined, route: '/school-secretary/reports'),
  ];
}
