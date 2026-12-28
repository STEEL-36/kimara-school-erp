import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedAcademicStaffModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'hod-marks' => l10n.marksApprovalHodTitle,
      _ => id,
    };

String localizedAcademicStaffModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'hod-marks' => l10n.marksApprovalHodSubtitle,
      _ => '',
    };
