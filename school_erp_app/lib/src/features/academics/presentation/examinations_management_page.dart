import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/academic_examination.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/providers/academic_year_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ExaminationsManagementPage extends ConsumerWidget {
  const ExaminationsManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examinationsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.examinationsManagementTitle,
      subtitle: context.l10n.examinationsManagementSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _openCreate(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.examinationsCreateExam),
        ),
      ],
      child: examsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (exams) => ListView.separated(
          itemCount: exams.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
          itemBuilder: (_, i) => _ExamCard(exam: exams[i]),
        ),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _CreateExamDialog());
    if (ok == true) ref.invalidate(examinationsProvider);
  }
}

class _ExamCard extends ConsumerWidget {
  const _ExamCard({required this.exam});
  final Examination exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErpSectionCard(
      title: exam.name,
      subtitle: '${ExamType.labels[exam.examType] ?? exam.examType} · ${exam.className} · ${exam.term}',
      trailing: Chip(label: Text(exam.status)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${exam.startDate} → ${exam.endDate}'),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => _schedule(context, ref),
            icon: const Icon(Icons.event_note, size: 18),
          label: Text(context.l10n.examinationsGenerateExamTimetable),
          ),
        ],
      ),
    );
  }

  Future<void> _schedule(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      final slots = await ref.read(academicStructureRepositoryProvider).generateExamSchedule(examId: exam.id, roleHeader: role);
      ref.invalidate(examinationsProvider);
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(context.l10n.examinationsScheduleGenerated),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in slots)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${s.date} ${s.startTime}–${s.endTime}: ${s.subject} (${s.room}) · ${s.invigilator}'),
                    ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.examinationsClose))],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.exmFailedWithError('$e'))));
    }
  }
}

class _CreateExamDialog extends ConsumerStatefulWidget {
  const _CreateExamDialog();
  @override
  ConsumerState<_CreateExamDialog> createState() => _CreateExamDialogState();
}

class _CreateExamDialogState extends ConsumerState<_CreateExamDialog> {
  final _nameCtrl = TextEditingController();
  String _type = 'MIDTERM';
  String? _className;
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _className ??= ref.watch(academicClassOptionsProvider).firstOrNull;
    if (_startCtrl.text.isEmpty) _startCtrl.text = l10n.exmDefaultStartDate;
    if (_endCtrl.text.isEmpty) _endCtrl.text = l10n.exmDefaultEndDate;
    final year = ref.watch(academicYearProvider);
    return AlertDialog(
      title: Text(l10n.examinationsCreateExamination),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: l10n.resultProcessingExamName)),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(labelText: l10n.examinationsExamType),
              items: ExamType.labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            AcademicClassDropdown(
              value: _className,
              onChanged: (v) => setState(() => _className = v),
            ),
            Text(l10n.examinationsAcademicYear(year)),
            ErpDateField(controller: _startCtrl, label: l10n.examinationsStartDate),
            ErpDateField(controller: _endCtrl, label: l10n.examinationsEndDate),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.examinationsCreate)),
      ],
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).createExamination(
            body: {
              'name': _nameCtrl.text.trim(),
              'examType': _type,
              'academicYear': ref.read(academicYearProvider),
              'term': l10n.exmDefaultTerm,
              'className': _className ?? '',
              'startDate': _startCtrl.text.trim(),
              'endDate': _endCtrl.text.trim(),
            },
            roleHeader: role,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.exmFailedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
