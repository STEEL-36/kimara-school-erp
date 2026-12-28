import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ClassTeacherDisciplinePage extends ConsumerWidget {
  const ClassTeacherDisciplinePage({super.key});

  static const _types = ['MISCONDUCT', 'LATE', 'UNIFORM', 'OTHER'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(classTeacherDisciplineProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.classTeacherDisciplineTitle,
      subtitle: context.l10n.classTeacherDisciplineSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _record(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.classTeacherNewRecord),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.classTeacherNoDisciplineRecords,
              message: context.l10n.classTeacherNoDisciplineRecordsMessage,
              icon: Icons.gavel_outlined,
              action: FilledButton(onPressed: () => _record(context, ref), child: Text(context.l10n.classTeacherNewRecord)),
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
                  subtitle: Text('${r.incidentDate} · ${r.incidentType}\n${r.description}'),
                  isThreeLine: true,
                  trailing: Text(r.actionTaken, style: Theme.of(context).textTheme.labelSmall),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final studentIdCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final actionCtrl = TextEditingController();
    final loggedLabel = context.l10n.classTeacherLogged;
    var incidentType = _types.first;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(context.l10n.classTeacherDisciplineRecord),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: studentIdCtrl, decoration: InputDecoration(labelText: context.l10n.classTeacherStudentIdOptional)),
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.studentNameLabel)),
                DropdownButtonFormField<String>(
                  initialValue: incidentType,
                  decoration: InputDecoration(labelText: context.l10n.classTeacherIncidentType),
                  items: [for (final t in _types) DropdownMenuItem(value: t, child: Text(t))],
                  onChanged: (v) => setState(() => incidentType = v ?? incidentType),
                ),
                TextField(controller: descCtrl, decoration: InputDecoration(labelText: context.l10n.classTeacherDescription), maxLines: 3),
                TextField(controller: actionCtrl, decoration: InputDecoration(labelText: context.l10n.classTeacherActionTaken)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
          ],
        ),
      ),
    );
    if (saved != true) return;
    await ref.read(classTeacherRepositoryProvider).createDiscipline({
      'studentId': studentIdCtrl.text.trim(),
      'studentName': nameCtrl.text.trim(),
      'incidentDate': DateTime.now().toIso8601String().split('T').first,
      'incidentType': incidentType,
      'description': descCtrl.text.trim(),
      'actionTaken': actionCtrl.text.trim().isEmpty ? loggedLabel : actionCtrl.text.trim(),
    });
    ref.invalidate(classTeacherDisciplineProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.classTeacherDisciplineRecordSaved)));
    }
  }
}
