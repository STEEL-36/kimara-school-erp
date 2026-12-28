import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherDiaryPage extends ConsumerWidget {
  const SubjectTeacherDiaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diaryAsync = ref.watch(subjectTeacherDiaryProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherTeachingDiary,
      subtitle: context.l10n.subjectTeacherTeachingDiarySubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _logLesson(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.subjectTeacherLogLesson),
        ),
      ],
      child: diaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (entries) {
          if (entries.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoDiaryEntries,
              message: context.l10n.subjectTeacherNoDiaryEntriesMessage,
              icon: Icons.today_outlined,
              action: FilledButton(onPressed: () => _logLesson(context, ref), child: Text(context.l10n.subjectTeacherLogLesson)),
            );
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final e = entries[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text('${e.topicTaught} · ${e.subject}'),
                  subtitle: Text(context.l10n.subjectTeacherDiaryEntrySubtitle(e.date, e.period.toString(), '${e.className} ${e.streamName}', e.notes)),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _logLesson(BuildContext context, WidgetRef ref) async {
    final topicCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    String? className;
    final streamCtrl = TextEditingController();
    final periodCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return AlertDialog(
            title: Text(context.l10n.subjectTeacherLogLesson),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: subjectCtrl, decoration: InputDecoration(labelText: context.l10n.subjectLabel)),
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => className = v,
                  ),
                  TextField(controller: streamCtrl, decoration: InputDecoration(labelText: context.l10n.streamLabel)),
                  TextField(controller: periodCtrl, decoration: InputDecoration(labelText: context.l10n.periodLabel)),
                  TextField(controller: topicCtrl, decoration: InputDecoration(labelText: context.l10n.subjectTeacherTopicTaught)),
                  TextField(controller: notesCtrl, decoration: InputDecoration(labelText: context.l10n.notesLabel), maxLines: 3),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
            ],
          );
        },
      ),
    );
    if (saved != true) return;
    await ref.read(subjectTeacherRepositoryProvider).saveDiaryEntry({
      'date': DateTime.now().toIso8601String().split('T').first,
      'period': periodCtrl.text.trim(),
      'subject': subjectCtrl.text.trim(),
      'className': className ?? '',
      'streamName': streamCtrl.text.trim(),
      'topicTaught': topicCtrl.text.trim(),
      'notes': notesCtrl.text.trim(),
    });
    ref.invalidate(subjectTeacherDiaryProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.subjectTeacherLessonLogged)));
    }
  }
}
