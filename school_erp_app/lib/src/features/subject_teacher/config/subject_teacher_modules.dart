import 'package:flutter/material.dart';

class SubjectTeacherModule {
  const SubjectTeacherModule({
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

abstract final class SubjectTeacherModules {
  static const all = [
    SubjectTeacherModule(
      id: 'timetable',
      title: 'My timetable',
      subtitle: 'Weekly teaching schedule & rooms',
      icon: Icons.calendar_view_week_outlined,
      route: '/subject-teacher/timetable',
    ),
    SubjectTeacherModule(
      id: 'assignments',
      title: 'Subject assignments',
      subtitle: 'Assigned subjects, classes & load',
      icon: Icons.assignment_ind_outlined,
      route: '/subject-teacher/assignments',
    ),
    SubjectTeacherModule(
      id: 'attendance',
      title: 'Subject attendance',
      subtitle: 'Per-lesson present, absent, late',
      icon: Icons.event_available_outlined,
      route: '/subject-teacher/attendance',
    ),
    SubjectTeacherModule(
      id: 'marks',
      title: 'Marks entry',
      subtitle: 'Bulk entry & submit for approval',
      icon: Icons.edit_note_outlined,
      route: '/subject-teacher/marks',
    ),
    SubjectTeacherModule(
      id: 'assessments',
      title: 'Assessments',
      subtitle: 'CA, quizzes, tests & exams',
      icon: Icons.quiz_outlined,
      route: '/subject-teacher/assessments',
    ),
    SubjectTeacherModule(
      id: 'remarks',
      title: 'Report card remarks',
      subtitle: 'Subject comments for report cards',
      icon: Icons.rate_review_outlined,
      route: '/subject-teacher/remarks',
    ),
    SubjectTeacherModule(
      id: 'homework',
      title: 'Assignments',
      subtitle: 'Homework, classwork & projects',
      icon: Icons.assignment_outlined,
      route: '/subject-teacher/homework',
    ),
    SubjectTeacherModule(
      id: 'lessons',
      title: 'Lesson planning',
      subtitle: 'Scheme of work & lesson plans',
      icon: Icons.menu_book_outlined,
      route: '/subject-teacher/lessons',
    ),
    SubjectTeacherModule(
      id: 'syllabus',
      title: 'Syllabus coverage',
      subtitle: 'Track topics covered & reports',
      icon: Icons.checklist_outlined,
      route: '/subject-teacher/syllabus',
    ),
    SubjectTeacherModule(
      id: 'diary',
      title: 'Teaching diary',
      subtitle: 'Log lessons taught each day',
      icon: Icons.today_outlined,
      route: '/subject-teacher/diary',
    ),
    SubjectTeacherModule(
      id: 'students',
      title: 'Student records',
      subtitle: 'Subject marks, attendance & progress',
      icon: Icons.school_outlined,
      route: '/subject-teacher/students',
    ),
    SubjectTeacherModule(
      id: 'parents',
      title: 'Parent communication',
      subtitle: 'SMS, email & app notices to parents',
      icon: Icons.family_restroom_outlined,
      route: '/subject-teacher/parents',
    ),
    SubjectTeacherModule(
      id: 'discipline',
      title: 'Discipline referrals',
      subtitle: 'Report misconduct during lessons',
      icon: Icons.gavel_outlined,
      route: '/subject-teacher/discipline',
    ),
    SubjectTeacherModule(
      id: 'student-leave',
      title: 'Student leave',
      subtitle: 'View approved leave for your classes',
      icon: Icons.event_busy_outlined,
      route: '/subject-teacher/student-leave',
    ),
    SubjectTeacherModule(
      id: 'materials',
      title: 'Learning materials',
      subtitle: 'Notes, PDFs, worksheets & videos',
      icon: Icons.folder_outlined,
      route: '/subject-teacher/materials',
    ),
    SubjectTeacherModule(
      id: 'analytics',
      title: 'Subject analytics',
      subtitle: 'Performance, grades & trends',
      icon: Icons.insights_outlined,
      route: '/subject-teacher/analytics',
    ),
    SubjectTeacherModule(
      id: 'exams',
      title: 'Exam monitoring',
      subtitle: 'Timetables & submit exam marks',
      icon: Icons.event_note_outlined,
      route: '/subject-teacher/exams',
    ),
    SubjectTeacherModule(
      id: 'communication',
      title: 'Notices & alerts',
      subtitle: 'School-wide notices & announcements',
      icon: Icons.campaign_outlined,
      route: '/subject-teacher/communication',
    ),
    SubjectTeacherModule(
      id: 'reports',
      title: 'Reports',
      subtitle: 'Subject & student performance reports',
      icon: Icons.assessment_outlined,
      route: '/subject-teacher/reports',
    ),
    SubjectTeacherModule(
      id: 'necta-results',
      title: 'NECTA results',
      subtitle: 'Official national exam results & analytics',
      icon: Icons.verified_outlined,
      route: '/necta-results',
    ),
  ];
}
