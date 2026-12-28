import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedSchoolNurseModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'visits' => l10n.snurModVisitsTitle,
      'sickbay' => l10n.snurModSickBayTitle,
      'medication' => l10n.snurModMedicationTitle,
      'profiles' => l10n.snurModProfilesTitle,
      'referrals' => l10n.snurModReferralsTitle,
      'leave' => l10n.snurModLeaveTitle,
      'chronic' => l10n.snurModChronicTitle,
      'emergencies' => l10n.snurModEmergenciesTitle,
      'comms' => l10n.snurModCommsTitle,
      'daily' => l10n.snurModDailyTitle,
      _ => id,
    };

String localizedSchoolNurseModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'visits' => l10n.snurModVisitsSubtitle,
      'sickbay' => l10n.snurModSickBaySubtitle,
      'medication' => l10n.snurModMedicationSubtitle,
      'profiles' => l10n.snurModProfilesSubtitle,
      'referrals' => l10n.snurModReferralsSubtitle,
      'leave' => l10n.snurModLeaveSubtitle,
      'chronic' => l10n.snurModChronicSubtitle,
      'emergencies' => l10n.snurModEmergenciesSubtitle,
      'comms' => l10n.snurModCommsSubtitle,
      'daily' => l10n.snurModDailySubtitle,
      _ => '',
    };
