import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherCommunicationPage extends ConsumerWidget {
  const SubjectTeacherCommunicationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherNoticesAlerts,
      subtitle: context.l10n.subjectTeacherNoticesAlertsSubtitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: context.l10n.subjectTeacherQuickLinks,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.family_restroom_outlined),
                  title: Text(context.l10n.parentCommunicationTitle),
                  subtitle: Text(context.l10n.subjectTeacherSendNoticesToParents),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/subject-teacher/parents'),
                ),
                ListTile(
                  leading: const Icon(Icons.rate_review_outlined),
                  title: Text(context.l10n.classTeacherRemarksTitle),
                  subtitle: Text(context.l10n.subjectTeacherSubjectCommentsForReportCards),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/subject-teacher/remarks'),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(context.l10n.communicationCenter),
                  subtitle: Text(context.l10n.subjectTeacherSchoolWideMessagesAlerts),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/communication-center'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: ref.watch(subjectTeacherNoticesProvider).when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
                  data: (notices) {
                    if (notices.isEmpty) {
                      return ErpEmptyState(
                        title: context.l10n.subjectTeacherNoNotices,
                        message: context.l10n.subjectTeacherNoNoticesMessage,
                        icon: Icons.campaign_outlined,
                      );
                    }
                    return ListView.builder(
                      itemCount: notices.length,
                      itemBuilder: (_, i) {
                        final n = notices[i];
                        return Card(
                          child: ListTile(
                            title: Text(n.subject),
                            subtitle: Text('${n.channel} · ${n.message}'),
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
}
