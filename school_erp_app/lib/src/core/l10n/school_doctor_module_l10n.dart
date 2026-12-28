import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedSchoolDoctorModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'profiles' => l10n.sdocModProfilesTitle,
      'visits' => l10n.sdocModVisitsTitle,
      'sickbay' => l10n.sdocModSickBayTitle,
      'referrals' => l10n.sdocModReferralsTitle,
      'leave' => l10n.sdocModLeaveTitle,
      'medication' => l10n.sdocModMedicationTitle,
      'emergencies' => l10n.sdocModEmergenciesTitle,
      'screenings' => l10n.sdocModScreeningsTitle,
      'chronic' => l10n.sdocModChronicTitle,
      'sports' => l10n.sdocModSportsTitle,
      'comms' => l10n.sdocModCommsTitle,
      'reports' => l10n.sdocModReportsTitle,
      _ => id,
    };

String localizedSchoolDoctorModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'profiles' => l10n.sdocModProfilesSubtitle,
      'visits' => l10n.sdocModVisitsSubtitle,
      'sickbay' => l10n.sdocModSickBaySubtitle,
      'referrals' => l10n.sdocModReferralsSubtitle,
      'leave' => l10n.sdocModLeaveSubtitle,
      'medication' => l10n.sdocModMedicationSubtitle,
      'emergencies' => l10n.sdocModEmergenciesSubtitle,
      'screenings' => l10n.sdocModScreeningsSubtitle,
      'chronic' => l10n.sdocModChronicSubtitle,
      'sports' => l10n.sdocModSportsSubtitle,
      'comms' => l10n.sdocModCommsSubtitle,
      'reports' => l10n.sdocModReportsSubtitle,
      _ => '',
    };
