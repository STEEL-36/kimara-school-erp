import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_secretary_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/school_secretary/config/school_secretary_modules.dart';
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

class SchoolSecretaryDashboardPage extends ConsumerWidget {
  const SchoolSecretaryDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(schoolSecretaryDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.ssDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.hmSupSchoolSecretaryRole, subtitle: l10n.ssLoadingOverview, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupSchoolSecretaryRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(schoolSecretaryDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        final overview = data['officeOverview'] as Map<String, dynamic>? ?? {};
        final comms = data['communicationCenter'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupSchoolSecretaryRole,
          subtitle: l10n.ssDashboardSubtitle,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/school-secretary'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.ssWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.ssOfficeOverview, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.ssKpiNewAdmissions, '${overview['newAdmissionRequests'] ?? '—'}', Icons.how_to_reg_outlined, SisTheme.primary),
                _Kpi(l10n.ssKpiVisitorsToday, '${overview['visitorsToday'] ?? '—'}', Icons.badge_outlined, AppColors.info),
                _Kpi(l10n.ssKpiDocumentsPending, '${overview['documentsPending'] ?? '—'}', Icons.folder_outlined, AppColors.warning),
                _Kpi(l10n.ssKpiMeetingsScheduled, '${overview['meetingsScheduled'] ?? '—'}', Icons.event_outlined, AppColors.secondary),
                _Kpi(l10n.ssKpiLettersAwaitingApproval, '${overview['lettersAwaitingApproval'] ?? '—'}', Icons.mail_outline, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.ssCommsCenterSection, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.ssKpiIncoming, '${comms['incomingMessages'] ?? '—'}', Icons.inbox_outlined, AppColors.info),
                _Kpi(l10n.ssKpiOutgoing, '${comms['outgoingMessages'] ?? '—'}', Icons.outbox_outlined, AppColors.secondary),
                _Kpi(l10n.ssKpiParentInquiries, '${comms['parentInquiries'] ?? '—'}', Icons.family_restroom_outlined, AppColors.warning),
                _Kpi(l10n.ssKpiUnread, '${comms['unreadMessages'] ?? '—'}', Icons.mark_email_unread_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.ssQuickActions,
                child: Column(children: [
                  _QuickLink(icon: Icons.how_to_reg_outlined, label: l10n.ssQuickReviewAdmissions, route: '/school-secretary/admissions'),
                  _QuickLink(icon: Icons.mail_outline, label: l10n.ssQuickRecordCorrespondence, route: '/school-secretary/correspondence'),
                  _QuickLink(icon: Icons.badge_outlined, label: l10n.ssQuickRegisterVisitor, route: '/school-secretary/visitors'),
                  _QuickLink(icon: Icons.verified_outlined, label: l10n.ssQuickIssueCertificate, route: '/school-secretary/certificates'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SchoolSecretaryModules.all
                    .map(
                      (m) => (
                        label: localizedSchoolSecretaryModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSchoolSecretaryModuleSubtitle(l10n, m.id),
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
