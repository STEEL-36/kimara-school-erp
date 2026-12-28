import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedDriverModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'vehicle' => l10n.drvModVehicleTitle,
      'route' => l10n.drvModRouteTitle,
      'inspection' => l10n.drvModInspectionTitle,
      'passengers' => l10n.drvModPassengersTitle,
      'trip' => l10n.drvModTripTitle,
      'fuel' => l10n.drvModFuelTitle,
      'incidents' => l10n.drvModIncidentsTitle,
      'maintenance' => l10n.drvModMaintenanceTitle,
      'messages' => l10n.parentModMessagesTitle,
      'reports' => l10n.drvModReportsTitle,
      _ => id,
    };

String localizedDriverModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'vehicle' => l10n.drvModVehicleSubtitle,
      'route' => l10n.drvModRouteSubtitle,
      'inspection' => l10n.drvModInspectionSubtitle,
      'passengers' => l10n.drvModPassengersSubtitle,
      'trip' => l10n.drvModTripSubtitle,
      'fuel' => l10n.drvModFuelSubtitle,
      'incidents' => l10n.drvModIncidentsSubtitle,
      'maintenance' => l10n.drvModMaintenanceSubtitle,
      'messages' => l10n.drvModMessagesSubtitle,
      'reports' => l10n.drvModReportsSubtitle,
      _ => '',
    };

const driverInspectionCheckIds = [
  'engine',
  'brakes',
  'lights',
  'tires',
  'mirrors',
  'fuel',
  'firstAid',
  'fireExtinguisher',
];

String localizedDriverInspectionCheck(AppLocalizations l10n, String id) => switch (id) {
      'engine' => l10n.drvCheckEngine,
      'brakes' => l10n.drvCheckBrakes,
      'lights' => l10n.drvCheckLights,
      'tires' => l10n.drvCheckTires,
      'mirrors' => l10n.drvCheckMirrors,
      'fuel' => l10n.drvCheckFuelLevel,
      'firstAid' => l10n.drvCheckFirstAid,
      'fireExtinguisher' => l10n.drvCheckFireExtinguisher,
      _ => id,
    };
