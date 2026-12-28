import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/administration/presentation/school_staff_accounts_page.dart';
import 'package:school_erp_app/src/features/administration/providers/school_admin_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// School admin monitoring workspace — system health, access governance, and oversight.
/// Operational modules are available only under support access when assisting staff.
class SchoolAdminHubPage extends ConsumerWidget {
  const SchoolAdminHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(schoolAdminOverviewProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? context.l10n.sahAdministratorFallback;

    return ErpPageScaffold(
      title: context.l10n.sahAdminConsoleTitle,
      subtitle: context.l10n.sahAdminConsoleSubtitle,
      scrollBody: false,
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.push('/school-admin/staff-accounts'),
          icon: const Icon(Icons.manage_accounts_outlined, size: 18),
          label: Text(context.l10n.sahStaffAccess),
        ),
      ],
      child: async.when(
        loading: () => const ErpListSkeleton(itemCount: 6),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.sahCouldNotLoadOverview,
          error: e,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolAdminOverviewProvider),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (data) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SisWelcomeBanner(
                  greeting: context.l10n.sahGoodDay(firstName),
                  message: context.l10n.sahWelcomeMessage,
                  trailing: _SystemHealthChip(data: data),
                ),
                const SizedBox(height: AppSpacing.lg),
                _InstitutionScopeBar(data: data),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 900;
                    final scorecard = _IdentityIntegrityScorecard(data: data);
                    final actions = _GovernanceQuickActions(data: data);
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: scorecard),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(flex: 2, child: actions),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        scorecard,
                        const SizedBox(height: AppSpacing.lg),
                        actions,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _AccessLifecyclePipeline(data: data),
                const SizedBox(height: AppSpacing.xl),
                _CompliancePostureStrip(data: data),
                const SizedBox(height: AppSpacing.xl),
                _AttentionPanel(data: data),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  context.l10n.sahOperationalSignalsTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.sisTextPrimary,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.l10n.sahOperationalSignalsSubtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.sisTextSecondary,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MonitoringKpiGrid(data: data),
                const SizedBox(height: AppSpacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 880;
                    final identity = _IdentityAccessPanel(data: data);
                    final oversight = _GovernancePanel();
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: identity),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(child: oversight),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        identity,
                        const SizedBox(height: AppSpacing.xl),
                        oversight,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                const _SupportAccessPanel(),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InstitutionScopeBar extends ConsumerWidget {
  const _InstitutionScopeBar({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = ref.watch(currentSchoolProvider);
    final branding = ref.watch(currentSchoolBrandingProvider);
    final name = branding?.displayAppName.isNotEmpty == true
        ? branding!.displayAppName
        : school?.name ?? context.l10n.sahInstitutionFallbackName;
    final logins = data['schoolLogins'] ?? 0;
    final active = data['activeLogins'] ?? logins;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.apartment_outlined, color: AppColors.seed, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  context.l10n.sahInstitutionScopeLine('$active', '${data['totalStudents'] ?? 0}'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.sisTextSecondary),
                ),
              ],
            ),
          ),
          Chip(
            avatar: const Icon(Icons.visibility_outlined, size: 16, color: AppColors.seed),
            label: Text(context.l10n.sahMonitorMode),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _IdentityIntegrityScorecard extends StatelessWidget {
  const _IdentityIntegrityScorecard({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final total = (data['totalEmployees'] as num? ?? data['hrEmployees'] as num? ?? 0).toInt();
    final linked = (data['linkedEmployees'] as num? ?? 0).toInt();
    final coverage = total > 0 ? ((linked / total) * 100).round() : 100;
    final pending = (data['pendingStaffLogins'] as num? ?? data['pendingProfileAssignments'] as num? ?? 0).toInt();
    final tempPwd = (data['tempPasswordPending'] as num? ?? 0).toInt();
    final unlinked = (data['unlinkedEmployees'] as num? ?? 0).toInt();

    return ErpSectionCard(
      title: context.l10n.sahIdentityIntegrityTitle,
      subtitle: context.l10n.sahIdentityIntegritySubtitle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth > 520 ? 4 : 2;
          final w = cols == 1 ? double.infinity : (constraints.maxWidth - AppSpacing.sm * (cols - 1)) / cols;
          final metrics = [
            _IntegrityMetric(
              label: context.l10n.sahHrLinkageLabel,
              value: '$coverage%',
              detail: context.l10n.sahLinkedOfEmployees('$linked', '$total'),
              color: coverage >= 90 ? AppColors.success : (coverage >= 70 ? AppColors.warning : AppColors.danger),
              icon: Icons.link,
            ),
            _IntegrityMetric(
              label: context.l10n.sahAwaitingLoginLabel,
              value: '$pending',
              detail: context.l10n.sahProvisionedInHrOnly,
              color: pending == 0 ? AppColors.success : AppColors.warning,
              icon: Icons.person_add_disabled_outlined,
            ),
            _IntegrityMetric(
              label: context.l10n.sahTempPasswordsLabel,
              value: '$tempPwd',
              detail: context.l10n.sahMustChangeOnSignIn,
              color: tempPwd == 0 ? AppColors.success : AppColors.warning,
              icon: Icons.lock_clock_outlined,
            ),
            _IntegrityMetric(
              label: context.l10n.sahUnlinkedRecordsLabel,
              value: '$unlinked',
              detail: context.l10n.sahNoSystemUserMapped,
              color: unlinked == 0 ? AppColors.success : AppColors.danger,
              icon: Icons.link_off_outlined,
            ),
          ];
          return Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: metrics.map((m) => SizedBox(width: w, child: m)).toList(),
          );
        },
      ),
    );
  }
}

