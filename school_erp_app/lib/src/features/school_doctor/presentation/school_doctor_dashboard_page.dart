import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_doctor_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/school_doctor/config/school_doctor_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class SchoolDoctorDashboardPage extends ConsumerWidget {
  const SchoolDoctorDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(schoolDoctorDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.sdocDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.hmSupSchoolDoctorTitle,
        subtitle: l10n.sdocLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupSchoolDoctorTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolDoctorDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final stats = data['healthStatistics'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupSchoolDoctorTitle,
          subtitle: l10n.sdocDashboardSubtitle,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/school-doctor'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.sdocWelcomeGreeting(firstName),
                message: l10n.sdocWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.sdocHealthStatistics,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.sdocKpiClinicVisitsToday, '${stats['clinicVisitsToday'] ?? '—'}', Icons.medical_services_outlined, SisTheme.primary),
                _Kpi(l10n.sdocKpiEmergencyCases, '${stats['emergencyCases'] ?? '—'}', Icons.emergency_outlined, AppColors.secondary),
                _Kpi(l10n.sdocKpiUnderObservation, '${stats['studentsUnderObservation'] ?? '—'}', Icons.single_bed_outlined, AppColors.warning),
                _Kpi(l10n.sdocKpiPendingReferrals, '${stats['hospitalReferrals'] ?? '—'}', Icons.local_hospital_outlined, AppColors.info),
                _Kpi(l10n.sdocKpiMedicalLeave, '${stats['medicalLeaveRequests'] ?? '—'}', Icons.event_busy_outlined, AppColors.success),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.health,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.doDailyWorkflow,
                child: Column(children: [
                  _QuickLink(icon: Icons.medical_services_outlined, label: l10n.sdocQuickReviewCases, route: '/school-doctor/visits'),
                  _QuickLink(icon: Icons.local_hospital_outlined, label: l10n.sdocQuickApproveReferrals, route: '/school-doctor/referrals'),
                  _QuickLink(icon: Icons.event_busy_outlined, label: l10n.sdocQuickApproveLeave, route: '/school-doctor/medical-leave'),
                  _QuickLink(icon: Icons.emergency_outlined, label: l10n.sdocQuickCheckEmergencies, route: '/school-doctor/emergencies'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SchoolDoctorModules.all
                    .map(
                      (m) => (
                        label: localizedSchoolDoctorModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSchoolDoctorModuleSubtitle(l10n, m.id),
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
  const _KpiGrid({required this.items}) : compact = false;
  final List<_Kpi> items;
  final bool compact;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = compact ? (c.maxWidth > 720 ? 4 : 2) : (c.maxWidth > 960 ? 3 : 2);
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
