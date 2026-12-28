import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedSecurityGuardModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'duty' => l10n.secGuardModDutyTitle,
      'visitors' => l10n.secGuardModVisitorsTitle,
      'student-exits' => l10n.secGuardModStudentExitsTitle,
      'vehicles' => l10n.secGuardModVehiclesTitle,
      'patrols' => l10n.secGuardModPatrolsTitle,
      'incidents' => l10n.secGuardModIncidentsTitle,
      'emergencies' => l10n.secGuardModEmergenciesTitle,
      'missing-students' => l10n.secGuardModMissingStudentsTitle,
      'lost-found' => l10n.secGuardModLostFoundTitle,
      'equipment' => l10n.secGuardModEquipmentTitle,
      'comms' => l10n.secGuardModCommsTitle,
      'reports' => l10n.secGuardModReportsTitle,
      _ => id,
    };

String localizedSecurityGuardModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'duty' => l10n.secGuardModDutySubtitle,
      'visitors' => l10n.secGuardModVisitorsSubtitle,
      'student-exits' => l10n.secGuardModStudentExitsSubtitle,
      'vehicles' => l10n.secGuardModVehiclesSubtitle,
      'patrols' => l10n.secGuardModPatrolsSubtitle,
      'incidents' => l10n.secGuardModIncidentsSubtitle,
      'emergencies' => l10n.secGuardModEmergenciesSubtitle,
      'missing-students' => l10n.secGuardModMissingStudentsSubtitle,
      'lost-found' => l10n.secGuardModLostFoundSubtitle,
      'equipment' => l10n.secGuardModEquipmentSubtitle,
      'comms' => l10n.secGuardModCommsSubtitle,
      'reports' => l10n.secGuardModReportsSubtitle,
      _ => '',
    };
