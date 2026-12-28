import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedPrintingOfficerModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'queue' => l10n.poModQueueTitle,
      'printers' => l10n.poModPrintersTitle,
      'inventory' => l10n.poModInventoryTitle,
      'scanning' => l10n.poModScanningTitle,
      'logs' => l10n.poModLogsTitle,
      'reports' => l10n.poModReportsTitle,
      _ => id,
    };

String localizedPrintingOfficerModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'queue' => l10n.poModQueueSubtitle,
      'printers' => l10n.poModPrintersSubtitle,
      'inventory' => l10n.poModInventorySubtitle,
      'scanning' => l10n.poModScanningSubtitle,
      'logs' => l10n.poModLogsSubtitle,
      'reports' => l10n.poModReportsSubtitle,
      _ => '',
    };
