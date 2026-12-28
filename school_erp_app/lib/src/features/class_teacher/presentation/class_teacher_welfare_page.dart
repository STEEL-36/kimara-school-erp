import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ClassTeacherWelfarePage extends ConsumerWidget {
  const ClassTeacherWelfarePage({super.key});

  static const _issueTypes = ['ATTENDANCE', 'ACADEMIC', 'BEHAVIOUR', 'SPECIAL_NEEDS'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(classTeacherWelfareProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.classTeacherStudentWelfareTitle,
      subtitle: context.l10n.classTeacherStudentWelfareSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _createCase(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.classTeacherNewCase),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.classTeacherNoWelfareCases,
              message: context.l10n.classTeacherNoWelfareCasesMessage,
              icon: Icons.volunteer_activism_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) {
              final c = items[i];
              final open = c.status == 'OPEN';
              return Card(
                child: ListTile(
                  leading: Icon(
                    open ? Icons.warning_amber_outlined : Icons.check_circle_outline,
                    color: open ? AppColors.warning : AppColors.success,
                  ),
                  title: Text(c.studentName),
                  subtitle: Text('${c.issueType.replaceAll('_', ' ')}\n${c.notes}'),
                  isThreeLine: true,
                  trailing: Chip(label: Text(c.status), visualDensity: VisualDensity.compact),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createCase(BuildContext context, WidgetRef ref) async {
    final students = await ref.read(classTeacherStudentsProvider.future);
    if (!context.mounted || students.isEmpty) return;

    String? studentId;
    var studentName = '';
    var issueType = _issueTypes.first;
    final notesCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.classTeacherNewWelfareCase),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(labelText: context.l10n.studentLabel),
              items: [for (final s in students) DropdownMenuItem(value: s.id, child: Text(s.fullName))],
              onChanged: (v) {
                studentId = v;
                studentName = students.firstWhere((s) => s.id == v).fullName;
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: issueType,
              decoration: InputDecoration(labelText: context.l10n.classTeacherIssueType),
              items: [for (final t in _issueTypes) DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' ')))],
              onChanged: (v) => issueType = v ?? issueType,
            ),
            TextField(controller: notesCtrl, decoration: InputDecoration(labelText: context.l10n.notesLabel), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
        ],
      ),
    );

    if (saved != true || studentId == null) return;
    await ref.read(classTeacherRepositoryProvider).createWelfare({
      'studentId': studentId,
      'studentName': studentName,
      'issueType': issueType,
      'notes': notesCtrl.text.trim(),
    });
    ref.invalidate(classTeacherWelfareProvider);
  }
}
