import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Fedena dashlet-style dashboard widgets.
class DashboardDashlets extends ConsumerWidget {
  const DashboardDashlets({super.key, required this.role});

  final String role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final workflowAsync = ref.watch(workflowRequestsProvider((role: role, stage: null)));

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 800;
        final pending = workflowAsync.maybeWhen(
          data: (items) => items.where((e) => (e['status'] ?? '') == 'PENDING').length,
          orElse: () => 0,
        );

        final tasks = ErpSectionCard(
          title: l10n.dashletsMyTasksTitle,
          subtitle: l10n.dashletsMyTasksSubtitle,
          trailing: TextButton(onPressed: () => context.go('/workflow'), child: Text(l10n.viewAll)),
          child: workflowAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => Text(l10n.dashletsCouldNotLoadTasks),
            data: (items) {
              final pendingItems = items.where((e) => (e['status'] ?? '') == 'PENDING').take(4).toList();
              if (pendingItems.isEmpty) {
                return Text(l10n.dashletsNoPendingTasksUpToDate);
              }
              return Column(
                children: pendingItems.map((row) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(child: Icon(Icons.hub_outlined, size: 18)),
                    title: Text(l10n.requestIdLabel('${row['requestId']}')),
                    subtitle: Text('${row['requestType'] ?? row['workflowType'] ?? l10n.workflowFallback} · ${row['currentStage'] ?? '—'}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/workflow/timeline/${row['requestId']}'),
                  );
                }).toList(),
              );
            },
          ),
        );

        final announcements = ErpSectionCard(
          title: l10n.announcements,
          subtitle: l10n.dashletsSchoolWideNotices,
          child: ref.watch(announcementsProvider).when(
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => Text(l10n.dashletsCouldNotLoadAnnouncements),
            data: (items) {
              final sent = items.where((a) => a.status == 'SENT').take(4).toList();
              if (sent.isEmpty) return Text(l10n.dashletsNoPublishedAnnouncementsYet);
              return Column(
                children: sent.map((a) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.campaign_outlined, color: Theme.of(context).colorScheme.primary),
                    title: Text(a.title),
                    subtitle: Text(a.body.length > 60 ? '${a.body.substring(0, 60)}…' : a.body),
                  );
                }).toList(),
              );
            },
          ),
        );

        final shortcuts = ErpSectionCard(
          title: l10n.dashletsQuickLinks,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(label: Text(l10n.dashletsAdmitStudent), onPressed: () => context.go('/students')),
              ActionChip(label: Text(l10n.dashletsMarkAttendance), onPressed: () => context.go('/academics')),
              ActionChip(label: Text(l10n.dashletsRecordPayment), onPressed: () => context.go('/finance')),
              ActionChip(label: Text(l10n.navReports), onPressed: () => context.go('/reports')),
            ],
          ),
        );

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: tasks),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  children: [
                    ErpSectionCard(
                      title: l10n.dashletsAtAGlance,
                      child: Text(l10n.dashletsPendingWorkflowNeedAttention('$pending')),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    announcements,
                    const SizedBox(height: AppSpacing.lg),
                    shortcuts,
                  ],
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            tasks,
            const SizedBox(height: AppSpacing.lg),
            announcements,
            const SizedBox(height: AppSpacing.lg),
            shortcuts,
          ],
        );
      },
    );
  }
}
