import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedHeadDriverModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'vehicles' => l10n.hdModVehiclesTitle,
      'maintenance' => l10n.hdModMaintenanceTitle,
      'drivers' => l10n.hdModDriversTitle,
      'routes' => l10n.hdModRoutesTitle,
      'students' => l10n.hdModStudentsTitle,
      'trips' => l10n.hdModTripsTitle,
      'fuel' => l10n.hdModFuelTitle,
      'incidents' => l10n.hdModIncidentsTitle,
      'compliance' => l10n.hdModComplianceTitle,
      'reports' => l10n.hdModReportsTitle,
      'communication' => l10n.hdModCommunicationTitle,
      'pending' => l10n.hdModPendingTitle,
      _ => id,
    };

String localizedHeadDriverModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'vehicles' => l10n.hdModVehiclesSubtitle,
      'maintenance' => l10n.hdModMaintenanceSubtitle,
      'drivers' => l10n.hdModDriversSubtitle,
      'routes' => l10n.hdModRoutesSubtitle,
      'students' => l10n.hdModStudentsSubtitle,
      'trips' => l10n.hdModTripsSubtitle,
      'fuel' => l10n.hdModFuelSubtitle,
      'incidents' => l10n.hdModIncidentsSubtitle,
      'compliance' => l10n.hdModComplianceSubtitle,
      'reports' => l10n.hdModReportsSubtitle,
      'communication' => l10n.hdModCommunicationSubtitle,
      'pending' => l10n.hdModPendingSubtitle,
      _ => '',
    };
