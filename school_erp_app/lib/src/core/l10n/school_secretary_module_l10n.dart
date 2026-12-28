import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedSchoolSecretaryModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'students' => l10n.ssModStudentsTitle,
      'staff' => l10n.ssModStaffTitle,
      'correspondence' => l10n.ssModCorrespondenceTitle,
      'meetings' => l10n.ssModMeetingsTitle,
      'visitors' => l10n.ssModVisitorsTitle,
      'documents' => l10n.ssModDocumentsTitle,
      'certificates' => l10n.ssModCertificatesTitle,
      'communications' => l10n.ssModCommunicationsTitle,
      'admissions' => l10n.ssModAdmissionsTitle,
      'reports' => l10n.ssModReportsTitle,
      _ => id,
    };

String localizedSchoolSecretaryModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'students' => l10n.ssModStudentsSubtitle,
      'staff' => l10n.ssModStaffSubtitle,
      'correspondence' => l10n.ssModCorrespondenceSubtitle,
      'meetings' => l10n.ssModMeetingsSubtitle,
      'visitors' => l10n.ssModVisitorsSubtitle,
      'documents' => l10n.ssModDocumentsSubtitle,
      'certificates' => l10n.ssModCertificatesSubtitle,
      'communications' => l10n.ssModCommunicationsSubtitle,
      'admissions' => l10n.ssModAdmissionsSubtitle,
      'reports' => l10n.ssModReportsSubtitle,
      _ => '',
    };
