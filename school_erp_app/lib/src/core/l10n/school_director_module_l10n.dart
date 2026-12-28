import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedSchoolDirectorModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'approvals' => l10n.sdModApprovalsTitle,
      'analytics' => l10n.sdModAnalyticsTitle,
      'departments' => l10n.sdModDepartmentsTitle,
      'communications' => l10n.communicationCenterTitle,
      'strategic-planning' => l10n.sdModStrategicTitle,
      'risk-compliance' => l10n.sdModRiskTitle,
      'admissions' => l10n.sdModAdmissionsTitle,
      'reports' => l10n.sdModReportsTitle,
      'audit' => l10n.hmAuditLogs,
      _ => id,
    };

String localizedSchoolDirectorModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'approvals' => l10n.sdModApprovalsSubtitle,
      'analytics' => l10n.sdModAnalyticsSubtitle,
      'departments' => l10n.sdModDepartmentsSubtitle,
      'communications' => l10n.sdModCommunicationsSubtitle,
      'strategic-planning' => l10n.sdModStrategicSubtitle,
      'risk-compliance' => l10n.sdModRiskSubtitle,
      'admissions' => l10n.sdModAdmissionsSubtitle,
      'reports' => l10n.sdModReportsSubtitle,
      'audit' => l10n.sdModAuditSubtitle,
      _ => '',
    };
