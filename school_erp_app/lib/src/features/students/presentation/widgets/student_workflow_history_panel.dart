import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/workflow_pipeline.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Workflow request timeline for a single student (Student 360).
class StudentWorkflowHistoryPanel extends StatelessWidget {
  const StudentWorkflowHistoryPanel({
    super.key,
    required this.workflowRequests,
    required this.leaveRequests,
    required this.gatePasses,
  });

  final List<Map<String, dynamic>> workflowRequests;
  final List<Map<String, dynamic>> leaveRequests;
  final List<Map<String, dynamic>> gatePasses;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <_TimelineEntry>[
      ...workflowRequests.map((r) => _TimelineEntry.fromWorkflow(r, l10n)),
      ...leaveRequests.map((r) => _TimelineEntry.fromLeave(r, l10n)),
      ...gatePasses.map((r) => _TimelineEntry.fromGatePass(r, l10n)),
    ]..sort((a, b) => b.sortKey.compareTo(a.sortKey));

    if (items.isEmpty) {
      return ErpEmptyState(
        title: l10n.noWorkflowHistory,
        message: l10n.studentWorkflowHistoryEmptyMessage,
        icon: Icons.timeline_outlined,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => _WorkflowHistoryCard(entry: items[index]),
    );
  }
}

class _TimelineEntry {
  _TimelineEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.stage,
    required this.kind,
    required this.route,
    required this.sortKey,
    this.escalated = false,
    this.comments,
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;
  final String stage;
  final String kind;
  final String route;
  final String sortKey;
  final bool escalated;
  final String? comments;

  factory _TimelineEntry.fromWorkflow(Map<String, dynamic> raw, dynamic l10n) {
    final nested = raw['data'] is Map ? Map<String, dynamic>.from(raw['data'] as Map) : raw;
    final id = (nested['requestId'] ?? nested['id'] ?? raw['requestId'] ?? raw['id'] ?? '').toString();
    final type = (nested['requestType'] ?? nested['workflowType'] ?? 'Workflow').toString();
    final status = (nested['status'] ?? raw['status'] ?? 'PENDING').toString();
    final stage = (nested['currentStage'] ?? raw['currentStage'] ?? 'parentRequest').toString();
    final escalated = nested['escalated'] == true || raw['escalated'] == true;
    return _TimelineEntry(
      id: id,
      title: type.replaceAll('_', ' '),
      subtitle: l10n.workflowRequest,
      status: status,
      stage: stage,
      kind: 'workflow',
      route: id.isEmpty ? '/workflow' : '/workflow/timeline/$id',
      sortKey: (nested['updatedAt'] ?? nested['createdAt'] ?? raw['updatedAt'] ?? '').toString(),
      escalated: escalated,
      comments: nested['notes']?.toString() ?? nested['comment']?.toString(),
    );
  }

  factory _TimelineEntry.fromLeave(Map<String, dynamic> raw, dynamic l10n) {
    final id = (raw['id'] ?? raw['leaveId'] ?? '').toString();
    final mode = (raw['leaveMode'] ?? raw['type'] ?? 'Leave').toString();
    final status = (raw['status'] ?? 'PENDING').toString();
    return _TimelineEntry(
      id: id,
      title: l10n.leaveTypeLabel(mode),
      subtitle: raw['reason']?.toString() ?? l10n.studentLeaveRequest,
      status: status,
      stage: raw['currentStage']?.toString() ?? 'review',
      kind: 'leave',
      route: id.isEmpty ? '/student-leave' : '/student-leave/$id',
      sortKey: (raw['updatedAt'] ?? raw['createdAt'] ?? '').toString(),
      comments: raw['reviewNotes']?.toString(),
    );
  }

  factory _TimelineEntry.fromGatePass(Map<String, dynamic> raw, dynamic l10n) {
    final id = (raw['id'] ?? raw['passId'] ?? '').toString();
    final status = (raw['status'] ?? raw['clearanceStatus'] ?? 'PENDING').toString();
    return _TimelineEntry(
      id: id,
      title: l10n.gateClearance,
      subtitle: raw['purpose']?.toString() ?? l10n.securityGatePass,
      status: status,
      stage: status == 'CLEARED' || status == 'EXITED' ? 'completed' : 'securityClearance',
      kind: 'gate',
      route: '/student-leave/gate-passes',
      sortKey: (raw['updatedAt'] ?? raw['createdAt'] ?? '').toString(),
    );
  }
}

class _WorkflowHistoryCard extends StatefulWidget {
  const _WorkflowHistoryCard({required this.entry});
  final _TimelineEntry entry;

  @override
  State<_WorkflowHistoryCard> createState() => _WorkflowHistoryCardState();
}

class _WorkflowHistoryCardState extends State<_WorkflowHistoryCard> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        hoverColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        child: Padding(
          padding: AppSpacing.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_iconFor(entry.kind), color: scheme.primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        Text(
                          entry.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  ErpStatusChip(status: entry.status),
                ],
              ),
              if (entry.escalated) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.priority_high, size: 16, color: AppColors.danger),
                    const SizedBox(width: 4),
                    Text(
                      context.l10n.escalated,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ],
              if (_expanded) ...[
                const SizedBox(height: AppSpacing.md),
                if (entry.kind == 'workflow')
                  WorkflowPipeline(
                    currentStage: entry.stage,
                    status: entry.status,
                    compact: true,
                  ),
                if (entry.comments != null && entry.comments!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(context.l10n.comments, style: Theme.of(context).textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text(entry.comments!, style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => context.push(entry.route),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(context.l10n.openFullTimeline),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String kind) => switch (kind) {
        'leave' => Icons.event_available_outlined,
        'gate' => Icons.door_front_door_outlined,
        _ => Icons.account_tree_outlined,
      };
}

/// Compact workflow summary for the overview tab.
class StudentWorkflowSummaryStrip extends StatelessWidget {
  const StudentWorkflowSummaryStrip({
    super.key,
    required this.workflowCount,
    required this.leaveCount,
    required this.pendingCount,
  });

  final int workflowCount;
  final int leaveCount;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.workflowActivity,
      subtitle: context.l10n.workflowActivitySubtitle,
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          _MiniStat(label: context.l10n.workflows, value: '$workflowCount', icon: Icons.account_tree_outlined),
          _MiniStat(label: context.l10n.leaveMedical, value: '$leaveCount', icon: Icons.medical_services_outlined),
          _MiniStat(
            label: context.l10n.pending,
            value: '$pendingCount',
            icon: Icons.pending_actions_outlined,
            accent: pendingCount > 0,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    this.accent = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accent ? AppColors.warning : scheme.primary;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}
