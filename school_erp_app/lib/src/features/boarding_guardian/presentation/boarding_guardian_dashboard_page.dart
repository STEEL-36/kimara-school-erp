import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/boarding_guardian_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/boarding_guardian/config/boarding_guardian_modules.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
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

class BoardingGuardianDashboardPage extends ConsumerWidget {
  const BoardingGuardianDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(boardingGuardianDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.hbDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.bgHeadRole, subtitle: l10n.bgLoadingAssignment, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.bgHeadRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(boardingGuardianDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(title: l10n.bgHeadRole, child: ErpEmptyState(title: l10n.bgNoAssignment, message: '${data['error']}', icon: Icons.night_shelter_outlined));
        }

        final assignment = data['assignment'] as Map<String, dynamic>? ?? {};
        final daily = data['dailySummary'] as Map<String, dynamic>? ?? {};
        final hostelName = assignment['hostelName'] as String? ?? l10n.bgAssignedHostelFallback;

        return ErpPageScaffold(
          title: l10n.bgHeadRole,
          subtitle: hostelName,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/boarding-guardian'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.bgWelcomeMessage(hostelName)),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.bgAssignedHostel, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.navBoarding, hostelName, Icons.night_shelter_outlined, SisTheme.primary),
                _Kpi(l10n.bgKpiStudents, '${assignment['totalStudentsUnderCare'] ?? '—'}', Icons.groups_outlined, AppColors.success),
                _Kpi(l10n.brdOccupied, '${assignment['occupiedBeds'] ?? '—'}', Icons.bed_outlined, AppColors.info),
                _Kpi(l10n.bgKpiVacant, '${assignment['vacantBeds'] ?? '—'}', Icons.event_seat_outlined, AppColors.secondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.bgTodaySummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.bgKpiPresent, '${daily['studentsPresent'] ?? '—'}', Icons.check_circle_outline, AppColors.success),
                _Kpi(l10n.brdAbsent, '${daily['studentsAbsent'] ?? '—'}', Icons.person_off_outlined, AppColors.warning),
                _Kpi(l10n.bgKpiOnLeave, '${daily['studentsOnLeave'] ?? '—'}', Icons.event_available_outlined, AppColors.info),
                _Kpi(l10n.hbKpiSick, '${daily['sickStudents'] ?? '—'}', Icons.local_hospital_outlined, AppColors.secondary),
                _Kpi(l10n.brdMissing, '${daily['missingStudents'] ?? '—'}', Icons.warning_amber_outlined, AppColors.warning),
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
                  _QuickLink(icon: Icons.fact_check_outlined, label: l10n.hbWorkflowMorningRollCall, route: '/boarding-guardian/attendance'),
                  _QuickLink(icon: Icons.favorite_outline, label: l10n.bgWorkflowWelfare, route: '/boarding-guardian/welfare'),
                  _QuickLink(icon: Icons.cleaning_services_outlined, label: l10n.bgWorkflowInspection, route: '/boarding-guardian/inspection'),
                  _QuickLink(icon: Icons.build_outlined, label: l10n.bgWorkflowMaintenance, route: '/boarding-guardian/maintenance'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: BoardingGuardianModules.all
                    .map(
                      (m) => (
                        label: localizedBoardingGuardianModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedBoardingGuardianModuleSubtitle(l10n, m.id),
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
        final cols = compact ? (c.maxWidth > 720 ? 3 : 2) : (c.maxWidth > 960 ? 4 : 2);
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
