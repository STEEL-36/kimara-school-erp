import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/hr/presentation/widgets/hr_view_toggle.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class HrDashboardPage extends ConsumerWidget {
  const HrDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(hrDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? context.l10n.navHr;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.hrdashHumanResources,
        subtitle: context.l10n.hrdashLoadingOverview,
        actions: const [HrViewToggle()],
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.hrdashHumanResources,
        showBack: false,
        actions: const [HrViewToggle()],
        child: ErpEmptyState(
          title: context.l10n.hrdashCouldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(hrDashboardProvider),
            child: Text(context.l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final attendance = data['attendanceToday'] as Map<String, dynamic>? ?? {};
        final payroll = data['latestPayroll'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: context.l10n.hrdashHumanResources,
          subtitle: context.l10n.hrHubSubtitle,
          scrollBody: true,
          actions: const [
            HrViewToggle(),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: context.l10n.hrdashWelcome(firstName),
                message: context.l10n.hrdashWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                context.l10n.hrdashWorkforceOverview,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.sisTextPrimary,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(context.l10n.hrdashTotalEmployees, '${data['totalEmployees'] ?? '—'}', Icons.groups_outlined, SisTheme.primary),
                _Kpi(context.l10n.soActive, '${data['activeEmployees'] ?? '—'}', Icons.badge_outlined, AppColors.success),
                _Kpi(context.l10n.hrdashOnLeave, '${data['onLeave'] ?? '—'}', Icons.beach_access_outlined, AppColors.info),
                _Kpi(context.l10n.hrdashPendingLeave, '${data['pendingLeaveRequests'] ?? '—'}', Icons.pending_actions_outlined, AppColors.warning),
                _Kpi(context.l10n.hrdashContractsExpiring, '${data['contractsExpiring'] ?? '—'}', Icons.event_busy_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                context.l10n.hrdashToday,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.sisTextPrimary,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(
                compact: true,
                items: [
                  _Kpi(context.l10n.hrdashAttendanceRecords, '${attendance['records'] ?? '—'}', Icons.fact_check_outlined, AppColors.info),
                  _Kpi(context.l10n.hrdashPresent, '${attendance['present'] ?? '—'}', Icons.check_circle_outline, AppColors.success),
                  if (payroll.isNotEmpty)
                    _Kpi(
                      context.l10n.hrdashLatestPayroll,
                      payroll['periodLabel']?.toString() ?? '—',
                      Icons.payments_outlined,
                      AppColors.secondary,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: context.l10n.hrdashQuickActions,
                child: Column(
                  children: [
                    _QuickLink(icon: Icons.person_add_alt_1_outlined, label: context.l10n.hrAddEmployee, route: '/hr/employees/new'),
                    _QuickLink(icon: Icons.upload_file_outlined, label: context.l10n.batchRegistration, route: '/hr/employees/batch'),
                    _QuickLink(icon: Icons.beach_access_outlined, label: context.l10n.hrdashReviewLeaveRequests, route: '/hr/leave'),
                    _QuickLink(icon: Icons.schedule_outlined, label: context.l10n.hrdashRecordAttendance, route: '/hr/attendance'),
                    _QuickLink(icon: Icons.payments_outlined, label: context.l10n.hrdashRunPayroll, route: '/hr/payroll'),
                  ],
                ),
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
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final cols = compact ? (c.maxWidth > 720 ? 4 : 2) : (c.maxWidth > 960 ? 3 : 2);
          final w = (c.maxWidth - AppSpacing.md * (cols - 1)) / cols;
          return Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: items
                .map(
                  (k) => SizedBox(
                    width: w,
                    child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color),
                  ),
                )
                .toList(),
          );
        },
      );
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: context.sisPrimary),
        title: Text(label),
        trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
        onTap: () => context.go(route),
      );
}
