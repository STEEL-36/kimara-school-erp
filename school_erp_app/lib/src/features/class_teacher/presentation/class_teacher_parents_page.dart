import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ClassTeacherParentsPage extends ConsumerWidget {
  const ClassTeacherParentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(classTeacherNoticesProvider);
    final studentsAsync = ref.watch(classTeacherStudentsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.parentCommunicationTitle,
      subtitle: context.l10n.classTeacherParentCommunicationSubtitle,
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
          studentsAsync.when(
            data: (students) => Card(
              child: ListTile(
                leading: const Icon(Icons.contact_phone_outlined),
                title: Text(context.l10n.classTeacherParentContacts),
                subtitle: Text(context.l10n.classTeacherFamiliesCount(students.length)),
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
                    message: context.l10n.classTeacherNoNoticesSentMessage,
                    icon: Icons.campaign_outlined,
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => _NoticeTile(notice: items[i]),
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
      onSent: () => ref.invalidate(classTeacherNoticesProvider),
    );
    if (sent == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.communicationCenterSentSuccessfully)),
      );
    }
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice});
  final ParentNotice notice;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(_channelIcon(notice.channel)),
        title: Text(notice.subject),
        subtitle: Text('${notice.studentName} · ${notice.channel} · ${notice.createdAt.split('T').first}'),
        trailing: Chip(label: Text(notice.status), visualDensity: VisualDensity.compact),
      ),
    );
  }

  IconData _channelIcon(String channel) => switch (channel) {
        'EMAIL' => Icons.email_outlined,
        'APP' => Icons.phone_android_outlined,
        _ => Icons.sms_outlined,
      };
}
