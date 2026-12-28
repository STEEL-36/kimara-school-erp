import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/school_director/data/school_director_repository.dart';
import 'package:school_erp_app/src/features/school_director/providers/school_director_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';

class SchoolDirectorApprovalsPage extends ConsumerWidget {
  const SchoolDirectorApprovalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.sdModApprovalsTitle,
      subtitle: l10n.sdApprovalsPageSubtitle,
      itemsAsync: ref.watch(schoolDirectorApprovalsProvider),
      onRetry: () => ref.invalidate(schoolDirectorApprovalsProvider),
      emptyIcon: Icons.fact_check_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'subject', 'type']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['requester', 'requestedBy'])} · ${RoleWorkflowKit.pick(i, ['status', 'submittedAt'])}',
      trailing: (i) => Chip(label: Text(RoleWorkflowKit.pick(i, ['status'], fallback: 'PENDING'))),
      onTap: (i) => _decide(context, ref, i),
    );
  }

  Future<void> _decide(BuildContext context, WidgetRef ref, Map<String, dynamic> item) async {
    final l10n = context.l10n;
    final id = item['id'] as String? ?? '';
    if (id.isEmpty) return;
    final decision = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(RoleWorkflowKit.pick(item, ['title', 'subject', 'type'])),
              subtitle: Text(id),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(l10n.hmApprove),
              onTap: () => Navigator.pop(ctx, 'APPROVED'),
            ),
            ListTile(
              leading: const Icon(Icons.cancel_outlined),
              title: Text(l10n.hmReject),
              onTap: () => Navigator.pop(ctx, 'REJECTED'),
            ),
          ],
        ),
      ),
    );
    if (decision == null || !context.mounted) return;
    await ref.read(schoolDirectorRepositoryProvider).decideApproval({'id': id, 'decision': decision});
    ref.invalidate(schoolDirectorApprovalsProvider);
    invalidateSchoolDirectorProviders(ref);
    RoleWorkflowKit.snack(context, l10n.sdRequestDecision(decision.toLowerCase()));
  }
}

class SchoolDirectorAnalyticsPage extends ConsumerWidget {
  const SchoolDirectorAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: l10n.sdModAnalyticsTitle,
      subtitle: l10n.sdAnalyticsPageSubtitle,
      dataAsync: ref.watch(schoolDirectorAnalyticsProvider),
      onRetry: () => ref.invalidate(schoolDirectorAnalyticsProvider),
      onRefresh: () => ref.invalidate(schoolDirectorAnalyticsProvider),
      emptyIcon: Icons.insights_outlined,
    );
  }
}

class SchoolDirectorDepartmentsPage extends ConsumerWidget {
  const SchoolDirectorDepartmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: l10n.sdModDepartmentsTitle,
      subtitle: l10n.sdDepartmentsPageSubtitle,
      dataAsync: ref.watch(schoolDirectorDepartmentsProvider),
      onRetry: () => ref.invalidate(schoolDirectorDepartmentsProvider),
      onRefresh: () => ref.invalidate(schoolDirectorDepartmentsProvider),
      emptyIcon: Icons.domain_outlined,
    );
  }
}

class SchoolDirectorCommunicationsPage extends ConsumerWidget {
  const SchoolDirectorCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.communicationCenterTitle,
      subtitle: l10n.sdCommsPageSubtitle,
      itemsAsync: const AsyncValue.data(<Map<String, dynamic>>[]),
      onRetry: () {},
      emptyIcon: Icons.campaign_outlined,
      createLabel: l10n.send,
      onCreate: () => _send(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'title']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['message', 'sentAt']),
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sent = await showCommunicationSendDialog(
      context,
      title: l10n.sdSendAnnouncement,
      showEveryoneOption: true,
      onSent: () => invalidateSchoolDirectorProviders(ref),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, l10n.sdAnnouncementSent);
  }
}

class SchoolDirectorStrategicPlanningPage extends ConsumerWidget {
  const SchoolDirectorStrategicPlanningPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.sdModStrategicTitle,
      subtitle: l10n.sdStrategicPageSubtitle,
      itemsAsync: ref.watch(schoolDirectorStrategicGoalsProvider),
      onRetry: () => ref.invalidate(schoolDirectorStrategicGoalsProvider),
      emptyIcon: Icons.flag_outlined,
      createLabel: l10n.sdCreateGoal,
      onCreate: () => _createGoal(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'name', 'goal']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['status', 'progress'])} · ${RoleWorkflowKit.pick(i, ['targetDate', 'deadline'])}',
    );
  }

  Future<void> _createGoal(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.sdStrategicGoal,
      fields: [
        ('title', l10n.sdGoalTitle),
        ('description', l10n.doDescription),
        ('targetDate', l10n.examinationsStartDate),
      ],
      submitLabel: l10n.createLabel,
    );
    if (form == null) return;
    await ref.read(schoolDirectorRepositoryProvider).createStrategicGoal(form);
    ref.invalidate(schoolDirectorStrategicGoalsProvider);
    invalidateSchoolDirectorProviders(ref);
    RoleWorkflowKit.snack(context, l10n.sdGoalCreated);
  }
}

class SchoolDirectorRiskCompliancePage extends ConsumerWidget {
  const SchoolDirectorRiskCompliancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.sdModRiskTitle,
      subtitle: l10n.sdRiskPageSubtitle,
      itemsAsync: ref.watch(schoolDirectorComplianceProvider),
      onRetry: () => ref.invalidate(schoolDirectorComplianceProvider),
      emptyIcon: Icons.gpp_maybe_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'requirement', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['status', 'complianceStatus'])} · ${RoleWorkflowKit.pick(i, ['dueDate', 'reviewDate'])}',
      trailing: (i) => Chip(label: Text(RoleWorkflowKit.pick(i, ['status', 'complianceStatus'], fallback: '—'))),
    );
  }
}

class SchoolDirectorAdmissionsPage extends ConsumerWidget {
  const SchoolDirectorAdmissionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: l10n.sdModAdmissionsTitle,
      subtitle: l10n.sdAdmissionsPageSubtitle,
      dataAsync: ref.watch(schoolDirectorAdmissionsProvider),
      onRetry: () => ref.invalidate(schoolDirectorAdmissionsProvider),
      onRefresh: () => ref.invalidate(schoolDirectorAdmissionsProvider),
      emptyIcon: Icons.how_to_reg_outlined,
    );
  }
}

class SchoolDirectorReportsPage extends ConsumerWidget {
  const SchoolDirectorReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: l10n.sdModReportsTitle,
      subtitle: l10n.sdReportsPageSubtitle,
      dataAsync: ref.watch(schoolDirectorReportsProvider),
      onRetry: () => ref.invalidate(schoolDirectorReportsProvider),
      onRefresh: () => ref.invalidate(schoolDirectorReportsProvider),
      emptyIcon: Icons.assessment_outlined,
    );
  }
}
