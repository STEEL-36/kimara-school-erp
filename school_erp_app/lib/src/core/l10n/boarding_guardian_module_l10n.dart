import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedBoardingGuardianModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'pending' => l10n.bgModPendingTitle,
      'students' => l10n.bgModStudentsTitle,
      'attendance' => l10n.bgModAttendanceTitle,
      'welfare' => l10n.bgModWelfareTitle,
      'health' => l10n.bgModHealthTitle,
      'discipline' => l10n.bgModDisciplineTitle,
      'inspection' => l10n.bgModInspectionTitle,
      'leave' => l10n.bgModLeaveTitle,
      'visitors' => l10n.bgModVisitorsTitle,
      'maintenance' => l10n.bgModMaintenanceTitle,
      'reports' => l10n.bgModReportsTitle,
      _ => id,
    };

String localizedBoardingGuardianModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'pending' => l10n.bgModPendingSubtitle,
      'students' => l10n.bgModStudentsSubtitle,
      'attendance' => l10n.bgModAttendanceSubtitle,
      'welfare' => l10n.bgModWelfareSubtitle,
      'health' => l10n.bgModHealthSubtitle,
      'discipline' => l10n.bgModDisciplineSubtitle,
      'inspection' => l10n.bgModInspectionSubtitle,
      'leave' => l10n.bgModLeaveSubtitle,
      'visitors' => l10n.bgModVisitorsSubtitle,
      'maintenance' => l10n.bgModMaintenanceSubtitle,
      'reports' => l10n.bgModReportsSubtitle,
      _ => '',
    };
