import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedDisciplineOfficerModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'cases' => l10n.hmDisciplineCases,
      'investigations' => l10n.doModInvestigationsTitle,
      'behavior' => l10n.doModBehaviorTitle,
      'warnings' => l10n.doModWarningsTitle,
      'suspensions' => l10n.doModSuspensionsTitle,
      'expulsions' => l10n.doModExpulsionsTitle,
      'referrals' => l10n.doModReferralsTitle,
      'communications' => l10n.hmParentCommunication,
      'positive' => l10n.doModPositiveTitle,
      'rules' => l10n.doModRulesTitle,
      'reports' => l10n.hmDisciplineReports,
      _ => id,
    };

String localizedDisciplineOfficerModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'cases' => l10n.doModCasesSubtitle,
      'investigations' => l10n.doModInvestigationsSubtitle,
      'behavior' => l10n.doModBehaviorSubtitle,
      'warnings' => l10n.doModWarningsSubtitle,
      'suspensions' => l10n.doModSuspensionsSubtitle,
      'expulsions' => l10n.doModExpulsionsSubtitle,
      'referrals' => l10n.doModReferralsSubtitle,
      'communications' => l10n.doModCommunicationsSubtitle,
      'positive' => l10n.doModPositiveSubtitle,
      'rules' => l10n.doModRulesSubtitle,
      'reports' => l10n.doModReportsSubtitle,
      _ => '',
    };
