import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherLessonsPage extends ConsumerWidget {
  const SubjectTeacherLessonsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schemeAsync = ref.watch(subjectTeacherSchemeProvider);
    final plansAsync = ref.watch(subjectTeacherLessonPlansProvider);

    return ErpPageScaffold(
      title: context.l10n.subjectTeacherLessonPlanning,
      subtitle: context.l10n.subjectTeacherLessonPlanningSubtitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.subjectTeacherSchemeOfWork, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.md),
          schemeAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(context.l10n.failedWithError('$e')),
            data: (items) => ErpSectionCard(
              title: context.l10n.subjectTeacherWeeklyTopics,
              child: Column(
                children: [
                  for (final s in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        s.status == 'COMPLETED' ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: s.status == 'COMPLETED' ? AppColors.success : AppColors.warning,
                      ),
                      title: Text(context.l10n.subjectTeacherWeekTopic('${s.week}', s.topic)),
                      subtitle: Text('${s.className} ${s.streamName} · ${s.status}'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(context.l10n.subjectTeacherLessonPlans, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: plansAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
              data: (plans) => plans.isEmpty
                  ? ErpEmptyState(title: context.l10n.subjectTeacherNoLessonPlans, message: context.l10n.subjectTeacherNoLessonPlansMessage, icon: Icons.menu_book_outlined)
                  : ListView.builder(
                      itemCount: plans.length,
                      itemBuilder: (_, i) {
                        final p = plans[i];
                        return Card(
                          child: ListTile(
                            title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${p.className} ${p.streamName} · ${p.date}\n${p.objectives}'),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
