import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class AccountsStaffDashboardPage extends ConsumerWidget {
  const AccountsStaffDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(accountsStaffDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.financeAccountsDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.financeAccountsTitle,
        subtitle: l10n.financeLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.financeAccountsTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.financeCouldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(accountsStaffDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) {
        final finance = data['financeSummary'] as Map<String, dynamic>? ?? {};
        final pending = data['pendingApprovals'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.financeAccountsTitle,
          subtitle: l10n.financeAccountsSubtitle,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/finance'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.financeWelcome(firstName),
                message: l10n.financeWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.financeSummaryTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, c) {
                  final w = (c.maxWidth - AppSpacing.md * 2) / 3;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      SizedBox(width: w, child: ErpStatCard(label: l10n.financeOutstandingFees, value: '${finance['feeBalanceTzs'] ?? '—'} TZS', icon: Icons.account_balance_wallet_outlined, accentColor: AppColors.warning)),
                      SizedBox(width: w, child: ErpStatCard(label: l10n.financeDefaulters, value: '${finance['feeDefaulters'] ?? '—'}', icon: Icons.warning_amber_outlined, accentColor: AppColors.danger)),
                      SizedBox(width: w, child: ErpStatCard(label: l10n.financeTotalStudents, value: '${finance['totalStudents'] ?? '—'}', icon: Icons.groups_outlined, accentColor: AppColors.info)),
                    ],
                  );
                },
              ),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.finance,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.financePendingApprovals,
                subtitle: l10n.financePendingApprovalsSubtitle,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: context.sisPrimaryContainer,
                    child: Icon(Icons.how_to_reg_outlined, size: 18, color: context.sisPrimary),
                  ),
                  title: Text(l10n.financePendingFeeAssignment),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(label: Text('${pending['pendingAdmissions'] ?? 0}'), visualDensity: VisualDensity.compact),
                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: context.sisTextSecondary),
                    ],
                  ),
                  onTap: () => context.go('/finance/pending-admissions'),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.financeDailyWorkflow,
                child: Column(
                  children: [
                    _QuickLink(icon: Icons.how_to_reg_outlined, label: l10n.financeAssignFeesToNewStudents, route: '/finance/pending-admissions'),
                    _QuickLink(icon: Icons.payments_outlined, label: l10n.financeCollectionAndInvoices, route: '/finance/invoices'),
                    _QuickLink(icon: Icons.point_of_sale_outlined, label: l10n.financeRecordPayment, route: '/finance/payments'),
                    _QuickLink(icon: Icons.category_outlined, label: l10n.financeFeeCategories, route: '/finance/categories'),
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

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.sisPrimary),
      title: Text(label),
      trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
      onTap: () => context.go(route),
    );
  }
}
