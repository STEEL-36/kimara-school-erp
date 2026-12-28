import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/workflow/data/workflow_repository.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/design_system/workflow_pipeline.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class WorkflowTimelinePage extends ConsumerStatefulWidget {
  const WorkflowTimelinePage({super.key, required this.requestId});
  final String requestId;

  @override
  ConsumerState<WorkflowTimelinePage> createState() => _WorkflowTimelinePageState();
}

class _WorkflowTimelinePageState extends ConsumerState<WorkflowTimelinePage> {
  final TextEditingController _notesController = TextEditingController();
  String _selectedAction = 'REVIEW';
  bool _submitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitAction(Map<String, dynamic> request) async {
    final l10n = context.l10n;
    setState(() => _submitting = true);
    try {
      final session = ref.read(authSessionProvider);
      final role = (session == null || session.roles.isEmpty) ? UserRole.teacher.name : session.roles.first.name;
      final userId = session?.userId ?? '';
      await ref.read(workflowRepositoryProvider).submitAction(
            requestId: widget.requestId,
            actionType: _selectedAction,
            workflowType: (request['requestType'] ?? 'DAY_SCHOLAR').toString().toLowerCase(),
            role: role,
            userId: userId,
            notes: _notesController.text.trim(),
          );
      ref.invalidate(workflowTimelineProvider(widget.requestId));
      ref.invalidate(workflowActionsProvider(widget.requestId));
      _notesController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowActionSubmitted)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowSubmitFailed('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final timelineAsync = ref.watch(workflowTimelineProvider(widget.requestId));

    return timelineAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.requestIdLabel(widget.requestId),
        subtitle: l10n.workflowTimelineSubtitle,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ErpChartSkeleton(height: 160),
            SizedBox(height: AppSpacing.xl),
            ErpListSkeleton(itemCount: 4),
          ],
        ),
      ),
      error: (error, _) => ErpPageScaffold(
        title: l10n.requestIdLabel(widget.requestId),
        child: ErpEmptyState(
          title: l10n.workflowTimelineUnavailable,
          message: '$error',
          icon: Icons.timeline_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(workflowTimelineProvider(widget.requestId)),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final request = Map<String, dynamic>.from(data['request'] as Map? ?? {});
        final actions = (data['actions'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final status = (request['status'] ?? 'PENDING').toString();

        final stage = (request['currentStage'] ?? 'parentRequest').toString();

        return ErpPageScaffold(
          eyebrow: l10n.workflowApprovalPipeline,
          title: l10n.requestIdLabel(widget.requestId),
          subtitle: '${request['requestType'] ?? '--'}',
          showBack: true,
          actions: [ErpStatusChip(status: status)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: l10n.workflowClearanceStages,
                subtitle: l10n.workflowCurrentStage(stage),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 640;
                    return WorkflowPipeline(
                      currentStage: stage,
                      status: status,
                      compact: compact,
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ErpSectionCard(
                title: l10n.workflowTakeAction,
                subtitle: l10n.workflowTakeActionSubtitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAction,
                      items: [
                        DropdownMenuItem(value: 'REVIEW', child: Text(l10n.workflowActionReview)),
                        DropdownMenuItem(value: 'RECOMMEND', child: Text(l10n.workflowActionRecommend)),
                        DropdownMenuItem(value: 'ESCALATE', child: Text(l10n.workflowActionEscalate)),
                        DropdownMenuItem(value: 'REJECT', child: Text(l10n.workflowActionReject)),
                        DropdownMenuItem(value: 'FINAL_APPROVE', child: Text(l10n.workflowActionFinalApprove)),
                      ],
                      onChanged: _submitting
                          ? null
                          : (value) {
                              if (value != null) setState(() => _selectedAction = value);
                            },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _notesController,
                      minLines: 2,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: l10n.notesLabel,
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: _submitting ? null : () => _submitAction(request),
                      icon: _submitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send),
                      label: Text(l10n.workflowSubmitAction),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ErpSectionCard(
                title: l10n.workflowActivityHistory,
                subtitle: l10n.workflowRecordedActions(actions.length),
                child: actions.isEmpty
                    ? Text(l10n.workflowNoActionsYet)
                    : Column(
                        children: actions.map((a) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    Container(
                                      width: 2,
                                      height: 48,
                                      color: Theme.of(context).colorScheme.outlineVariant,
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${a['actionType'] ?? '--'} · ${a['actorRole'] ?? '--'}',
                                        style: Theme.of(context).textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${a['actorUserId'] ?? '--'} · ${a['createdAt'] ?? '--'}',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      if ('${a['notes'] ?? ''}'.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text('${a['notes']}'),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
