import 'package:flutter/material.dart';

/// Academic Master workspace modules (teaching & learning only).
class AcademicMasterModule {
  const AcademicMasterModule({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    this.functions = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final List<String> functions;
}

abstract final class AcademicMasterModules {
  static const all = [
    AcademicMasterModule(
      id: 'leave',
      title: 'Leave escalations',
      subtitle: 'Review parent leave after class teacher',
      icon: Icons.event_busy_outlined,
      route: '/student-leave/pending',
      functions: ['Pending escalations', 'Approve or reject', 'Workflow audit'],
    ),
    AcademicMasterModule(
      id: 'students',
      title: 'Student academic management',
      subtitle: 'Profiles, placement, transfers, report cards',
      icon: Icons.school_outlined,
      route: '/academics/students',
      functions: ['Search & filter students', 'Class placement', 'Transfer stream/class', 'View report cards', 'Bulk assignment'],
    ),
    AcademicMasterModule(
      id: 'academic-year',
      title: 'Academic year & terms',
      subtitle: 'Years, terms, open/close/lock',
      icon: Icons.calendar_month_outlined,
      route: '/academics/academic-year',
      functions: ['Create academic year', 'Term management', 'Open / close / lock term'],
    ),
    AcademicMasterModule(
      id: 'curriculum',
      title: 'Curriculum & subjects',
      subtitle: 'Subjects, categories, compulsory/elective',
      icon: Icons.auto_stories_outlined,
      route: '/academics/curriculum',
      functions: ['Subject management', 'Subject assignment', 'Teacher workload', 'Coverage tracking'],
    ),
    AcademicMasterModule(
      id: 'teachers',
      title: 'Teacher allocation',
      subtitle: 'Subject-class assignment & syllabus',
      icon: Icons.person_search_outlined,
      route: '/academics/teachers',
      functions: ['Assign teacher to class', 'Teaching load', 'Syllabus completion', 'Coverage reports'],
    ),
    AcademicMasterModule(
      id: 'timetable',
      title: 'Timetable builder',
      subtitle: 'Class, teacher & room timetables',
      icon: Icons.schedule_outlined,
      route: '/academics/timetable-engine',
      functions: ['Build timetables', 'Conflict detection', 'Approval workflow', 'Publish'],
    ),
    AcademicMasterModule(
      id: 'examinations',
      title: 'Examination management',
      subtitle: 'Setup, scheduling, invigilation',
      icon: Icons.quiz_outlined,
      route: '/academics/examinations',
      functions: ['Create exams', 'Exam timetable', 'Invigilation schedule', 'Room allocation'],
    ),
    AcademicMasterModule(
      id: 'marks',
      title: 'Marks & approval',
      subtitle: 'Teacher → HOD → Academic Master',
      icon: Icons.fact_check_outlined,
      route: '/academics/marks',
      functions: ['View marks', 'Approve / reject', 'Lock marks', 'Validation rules'],
    ),
    AcademicMasterModule(
      id: 'grading',
      title: 'Grading schemes',
      subtitle: 'A–F school scales',
      icon: Icons.grade_outlined,
      route: '/academics/grading',
      functions: ['Create grading scheme', 'Class-specific schemes', 'Custom grade bands'],
    ),
    AcademicMasterModule(
      id: 'results',
      title: 'Result processing',
      subtitle: 'School rankings, GPA & remarks',
      icon: Icons.leaderboard_outlined,
      route: '/academics/results',
      functions: ['Generate results', 'Student rankings', 'Subject analysis', 'Teacher rankings'],
    ),
    AcademicMasterModule(
      id: 'necta-results',
      title: 'NECTA results',
      subtitle: 'Official national exam results & analytics',
      icon: Icons.verified_outlined,
      route: '/necta-results',
      functions: ['PSLE / SFNA / FTNA / CSEE / ACSEE', 'Center registration & CA', 'Import & view NECTA results'],
    ),
    AcademicMasterModule(
      id: 'report-cards',
      title: 'Report cards',
      subtitle: 'Generate & publish PDF/Excel',
      icon: Icons.description_outlined,
      route: '/academics/report-cards',
      functions: ['Student report cards', 'Class report books', 'Approval before publish'],
    ),
    AcademicMasterModule(
      id: 'promotions',
      title: 'Promotion management',
      subtitle: 'Automatic & manual promotion rules',
      icon: Icons.trending_up_outlined,
      route: '/academics/promotions',
      functions: ['Promotion criteria', 'Promote / repeat', 'Class teacher → AM → Principal'],
    ),
    AcademicMasterModule(
      id: 'alumni',
      title: 'Alumni & graduates',
      subtitle: 'Graduated and alumni student registry',
      icon: Icons.workspace_premium_outlined,
      route: '/academics/alumni',
      functions: ['View alumni', 'Graduation status', 'Historical records'],
    ),
    AcademicMasterModule(
      id: 'attendance',
      title: 'Attendance monitoring',
      subtitle: 'Student & teacher attendance',
      icon: Icons.event_available_outlined,
      route: '/academics/attendance/register',
      functions: ['Daily reports', 'Chronic absenteeism', 'Teacher attendance analytics'],
    ),
    AcademicMasterModule(
      id: 'analytics',
      title: 'Academic analytics',
      subtitle: 'Performance dashboards',
      icon: Icons.insights_outlined,
      route: '/academics/analytics',
      functions: ['Pass/fail trends', 'GPA trends', 'Class comparison', 'Subject analysis'],
    ),
    AcademicMasterModule(
      id: 'communications',
      title: 'Academic communications',
      subtitle: 'SMS, email, app, parent portal',
      icon: Icons.campaign_outlined,
      route: '/academics/communications',
      functions: ['Announcements', 'Exam schedules', 'Results notices', 'Promotion notices'],
    ),
    AcademicMasterModule(
      id: 'pending-admissions',
      title: 'Pending admissions',
      subtitle: 'Accept & assign class/stream',
      icon: Icons.how_to_reg_outlined,
      route: '/academics/pending-admissions',
      functions: ['Review new registrations', 'Assign class & stream'],
    ),
  ];

  static AcademicMasterModule? byRoute(String path) {
    for (final m in all) {
      if (path == m.route || path.startsWith('${m.route}/')) return m;
    }
    return null;
  }
}
