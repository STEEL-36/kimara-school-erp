import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ClassTeacherRemarksPage extends ConsumerWidget {
  const ClassTeacherRemarksPage({super.key});

  static const _categories = ['ACADEMIC', 'DISCIPLINE', 'ATTENDANCE', 'PARTICIPATION', 'LEADERSHIP'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final remarksAsync = ref.watch(classTeacherRemarksProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.classTeacherRemarksTitle,
      subtitle: l10n.classTeacherRemarksPageSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => _submitAll(context, ref),
          icon: const Icon(Icons.send_outlined, size: 18),
          label: Text(l10n.submitForApproval),
        ),
      ],
      child: remarksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.couldNotLoadData, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.classTeacherNoRemarksYet,
              message: l10n.classTeacherNoRemarksYetMessage,
              icon: Icons.rate_review_outlined,
              action: FilledButton(onPressed: () => _addRemark(context, ref, null), child: Text(l10n.classTeacherAddRemark)),
            );
          }
          return ListView.separated(
            itemCount: items.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) {
              if (i == items.length) {
                return OutlinedButton.icon(
                  onPressed: () => _addRemark(context, ref, null),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.classTeacherAddRemark),
                );
              }
              return _RemarkCard(remark: items[i], onEdit: () => _addRemark(context, ref, items[i]));
            },
          );
        },
      ),
    );
  }

  Future<void> _submitAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    try {
      await ref.read(classTeacherRepositoryProvider).submitRemarksForApproval();
      ref.invalidate(classTeacherRemarksProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.classTeacherRemarksSubmitted)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
      }
    }
  }

  Future<void> _addRemark(BuildContext context, WidgetRef ref, ReportCardRemark? existing) async {
    final l10n = context.l10n;
    final students = await ref.read(classTeacherStudentsProvider.future);
    if (!context.mounted || students.isEmpty) return;

    String? studentId = existing?.studentId;
    String studentName = existing?.studentName ?? '';
    var category = existing?.category ?? 'ACADEMIC';
    final remarkCtrl = TextEditingController(text: existing?.remark ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? l10n.classTeacherAddRemark : l10n.classTeacherEditRemark),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (existing == null)
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(labelText: l10n.studentLabel),
                  items: [
                    for (final s in students) DropdownMenuItem(value: s.id, child: Text(s.fullName)),
                  ],
                  onChanged: (v) {
                    studentId = v;
                    studentName = students.firstWhere((s) => s.id == v).fullName;
                  },
                ),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: InputDecoration(labelText: l10n.categoryLabel),
                items: [for (final c in _categories) DropdownMenuItem(value: c, child: Text(c))],
                onChanged: (v) => category = v ?? category,
              ),
              TextField(
                controller: remarkCtrl,
                decoration: InputDecoration(
                  labelText: l10n.classTeacherRemarkLabel,
                  hintText: l10n.classTeacherRemarkLabel,
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
        ],
      ),
    );

    if (saved != true || studentId == null) return;
    final repo = ref.read(classTeacherRepositoryProvider);
    await repo.saveRemark({
      if (existing != null) 'id': existing.id,
      'studentId': studentId,
      'studentName': studentName.isEmpty ? students.firstWhere((s) => s.id == studentId).fullName : studentName,
      'term': existing?.term ?? 'Term II',
      'remark': remarkCtrl.text.trim(),
      'category': category,
      'status': 'DRAFT',
    });
    ref.invalidate(classTeacherRemarksProvider);
  }
}

class _RemarkCard extends StatelessWidget {
  const _RemarkCard({required this.remark, required this.onEdit});
  final ReportCardRemark remark;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final statusColor = switch (remark.status) {
      'SUBMITTED' => AppColors.info,
      'APPROVED' => AppColors.success,
      _ => AppColors.warning,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(remark.studentName, style: const TextStyle(fontWeight: FontWeight.w700))),
                Chip(label: Text(remark.status), backgroundColor: statusColor.withValues(alpha: 0.15)),
              ],
            ),
            Text('${remark.category} · ${remark.term}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(remark.remark.isEmpty ? l10n.classTeacherNoRemarkYet : remark.remark),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onEdit, child: Text(l10n.editLabel)),
            ),
          ],
        ),
      ),
    );
  }
}
