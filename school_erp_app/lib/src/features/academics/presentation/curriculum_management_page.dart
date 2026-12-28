import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/curriculum.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class CurriculumManagementPage extends ConsumerWidget {
  const CurriculumManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(curriculumSubjectsProvider);
    final assignmentsAsync = ref.watch(subjectAssignmentsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.curriculumSubjectsTitle,
      subtitle: context.l10n.curriculumSubjectsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _addSubject(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.curriculumAddSubject),
        ),
      ],
      child: subjectsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (subjects) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ErpSectionCard(
              title: context.l10n.curriculumSubjectCatalog,
              subtitle: context.l10n.curriculumSubjectsCount(subjects.length),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(context.l10n.curriculumCode)),
                    DataColumn(label: Text(context.l10n.studentsColumnName)),
                    DataColumn(label: Text(context.l10n.curriculumCategory)),
                    DataColumn(label: Text(context.l10n.curriculumType)),
                  ],
                  rows: [
                    for (final s in subjects)
                      DataRow(cells: [
                        DataCell(Text(s.code)),
                        DataCell(Text(s.name)),
                        DataCell(Text(s.category)),
                        DataCell(Chip(label: Text(SubjectTypeLabels.labels[s.subjectType] ?? s.subjectType))),
                      ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text(context.l10n.curriculumSubjectAssignments, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _assignSubject(context, ref, subjects),
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(context.l10n.curriculumAssignSubject),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: assignmentsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text(context.l10n.failedWithError('$e')),
                data: (assignments) => ListView.separated(
                  itemCount: assignments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final a = assignments[i];
                    return ListTile(
                      tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      title: Text(a.subjectName),
                      subtitle: Text('${a.className} ${a.streamName} · ${a.teacherName}'),
                      leading: const Icon(Icons.subject_outlined),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSubject(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _SubjectFormDialog());
    if (ok == true) ref.invalidate(curriculumSubjectsProvider);
  }

  Future<void> _assignSubject(BuildContext context, WidgetRef ref, List<CurriculumSubject> subjects) async {
    if (subjects.isEmpty) return;
    final ok = await showDialog<bool>(context: context, builder: (_) => _AssignDialog(subjects: subjects));
    if (ok == true) ref.invalidate(subjectAssignmentsProvider);
  }
}

class _SubjectFormDialog extends ConsumerStatefulWidget {
  const _SubjectFormDialog();
  @override
  ConsumerState<_SubjectFormDialog> createState() => _SubjectFormDialogState();
}

class _SubjectFormDialogState extends ConsumerState<_SubjectFormDialog> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: 'Sciences');
  String _type = 'COMPULSORY';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.curriculumAddSubject),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: context.l10n.curriculumSubjectName)),
          TextField(controller: _codeCtrl, decoration: InputDecoration(labelText: context.l10n.curriculumCode)),
          TextField(controller: _categoryCtrl, decoration: InputDecoration(labelText: context.l10n.curriculumCategory)),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: context.l10n.curriculumSubjectType),
            items: SubjectTypeLabels.labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(context.l10n.save)),
      ],
    );
  }

  Future<void> _save() async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).createCurriculumSubject(
          body: {'name': _nameCtrl.text.trim(), 'code': _codeCtrl.text.trim(), 'category': _categoryCtrl.text.trim(), 'subjectType': _type},
          roleHeader: role,
        );
    if (mounted) Navigator.pop(context, true);
  }
}

class _AssignDialog extends ConsumerStatefulWidget {
  const _AssignDialog({required this.subjects});
  final List<CurriculumSubject> subjects;
  @override
  ConsumerState<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends ConsumerState<_AssignDialog> {
  late String _subjectName;
  String? _className;
  final _teacherCtrl = TextEditingController();
  final _streamCtrl = TextEditingController(text: 'A');

  @override
  void initState() {
    super.initState();
    _subjectName = widget.subjects.first.name;
  }

  @override
  void dispose() {
    _teacherCtrl.dispose();
    _streamCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _className ??= ref.watch(academicClassOptionsProvider).firstOrNull;
    return AlertDialog(
      title: Text(context.l10n.curriculumAssignSubject),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _subjectName,
            items: widget.subjects.map((s) => DropdownMenuItem(value: s.name, child: Text(s.name))).toList(),
            onChanged: (v) => setState(() => _subjectName = v ?? _subjectName),
          ),
          TextField(controller: _teacherCtrl, decoration: InputDecoration(labelText: context.l10n.teacherAllocationTeacher)),
          AcademicClassDropdown(
            value: _className,
            onChanged: (v) => setState(() => _className = v),
          ),
          TextField(controller: _streamCtrl, decoration: InputDecoration(labelText: context.l10n.hmStream)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(context.l10n.curriculumAssign)),
      ],
    );
  }

  Future<void> _save() async {
    final subject = widget.subjects.firstWhere((s) => s.name == _subjectName);
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).createSubjectAssignment(
          body: {
            'subjectId': subject.id,
            'subjectName': subject.name,
            'teacherName': _teacherCtrl.text.trim(),
            'className': _className ?? '',
            'streamName': _streamCtrl.text.trim(),
          },
          roleHeader: role,
        );
    if (mounted) Navigator.pop(context, true);
  }
}