class _IntegrityMetric extends StatelessWidget {
  const _IntegrityMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const Spacer(),
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(detail, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _GovernanceQuickActions extends StatelessWidget {
  const _GovernanceQuickActions({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.sahGovernanceActionsTitle,
      subtitle: context.l10n.sahGovernanceActionsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _QuickActionButton(
            icon: Icons.manage_accounts_outlined,
            label: context.l10n.sahStaffAccess,
            onTap: () => context.push('/school-admin/staff-accounts'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.history_outlined,
            label: context.l10n.sahAuditLog,
            onTap: () => context.push('/audit'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.assessment_outlined,
            label: context.l10n.sahComplianceReports,
            onTap: () => context.push('/reports'),
          ),
          const SizedBox(height: AppSpacing.sm),
          _QuickActionButton(
            icon: Icons.tune_outlined,
            label: context.l10n.sahWorkflowPolicy,
            onTap: () => context.push('/workflow/policy-settings'),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Align(alignment: Alignment.centerLeft, child: Text(label)),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
    );
  }
}

class _AccessLifecyclePipeline extends StatelessWidget {
  const _AccessLifecyclePipeline({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final stages = [
      (context.l10n.sahHrRecords, '${data['totalEmployees'] ?? data['hrEmployees'] ?? 0}', Icons.badge_outlined, AppColors.seed),
      (context.l10n.sahAwaitingLoginLabel, '${data['pendingStaffLogins'] ?? data['pendingProfileAssignments'] ?? 0}', Icons.hourglass_empty_outlined, AppColors.warning),
      (context.l10n.sahActiveLogins, '${data['activeLogins'] ?? data['schoolLogins'] ?? 0}', Icons.verified_user_outlined, AppColors.success),
      (context.l10n.sahTempPassword, '${data['tempPasswordPending'] ?? 0}', Icons.lock_reset_outlined, AppColors.warning),
    ];

    return ErpSectionCard(
      title: context.l10n.sahAccessLifecycleTitle,
      subtitle: context.l10n.sahAccessLifecycleSubtitle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 640) {
            return Column(
              children: stages.map((s) => _LifecycleStage(label: s.$1, count: s.$2, icon: s.$3, color: s.$4)).toList(),
            );
          }
          return Row(
            children: [
              for (var i = 0; i < stages.length; i++) ...[
                Expanded(
                  child: _LifecycleStage(
                    label: stages[i].$1,
                    count: stages[i].$2,
                    icon: stages[i].$3,
                    color: stages[i].$4,
                  ),
                ),
                if (i < stages.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.arrow_forward, size: 16, color: context.sisTextSecondary),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LifecycleStage extends StatelessWidget {
  const _LifecycleStage({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final String count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(count, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _CompliancePostureStrip extends StatelessWidget {
  const _CompliancePostureStrip({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final tempPwd = (data['tempPasswordPending'] as num? ?? 0).toInt();
    final pendingLogins = (data['pendingStaffLogins'] as num? ?? 0).toInt();
    final workflows = (data['pendingWorkflows'] as num? ?? 0).toInt();

    final items = [
      _PostureChip(
        label: context.l10n.sahIdentityProvisioning,
        ok: pendingLogins == 0,
        detail: pendingLogins == 0 ? context.l10n.sahAllHrStaffLinked : context.l10n.sahPendingCount('$pendingLogins'),
      ),
      _PostureChip(
        label: context.l10n.sahPasswordHygiene,
        ok: tempPwd == 0,
        detail: tempPwd == 0 ? context.l10n.sahNoTempPasswords : context.l10n.sahOutstandingCount('$tempPwd'),
      ),
      _PostureChip(
        label: context.l10n.sahWorkflowSla,
        ok: workflows <= 5,
        detail: workflows == 0 ? context.l10n.sahQueueClear : context.l10n.sahInBacklog('$workflows'),
      ),
      _PostureChip(label: context.l10n.sahAuditTrail, ok: true, detail: context.l10n.sahLoggingActive),
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: items,
    );
  }
}

class _PostureChip extends StatelessWidget {
  const _PostureChip({required this.label, required this.ok, required this.detail});

  final String label;
  final bool ok;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final color = ok ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.error_outline, size: 16, color: color),
          const SizedBox(width: 8),
          Text('$label · $detail', style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _SystemHealthChip extends StatelessWidget {
  const _SystemHealthChip({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final attention = _attentionCount(data);
    final (label, color, icon) = switch (attention) {
      0 => (context.l10n.sahAllClear, AppColors.success, Icons.check_circle_outline),
      <= 3 => (context.l10n.sahNeedsReview, AppColors.warning, Icons.info_outline),
      _ => (context.l10n.sahActionRequired, AppColors.danger, Icons.warning_amber_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

int _attentionCount(Map<String, dynamic> data) {
  var n = 0;
  n += (data['pendingStaffLogins'] as num? ?? 0).toInt();
  n += (data['tempPasswordPending'] as num? ?? 0).toInt();
  n += (data['pendingWorkflows'] as num? ?? 0).toInt();
  n += (data['pendingStudentLeaves'] as num? ?? 0).toInt();
  if ((data['feeDefaulters'] as num? ?? 0) > 0) n += 1;
  return n;
}

class _AttentionPanel extends StatelessWidget {
  const _AttentionPanel({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final items = <_AttentionItem>[
      if (((data['pendingStaffLogins'] as num?) ?? 0) > 0)
        _AttentionItem(
          title: context.l10n.sahStaffWithoutLogin('${data['pendingStaffLogins']}'),
          detail: context.l10n.sahHrRecordsNoLoginProfile,
          severity: _Severity.high,
          actionLabel: context.l10n.sahAssignAccess,
          route: '/school-admin/staff-accounts',
          icon: Icons.person_add_disabled_outlined,
        ),
      if (((data['tempPasswordPending'] as num?) ?? 0) > 0)
        _AttentionItem(
          title: context.l10n.sahAccountsOnTempPassword('${data['tempPasswordPending']}'),
          detail: context.l10n.sahStaffMustChangePassword,
          severity: _Severity.medium,
          actionLabel: context.l10n.sahReviewAccounts,
          route: '/school-admin/staff-accounts',
          icon: Icons.lock_clock_outlined,
        ),
      if (((data['pendingWorkflows'] as num?) ?? 0) > 0)
        _AttentionItem(
          title: context.l10n.sahWorkflowItemsPending('${data['pendingWorkflows']}'),
          detail: context.l10n.sahMonitorApprovalQueues,
          severity: _Severity.medium,
          actionLabel: context.l10n.sahViewQueue,
          route: '/workflow',
          icon: Icons.pending_actions_outlined,
        ),
      if (((data['pendingStudentLeaves'] as num?) ?? 0) > 0)
        _AttentionItem(
          title: context.l10n.sahStudentLeaveRequestsPending('${data['pendingStudentLeaves']}'),
          detail: context.l10n.sahAwaitingApprovalOperations,
          severity: _Severity.low,
          actionLabel: context.l10n.sahMonitor,
          route: '/workflow',
          icon: Icons.event_busy_outlined,
        ),
      if (((data['feeDefaulters'] as num?) ?? 0) > 0)
        _AttentionItem(
          title: context.l10n.sahFeeAccountsOutstanding('${data['feeDefaulters']}'),
          detail: context.l10n.sahFeeOutstandingDetail('${data['feeBalanceTzs'] ?? 0}'),
          severity: _Severity.low,
          actionLabel: context.l10n.sahViewReport,
          route: '/reports',
          icon: Icons.payments_outlined,
        ),
      if (((data['unlinkedEmployees'] as num?) ?? 0) > 0 &&
          ((data['pendingStaffLogins'] as num?) ?? 0) == 0)
        _AttentionItem(
          title: context.l10n.sahHrRecordsNotLinked('${data['unlinkedEmployees']}'),
          detail: context.l10n.sahVerifyEmployeeEmails,
          severity: _Severity.low,
          actionLabel: context.l10n.sahStaffAccess,
          route: '/school-admin/staff-accounts',
          icon: Icons.link_off_outlined,
        ),
    ];

    if (items.isEmpty) {
      return ErpSectionCard(
        title: context.l10n.sahAttentionQueueTitle,
        child: Row(
          children: [
            const Icon(Icons.verified_user_outlined, color: AppColors.success, size: 28),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                context.l10n.sahNoAttentionItemsMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    return ErpSectionCard(
      title: context.l10n.sahAttentionQueueCount('${items.length}'),
      subtitle: context.l10n.sahAttentionQueueSubtitle,
      child: Column(
        children: items
            .map(
              (item) => _AttentionTile(item: item),
            )
            .toList(),
      ),
    );
  }
}

enum _Severity { high, medium, low }

class _AttentionItem {
  const _AttentionItem({
    required this.title,
    required this.detail,
    required this.severity,
    required this.actionLabel,
    required this.route,
    required this.icon,
  });

  final String title;
  final String detail;
  final _Severity severity;
  final String actionLabel;
  final String route;
  final IconData icon;
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({required this.item});
  final _AttentionItem item;

  Color get _accent => switch (item.severity) {
        _Severity.high => AppColors.danger,
        _Severity.medium => AppColors.warning,
        _Severity.low => AppColors.seed,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: _accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: CircleAvatar(
            backgroundColor: _accent.withValues(alpha: 0.12),
            child: Icon(item.icon, color: _accent, size: 20),
          ),
          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(item.detail),
          trailing: TextButton(
            onPressed: () => context.push(item.route),
            child: Text(item.actionLabel),
          ),
        ),
      ),
    );
  }
}

class _MonitoringKpiGrid extends StatelessWidget {
  const _MonitoringKpiGrid({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth > 960 ? 4 : (constraints.maxWidth > 560 ? 2 : 1);
        final w = cols == 1 ? double.infinity : (constraints.maxWidth - AppSpacing.md * (cols - 1)) / cols;
        final cards = [
          ErpStatCard(
            label: context.l10n.sahEnrolledStudents,
            value: '${data['totalStudents'] ?? 0}',
            icon: Icons.school_outlined,
            accentColor: AppColors.seed,
          ),
          ErpStatCard(
            label: context.l10n.sahStaffOnSystem,
            value: '${data['linkedEmployees'] ?? 0} / ${data['totalEmployees'] ?? data['hrEmployees'] ?? 0}',
            icon: Icons.groups_outlined,
            accentColor: AppColors.seed,
            hint: context.l10n.sahAwaitingLoginCount('${data['pendingStaffLogins'] ?? data['pendingProfileAssignments'] ?? 0}'),
          ),
          ErpStatCard(
            label: context.l10n.sahActiveLogins,
            value: '${data['activeLogins'] ?? data['schoolLogins'] ?? 0}',
            icon: Icons.verified_user_outlined,
            accentColor: AppColors.success,
            hint: context.l10n.sahTempPasswordCount('${data['tempPasswordPending'] ?? 0}'),
          ),
          ErpStatCard(
            label: context.l10n.sahAttendanceToday,
            value: '${data['attendanceRate'] ?? 0}%',
            icon: Icons.fact_check_outlined,
            accentColor: AppColors.success,
          ),
          ErpStatCard(
            label: context.l10n.sahFeeExposure,
            value: '${data['feeBalanceTzs'] ?? 0} TZS',
            icon: Icons.account_balance_wallet_outlined,
            accentColor: AppColors.danger,
            hint: context.l10n.sahAccountsCount('${data['feeDefaulters'] ?? 0}'),
          ),
          ErpStatCard(
            label: context.l10n.sahWorkflowBacklog,
            value: '${data['pendingWorkflows'] ?? 0}',
            icon: Icons.hub_outlined,
            accentColor: AppColors.warning,
          ),
        ];
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: cards.map((c) => SizedBox(width: w, child: c)).toList(),
        );
      },
    );
  }
}

class _IdentityAccessPanel extends StatelessWidget {
  const _IdentityAccessPanel({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final recent = (data['recentLogins'] as List? ?? []).cast<Map<String, dynamic>>();
    return ErpSectionCard(
      title: context.l10n.sahIdentityAccessTitle,
      subtitle: context.l10n.sahIdentityAccessSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () => context.push('/school-admin/staff-accounts'),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(context.l10n.sahManageStaffAccounts),
          ),
          if ((data['pendingStaffLogins'] as num? ?? 0) > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            const PendingStaffLoginsSection(),
          ],
          if (recent.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.l10n.sahRecentSchoolLogins,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...recent.take(6).map(
                  (u) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.person_outline, size: 20),
                    title: Text(u['fullName'] as String? ?? ''),
                    subtitle: Text('${u['email']} · ${u['primaryRole'] ?? u['roles']?.first ?? ''}'),
                    trailing: u['mustChangePassword'] == true
                        ? Chip(
                            label: Text(context.l10n.sahTempPwdShort),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: AppColors.warning.withValues(alpha: 0.15),
                          )
                        : u['isActive'] == false
                            ? Chip(label: Text(context.l10n.sahInactive), visualDensity: VisualDensity.compact)
                            : null,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _GovernancePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.sahGovernanceAuditTitle,
      subtitle: context.l10n.sahGovernanceAuditSubtitle,
      child: Column(
        children: [
          _GovernanceTile(
            icon: Icons.history_outlined,
            title: context.l10n.sahAuditLog,
            subtitle: context.l10n.sahAuditLogSubtitle,
            onTap: () => context.push('/audit'),
          ),
          _GovernanceTile(
            icon: Icons.assessment_outlined,
            title: context.l10n.sahReports,
            subtitle: context.l10n.sahReportsSubtitle,
            onTap: () => context.push('/reports'),
          ),
          _GovernanceTile(
            icon: Icons.tune_outlined,
            title: context.l10n.sahWorkflowPolicy,
            subtitle: context.l10n.sahWorkflowPolicySubtitle,
            onTap: () => context.push('/workflow/policy-settings'),
          ),
          _GovernanceTile(
            icon: Icons.smart_toy_outlined,
            title: context.l10n.sahAutomation,
            subtitle: context.l10n.sahAutomationSubtitle,
            onTap: () => context.push('/automation'),
          ),
          _GovernanceTile(
            icon: Icons.campaign_outlined,
            title: context.l10n.sahCommunicationAudit,
            subtitle: context.l10n.sahCommunicationAuditSubtitle,
            onTap: () => context.push('/communication-center'),
          ),
        ],
      ),
    );
  }
}

class _GovernanceTile extends StatelessWidget {
  const _GovernanceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.seed),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _SupportAccessPanel extends StatefulWidget {
  const _SupportAccessPanel();

  @override
  State<_SupportAccessPanel> createState() => _SupportAccessPanelState();
}

class _SupportAccessPanelState extends State<_SupportAccessPanel> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final modules = [
      (label: context.l10n.navStudents, icon: Icons.school_outlined, route: '/students'),
      (label: context.l10n.navAcademics, icon: Icons.menu_book_outlined, route: '/academics'),
      (label: context.l10n.navFinance, icon: Icons.payments_outlined, route: '/finance'),
      (label: context.l10n.navHr, icon: Icons.badge_outlined, route: '/hr'),
      (label: context.l10n.navParents, icon: Icons.family_restroom_outlined, route: '/parents'),
      (label: context.l10n.navCalendar, icon: Icons.calendar_month_outlined, route: '/calendar'),
      (label: context.l10n.navBoarding, icon: Icons.night_shelter_outlined, route: '/boarding'),
      (label: context.l10n.navTransport, icon: Icons.directions_bus_outlined, route: '/transport'),
      (label: context.l10n.navHealth, icon: Icons.medical_services_outlined, route: '/health'),
      (label: context.l10n.navDiscipline, icon: Icons.gavel_outlined, route: '/discipline'),
    ];
    return ErpSectionCard(
      title: context.l10n.sahModuleSupportAccessTitle,
      subtitle: context.l10n.sahModuleSupportAccessSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.support_agent_outlined, color: AppColors.warning, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.sahDayToDayOperationsMessage,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(_expanded ? context.l10n.sahHideSupportModules : context.l10n.sahShowSupportModules),
          ),
          if (_expanded) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: modules
                  .map(
                    (m) => ActionChip(
                      avatar: Icon(m.icon, size: 18),
                      label: Text(m.label),
                      onPressed: () => context.push(m.route),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
