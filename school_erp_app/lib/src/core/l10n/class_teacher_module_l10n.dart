import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedClassTeacherModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'students' => l10n.classTeacherStudentsTitle,
      'leave' => l10n.classTeacherLeaveTitle,
      'attendance' => l10n.classTeacherDailyAttendance,
      'academic' => l10n.classTeacherAcademicMonitoring,
      'remarks' => l10n.classTeacherRemarksTitle,
      'discipline' => l10n.classTeacherDisciplineTitle,
      'parents' => l10n.classTeacherParentCommunicationTitle,
      'welfare' => l10n.classTeacherStudentWelfareTitle,
      'exams' => l10n.classTeacherExamMonitoringTitle,
      'promotions' => l10n.classTeacherPromotionRecommendations,
      'analytics' => l10n.classTeacherAnalyticsTitle,
      _ => id,
    };

String localizedClassTeacherModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'students' => l10n.classTeacherViewOnlyProfiles,
      'leave' => l10n.classTeacherLeaveSubtitle,
      'attendance' => l10n.classTeacherDailyAttendanceSubtitle,
      'academic' => l10n.classTeacherAcademicMonitoringSubtitle,
      'remarks' => l10n.classTeacherRemarksSubtitle,
      'discipline' => l10n.classTeacherDisciplineSubtitle,
      'parents' => l10n.classTeacherParentCommunicationSubtitle,
      'welfare' => l10n.classTeacherStudentWelfareSubtitle,
      'exams' => l10n.subjectTeacherExamMonitoringSubtitle,
      'promotions' => l10n.classTeacherPromotionRecommendationsSubtitle,
      'analytics' => l10n.classTeacherAnalyticsSubtitle,
      _ => '',
    };
