import 'package:flutter/material.dart';

class ParentModule {
  const ParentModule({required this.id, required this.title, required this.subtitle, required this.icon, required this.route});
  final String id, title, subtitle, route;
  final IconData icon;
}

abstract final class ParentModules {
  static const all = [
    ParentModule(id: 'leave', title: 'Leave requests', subtitle: 'Request absence or campus exit', icon: Icons.event_busy_outlined, route: '/parent/leave'),
    ParentModule(id: 'profile', title: 'Student profile', subtitle: 'View your child\'s details', icon: Icons.person_outline, route: '/parent/profile'),
    ParentModule(id: 'attendance', title: 'Attendance', subtitle: 'Present, absent & late history', icon: Icons.fact_check_outlined, route: '/parent/attendance'),
    ParentModule(id: 'timetable', title: 'Timetable', subtitle: 'Daily & weekly class schedule', icon: Icons.calendar_month_outlined, route: '/parent/timetable'),
    ParentModule(id: 'results', title: 'Results', subtitle: 'Exams & report cards', icon: Icons.grade_outlined, route: '/parent/academics'),
    ParentModule(id: 'fees', title: 'Fees', subtitle: 'Statements & payment history', icon: Icons.payments_outlined, route: '/parent/fees'),
    ParentModule(id: 'health', title: 'Health', subtitle: 'Clinic visits & medical alerts', icon: Icons.local_hospital_outlined, route: '/parent/health'),
    ParentModule(id: 'discipline', title: 'Discipline', subtitle: 'Warnings & case records', icon: Icons.gavel_outlined, route: '/parent/discipline'),
    ParentModule(id: 'transport', title: 'Transport', subtitle: 'Route & driver contact', icon: Icons.directions_bus_outlined, route: '/parent/transport'),
    ParentModule(id: 'announcements', title: 'Announcements', subtitle: 'School notices & schedules', icon: Icons.campaign_outlined, route: '/parent/announcements'),
    ParentModule(id: 'messages', title: 'Messages', subtitle: 'Contact teachers & administration', icon: Icons.mail_outline, route: '/parent/messages'),
    ParentModule(id: 'events', title: 'Upcoming events', subtitle: 'Exams, meetings & closing day', icon: Icons.event_outlined, route: '/parent/events'),
    ParentModule(id: 'contact', title: 'Contact details', subtitle: 'Update phone or email (approval required)', icon: Icons.contact_phone_outlined, route: '/parent/contact'),
  ];
}
