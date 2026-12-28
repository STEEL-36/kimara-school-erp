import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_nurse_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/school_nurse/config/school_nurse_modules.dart';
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

class SchoolNurseDashboardPage extends ConsumerWidget {
  const SchoolNurseDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(schoolNurseDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.snurDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.hmSupSchoolNurseTitle,
        subtitle: l10n.snurLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupSchoolNurseTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolNurseDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final ops = data['dailyOperations'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupSchoolNurseTitle,
          subtitle: l10n.snurDashboardSubtitle,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/school-nurse'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.financeWelcome(firstName),
                message: l10n.snurWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.snurDailyOperations,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.snurKpiInClinic, '${ops['studentsInClinic'] ?? '—'}', Icons.medical_information_outlined, SisTheme.primary),
                _Kpi(l10n.snurKpiInSickBay, '${ops['studentsInSickBay'] ?? '—'}', Icons.single_bed_outlined, AppColors.warning),
                _Kpi(l10n.snurKpiFirstAidCases, '${ops['firstAidCases'] ?? '—'}', Icons.healing_outlined, AppColors.success),
                _Kpi(l10n.snurKpiMedicationDue, '${ops['medicationDue'] ?? '—'}', Icons.medication_liquid_outlined, AppColors.info),
                _Kpi(l10n.snurKpiDoctorReview, '${ops['pendingDoctorReview'] ?? '—'}', Icons.pending_actions_outlined, AppColors.secondary),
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
                  _QuickLink(icon: Icons.medical_information_outlined, label: l10n.snurQuickRegisterVisit, route: '/school-nurse/visits'),
                  _QuickLink(icon: Icons.single_bed_outlined, label: l10n.snurQuickAdmitSickBay, route: '/school-nurse/sick-bay'),
                  _QuickLink(icon: Icons.medication_liquid_outlined, label: l10n.snurQuickAdministerMedication, route: '/school-nurse/medication'),
                  _QuickLink(icon: Icons.today_outlined, label: l10n.snurQuickDailyLog, route: '/school-nurse/daily-log'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SchoolNurseModules.all
                    .map(
                      (m) => (
                        label: localizedSchoolNurseModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSchoolNurseModuleSubtitle(l10n, m.id),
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
  const _KpiGrid({required this.items});
  final List<_Kpi> items;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth > 960 ? 3 : 2;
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
