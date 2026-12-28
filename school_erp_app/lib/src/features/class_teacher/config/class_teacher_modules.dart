import 'package:flutter/material.dart';

class ClassTeacherModule {
  const ClassTeacherModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}

abstract final class ClassTeacherModules {
  static const all = [
    ClassTeacherModule(
      id: 'students',
      title: 'Class students',
      subtitle: 'Profiles, parents, academic & attendance records',
      icon: Icons.school_outlined,
      route: '/class-teacher/students',
    ),
    ClassTeacherModule(
      id: 'leave',
      title: 'Leave requests',
      subtitle: 'Review parent leave submissions for your class',
      icon: Icons.event_busy_outlined,
      route: '/student-leave/pending',
    ),
    ClassTeacherModule(
      id: 'attendance',
      title: 'Daily attendance',
      subtitle: 'Present, absent, sick, late, excused',
      icon: Icons.event_available_outlined,
      route: '/class-teacher/attendance',
    ),
    ClassTeacherModule(
      id: 'academic',
      title: 'Academic monitoring',
      subtitle: 'Results, rankings, missing marks',
      icon: Icons.insights_outlined,
      route: '/class-teacher/academic',
    ),
    ClassTeacherModule(
      id: 'remarks',
      title: 'Report card remarks',
      subtitle: 'Comments & submit for Academic Master approval',
      icon: Icons.rate_review_outlined,
      route: '/class-teacher/remarks',
    ),
    ClassTeacherModule(
      id: 'discipline',
      title: 'Discipline records',
      subtitle: 'Misconduct, warnings, counseling referrals',
      icon: Icons.gavel_outlined,
      route: '/class-teacher/discipline',
    ),
    ClassTeacherModule(
      id: 'parents',
      title: 'Parent communication',
      subtitle: 'Notices via SMS, email, or app',
      icon: Icons.family_restroom_outlined,
      route: '/class-teacher/parents',
    ),
    ClassTeacherModule(
      id: 'welfare',
      title: 'Student welfare',
      subtitle: 'Attendance, academic & behavioural interventions',
      icon: Icons.volunteer_activism_outlined,
      route: '/class-teacher/welfare',
    ),
    ClassTeacherModule(
      id: 'exams',
      title: 'Exam monitoring',
      subtitle: 'Timetables, participation & results (view only)',
      icon: Icons.quiz_outlined,
      route: '/class-teacher/exams',
    ),
    ClassTeacherModule(
      id: 'promotions',
      title: 'Promotion recommendations',
      subtitle: 'Promote, repeat, or transfer stream',
      icon: Icons.trending_up_outlined,
      route: '/class-teacher/promotions',
    ),
    ClassTeacherModule(
      id: 'analytics',
      title: 'Class analytics',
      subtitle: 'Academic, attendance & discipline trends',
      icon: Icons.analytics_outlined,
      route: '/class-teacher/analytics',
    ),
    ClassTeacherModule(
      id: 'necta-results',
      title: 'NECTA results',
      subtitle: 'Official national exam results & analytics',
      icon: Icons.verified_outlined,
      route: '/necta-results',
    ),
  ];

  static ClassTeacherModule? byRoute(String path) {
    for (final m in all) {
      if (path == m.route || path.startsWith('${m.route}/')) return m;
    }
    return null;
  }
}
