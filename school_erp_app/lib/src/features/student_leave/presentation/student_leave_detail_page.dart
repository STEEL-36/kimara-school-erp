import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/student_leave/data/student_leave_repository.dart';
import 'package:school_erp_app/src/features/student_leave/presentation/leave_workflow_timeline.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentLeaveDetailPage extends ConsumerWidget {
  const StudentLeaveDetailPage({super.key, required this.leaveId});

  final String leaveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(studentLeaveDetailProvider(leaveId));
    final l10n = context.l10n;

    return ErpPageScaffold(
      title: l10n.slDetailLeaveRequestTitle,
      showBack: true,
      child: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(l10n.failedWithError('$e')),
        data: (leave) => _LeaveDetailBody(leave: leave, leaveId: leaveId),
      ),
    );
  }
}

class _LeaveDetailBody extends ConsumerWidget {
  const _LeaveDetailBody({required this.leave, required this.leaveId});

  final Map<String, dynamic> leave;
  final String leaveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final steps = (leave['workflowHistory'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final gatePass = leave['gatePass'] as Map<String, dynamic>?;
    final medical = leave['medicalReview'] as Map<String, dynamic>?;

    return ListView(
      children: [
        ErpSectionCard(
          title: leave['studentName'] as String? ?? l10n.studentsLabel,
          subtitle: '${leave['classLabel']} · ${leave['status']}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${l10n.reasonLabel}: ${leave['reason']}'),
              Text('${leave['departureDate']} → ${leave['returnDate']}'),
              if (leave['details'] != null && '${leave['details']}'.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(leave['details'] as String),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: l10n.slDetailApprovalProgressTitle,
          child: LeaveWorkflowTimeline(
            steps: steps,
            currentStage: leave['currentStage'] as String?,
          ),
        ),
        if (gatePass != null) ...[
          const SizedBox(height: AppSpacing.md),
          ErpSectionCard(
            title: l10n.slDetailGatePassTitle('${gatePass['gatePassNumber'] ?? ''}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.statusLabel}: ${gatePass['statusLabel'] ?? gatePass['status']}'),
                Text('${l10n.admissionGuardian}: ${gatePass['guardianName']} · ${gatePass['guardianPhone'] ?? ''}'),
              ],
            ),
          ),
        ],
        if (medical != null) ...[
          const SizedBox(height: AppSpacing.md),
          ErpSectionCard(
            title: l10n.slDetailMedicalReviewTitle,
            child: Text('${medical['findings']}\n${l10n.slDetailRecommendationLabel}: ${medical['recommendation']}'),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: l10n.slDetailApprovalHistoryTitle,
          child: Column(
            children: [
              for (final a in (leave['approvalHistory'] as List<dynamic>? ?? []))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${a['actorRole']} — ${a['actionType']}'),
                  subtitle: Text(a['notes'] as String? ?? ''),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class StaffLeaveReviewPage extends ConsumerStatefulWidget {
  const StaffLeaveReviewPage({super.key, required this.leaveId});

  final String leaveId;

  @override
  ConsumerState<StaffLeaveReviewPage> createState() => _StaffLeaveReviewPageState();
}

class _StaffLeaveReviewPageState extends ConsumerState<StaffLeaveReviewPage> {
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _act(String actionType) async {
    setState(() => _busy = true);
    try {
      await ref.read(studentLeaveRepositoryProvider).reviewLeave(
            widget.leaveId,
            actionType: actionType,
            notes: _notes.text.trim(),
          );
      ref.invalidate(studentLeaveDetailProvider(widget.leaveId));
      ref.invalidate(pendingLeaveRequestsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.slActionRecorded(actionType))));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(studentLeaveDetailProvider(widget.leaveId));
    final l10n = context.l10n;

    return ErpPageScaffold(
      title: l10n.slReviewLeaveTitle,
      showBack: true,
      child: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(l10n.failedWithError('$e')),
        data: (leave) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${leave['studentName']} — ${leave['currentStage']}'),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _notes,
              decoration: InputDecoration(labelText: l10n.notesLabel, border: const OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy ? null : () => _act('REVIEW'),
                  child: Text(l10n.slApproveStepAction),
                ),
                FilledButton(
                  onPressed: _busy ? null : () => _act('FINAL_APPROVE'),
                  child: Text(l10n.workflowActionFinalApprove),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : () => _act('REJECT'),
                  child: Text(l10n.workflowActionReject),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
