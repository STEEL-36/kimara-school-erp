import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherRemarksPage extends ConsumerWidget {
  const SubjectTeacherRemarksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remarksAsync = ref.watch(subjectTeacherRemarksProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.classTeacherRemarksTitle,
      subtitle: context.l10n.subjectTeacherRemarksSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => _submitAll(context, ref),
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(context.l10n.submitForApproval),
        ),
      ],
      child: remarksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (remarks) {
          if (remarks.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoRemarksYet,
              message: context.l10n.subjectTeacherNoRemarksYetMessage,
              icon: Icons.rate_review_outlined,
              action: FilledButton(onPressed: () => _addRemark(context, ref), child: Text(context.l10n.classTeacherAddRemark)),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: remarks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final r = remarks[i];
                    return Card(
                      child: ListTile(
                        title: Text(r.studentName),
                        subtitle: Text('${r.term}\n${r.remark}'),
                        isThreeLine: true,
                        trailing: Chip(
                          label: Text(r.status),
                          backgroundColor: AppColors.info.withValues(alpha: 0.15),
                        ),
                      ),
                    );
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _addRemark(context, ref),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.classTeacherAddRemark),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _submitAll(BuildContext context, WidgetRef ref) async {
    try {
      final count = await ref.read(subjectTeacherRepositoryProvider).submitRemarksForApproval();
      ref.invalidate(subjectTeacherRemarksProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.subjectTeacherRemarksSubmitted(count))));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
  }

  Future<void> _addRemark(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final remarkCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.subjectTeacherSubjectRemark),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.studentNameLabel)),
            TextField(controller: remarkCtrl, decoration: InputDecoration(labelText: context.l10n.classTeacherRemarkLabel), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
        ],
      ),
    );
    if (saved != true) return;
    await ref.read(subjectTeacherRepositoryProvider).saveRemark({
      'studentName': nameCtrl.text.trim(),
      'remark': remarkCtrl.text.trim(),
      'term': 'Current term',
    });
    ref.invalidate(subjectTeacherRemarksProvider);
  }
}
