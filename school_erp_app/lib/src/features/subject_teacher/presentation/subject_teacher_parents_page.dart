import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherParentsPage extends ConsumerWidget {
  const SubjectTeacherParentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(subjectTeacherNoticesProvider);
    final assignmentsAsync = ref.watch(subjectTeacherAssignmentsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.parentCommunicationTitle,
      subtitle: context.l10n.subjectTeacherParentCommunicationSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _sendNotice(context, ref),
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(context.l10n.subjectTeacherSendNotice),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          assignmentsAsync.when(
            data: (items) => Card(
              child: ListTile(
                leading: const Icon(Icons.contact_phone_outlined),
                title: Text(context.l10n.subjectTeacherYourClasses),
                subtitle: Text(context.l10n.subjectTeacherAssignmentParentsReached(items.length)),
              ),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: noticesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
              data: (items) {
                if (items.isEmpty) {
                  return ErpEmptyState(
                    title: context.l10n.subjectTeacherNoNoticesSent,
                    message: context.l10n.subjectTeacherNoNoticesSentMessage,
                    icon: Icons.family_restroom_outlined,
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final n = items[i];
                    return Card(
                      child: ListTile(
                        title: Text(n.subject),
                        subtitle: Text('${n.channel} · ${n.message}'),
                        trailing: Chip(label: Text(n.status)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendNotice(BuildContext context, WidgetRef ref) async {
    final sent = await showCommunicationSendDialog(
      context,
      title: context.l10n.subjectTeacherSendParentNotice,
      parentsOnly: true,
      onSent: () => ref.invalidate(subjectTeacherNoticesProvider),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.communicationCenterSentSuccessfully)),
      );
    }
  }
}
