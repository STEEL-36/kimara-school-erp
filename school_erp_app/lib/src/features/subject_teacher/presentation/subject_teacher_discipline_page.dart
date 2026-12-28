import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherDisciplinePage extends ConsumerWidget {
  const SubjectTeacherDisciplinePage({super.key});

  static const _severities = ['LOW', 'MEDIUM', 'HIGH'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(subjectTeacherDisciplineProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherDisciplineReferrals,
      subtitle: context.l10n.subjectTeacherDisciplineReferralsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _refer(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.subjectTeacherNewReferral),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoReferrals,
              message: context.l10n.subjectTeacherNoReferralsMessage,
              icon: Icons.gavel_outlined,
              action: FilledButton(onPressed: () => _refer(context, ref), child: Text(context.l10n.subjectTeacherNewReferral)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final r = items[i];
              return Card(
                child: ListTile(
                  title: Text(r.studentName),
                  subtitle: Text('${r.subject} · ${r.className} ${r.streamName}\n${r.incidentDate}: ${r.description}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Chip(label: Text(r.severity), backgroundColor: AppColors.warning.withValues(alpha: 0.15)),
                      Text(r.status, style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _refer(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    String? className;
    final streamCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var severity = _severities.first;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setState) => AlertDialog(
              title: Text(context.l10n.subjectTeacherDisciplineReferral),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.studentNameLabel)),
                    AcademicClassDropdown(
                      value: className,
                      onChanged: (v) => setState(() => className = v),
                    ),
                    TextField(controller: streamCtrl, decoration: InputDecoration(labelText: context.l10n.streamLabel)),
                    TextField(controller: subjectCtrl, decoration: InputDecoration(labelText: context.l10n.subjectLabel)),
                    TextField(controller: descCtrl, decoration: InputDecoration(labelText: context.l10n.subjectTeacherIncidentDescription), maxLines: 3),
                    DropdownButtonFormField<String>(
                      initialValue: severity,
                      decoration: InputDecoration(labelText: context.l10n.subjectTeacherSeverity),
                      items: [for (final s in _severities) DropdownMenuItem(value: s, child: Text(s))],
                      onChanged: (v) => setState(() => severity = v ?? severity),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.submit)),
              ],
            ),
          );
        },
      ),
    );
    if (saved != true) return;
    await ref.read(subjectTeacherRepositoryProvider).createDisciplineReferral({
      'studentName': nameCtrl.text.trim(),
      'className': className ?? '',
      'streamName': streamCtrl.text.trim(),
      'subject': subjectCtrl.text.trim(),
      'incidentDate': DateTime.now().toIso8601String().split('T').first,
      'description': descCtrl.text.trim(),
      'severity': severity,
    });
    ref.invalidate(subjectTeacherDisciplineProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.subjectTeacherReferralSubmitted)));
    }
  }
}
