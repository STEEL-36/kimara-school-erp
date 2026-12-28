import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/discipline_officer_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/discipline_officer/config/discipline_officer_modules.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/widgets/discipline_officer_view_toggle.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class DisciplineOfficerDashboardPage extends ConsumerWidget {
  const DisciplineOfficerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(disciplineOfficerDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.doDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.doHubTitle,
        subtitle: l10n.doLoadingOverview,
        actions: const [DisciplineOfficerViewToggle()],
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.doHubTitle,
        showBack: false,
        actions: const [DisciplineOfficerViewToggle()],
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(disciplineOfficerDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final overview = data['disciplineOverview'] as Map<String, dynamic>? ?? {};
        final stats = data['incidentStatistics'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.doHubTitle,
          subtitle: l10n.doDashboardSubtitle,
          scrollBody: true,
          actions: const [DisciplineOfficerViewToggle()],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.doWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.doOverviewTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.doActiveCases, '${overview['totalActiveCases'] ?? '—'}', Icons.folder_open_outlined, AppColors.warning),
                _Kpi(l10n.doOpenedThisTerm, '${overview['casesOpenedThisTerm'] ?? '—'}', Icons.add_circle_outline, SisTheme.primary),
                _Kpi(l10n.doClosedThisTerm, '${overview['casesClosedThisTerm'] ?? '—'}', Icons.check_circle_outline, AppColors.success),
                _Kpi(l10n.doUnderWarning, '${overview['studentsUnderWarning'] ?? '—'}', Icons.warning_amber_outlined, AppColors.info),
                _Kpi(l10n.doUnderSuspension, '${overview['studentsUnderSuspension'] ?? '—'}', Icons.block_outlined, AppColors.secondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.doIncidentStatistics, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.doFighting, '${stats['fightingCases'] ?? '—'}', Icons.sports_mma_outlined, AppColors.warning),
                _Kpi(l10n.doTruancy, '${stats['truancyCases'] ?? '—'}', Icons.directions_walk_outlined, AppColors.info),
                _Kpi(l10n.doBullying, '${stats['bullyingCases'] ?? '—'}', Icons.sentiment_dissatisfied_outlined, AppColors.secondary),
                _Kpi(l10n.doVandalism, '${stats['vandalismCases'] ?? '—'}', Icons.home_repair_service_outlined, AppColors.warning),
                _Kpi(l10n.doAcademicMisconduct, '${stats['academicMisconductCases'] ?? '—'}', Icons.quiz_outlined, SisTheme.primary),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.doDailyWorkflow,
                child: Column(children: [
                  _QuickLink(icon: Icons.folder_open_outlined, label: l10n.doQuickReviewIncidents, route: '/discipline-officer/cases'),
                  _QuickLink(icon: Icons.manage_search_outlined, label: l10n.doQuickFollowInvestigations, route: '/discipline-officer/investigations'),
                  _QuickLink(icon: Icons.sms_outlined, label: l10n.doQuickNotifyParents, route: '/discipline-officer/communications'),
                  _QuickLink(icon: Icons.assessment_outlined, label: l10n.doQuickGenerateReports, route: '/discipline-officer/reports'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: DisciplineOfficerModules.all
                    .map(
                      (m) => (
                        label: localizedDisciplineOfficerModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedDisciplineOfficerModuleSubtitle(l10n, m.id),
                      ),
                    )
                    .toList(),
                onModuleTap: (route) => context.go(route),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Kpi {
  const _Kpi(this.label, this.value, this.icon, this.color);
  final String label, value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.items, this.compact = false});
  final List<_Kpi> items;
  final bool compact;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = compact ? (c.maxWidth > 720 ? 3 : 2) : (c.maxWidth > 960 ? 3 : 2);
        final w = (c.maxWidth - AppSpacing.md * (cols - 1)) / cols;
        return Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: items.map((k) => SizedBox(width: w, child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color))).toList());
      });
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon, color: context.sisPrimary), title: Text(label), trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary), onTap: () => context.go(route));
}
