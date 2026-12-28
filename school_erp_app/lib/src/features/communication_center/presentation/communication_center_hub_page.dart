import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class CommunicationCenterHubPage extends ConsumerWidget {
  const CommunicationCenterHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(communicationCenterSummaryProvider);
    final permsAsync = ref.watch(communicationCenterPermissionsProvider);

    return ErpPageScaffold(
      title: context.l10n.communicationCenterHubTitle,
      subtitle: context.l10n.communicationCenterHubSubtitle,
      child: summaryAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 4),
        error: (e, _) => Text(context.l10n.communicationCenterCouldNotLoadCenter(e.toString())),
        data: (summary) {
          final stats = summary['stats'] as Map<String, dynamic>? ?? {};
          final perms = permsAsync.valueOrNull ?? summary['permissions'] as Map<String, dynamic>? ?? {};

          final modules = <({String label, String subtitle, IconData icon, String route})>[
            (label: context.l10n.communicationCenterUnifiedInbox, subtitle: context.l10n.communicationCenterAllChannelsOneFeed, icon: Icons.inbox_outlined, route: '/communication-center/inbox'),
            if (perms['canViewApprovals'] == true)
              (label: context.l10n.communicationCenterApprovalQueue, subtitle: context.l10n.communicationCenterPendingCount('${stats['approvals'] ?? 0}'), icon: Icons.fact_check_outlined, route: '/communication-center/approvals'),
            (label: context.l10n.communicationCenterAnnouncements, subtitle: context.l10n.communicationCenterSchoolWideNotices, icon: Icons.campaign_outlined, route: '/communication-center/inbox/announcement'),
            (label: context.l10n.communicationCenterMessages, subtitle: context.l10n.communicationCenterDirectCommunication, icon: Icons.mail_outline, route: '/communication-center/inbox/message'),
            (label: context.l10n.communicationCenterEmergencyAlerts, subtitle: context.l10n.communicationCenterActiveCount('${stats['emergencies'] ?? 0}'), icon: Icons.emergency_outlined, route: '/communication-center/inbox/emergency'),
            if (perms['canPublishAnnouncements'] == true)
              (label: context.l10n.communicationCenterPublishAnnouncement, subtitle: context.l10n.communicationCenterBroadcastParentsStaff, icon: Icons.edit_notifications_outlined, route: '/communication-center/compose/announcement'),
            if (perms['canBroadcastEmergency'] == true)
              (label: context.l10n.communicationCenterEmergencyBroadcast, subtitle: context.l10n.communicationCenterHighPriorityCampusAlert, icon: Icons.warning_amber_outlined, route: '/communication-center/compose/emergency'),
            if (perms['canViewAudit'] == true)
              (label: context.l10n.communicationCenterAuditLog, subtitle: context.l10n.communicationCenterActivity, icon: Icons.history_outlined, route: '/communication-center/audit'),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = (constraints.maxWidth - AppSpacing.md * 2) / 3;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.communicationCenterUnread,
                          value: '${stats['unread'] ?? 0}',
                          icon: Icons.mark_email_unread_outlined,
                          accentColor: AppColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.communicationCenterApprovals,
                          value: '${stats['approvals'] ?? 0}',
                          icon: Icons.pending_actions_outlined,
                          accentColor: AppColors.seed,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.communicationCenterTotalItems,
                          value: '${stats['total'] ?? 0}',
                          icon: Icons.hub_outlined,
                          accentColor: AppColors.success,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              FedenaModuleGrid(
                title: context.l10n.communicationCenterTitle,
                showTitle: true,
                useListLayout: true,
                modules: modules
                    .map((m) => (label: m.label, icon: m.icon, route: m.route, subtitle: m.subtitle))
                    .toList(),
                onModuleTap: (route) => context.push(route),
              ),
            ],
          );
        },
      ),
    );
  }
}
