import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherExamsPage extends ConsumerWidget {
  const SubjectTeacherExamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(subjectTeacherExamsProvider);
    return ErpPageScaffold(
      title: context.l10n.classTeacherExamMonitoring,
      subtitle: context.l10n.subjectTeacherExamMonitoringSubtitle,
      showBack: true,
      child: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ErpSectionCard(
              title: context.l10n.subjectTeacherExamTimetable,
              child: Column(
                children: [
                  for (final e in (data['timetable'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>())
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_outlined),
                      title: Text(e['exam'] as String? ?? ''),
                      subtitle: Text('${e['date']} · ${e['class']}'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(
              title: context.l10n.subjectTeacherInvigilation,
              child: Column(
                children: [
                  for (final e in (data['invigilation'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>())
                    ListTile(contentPadding: EdgeInsets.zero, title: Text(e['exam'] as String? ?? ''), subtitle: Text('${e['date']} · ${e['room']}')),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(
              title: context.l10n.subjectTeacherPendingMarkSubmission,
              child: Text(context.l10n.subjectTeacherAssessmentsAwaitingMarks(data['pendingSubmission'] ?? 0)),
            ),
          ],
        ),
      ),
    );
  }
}
