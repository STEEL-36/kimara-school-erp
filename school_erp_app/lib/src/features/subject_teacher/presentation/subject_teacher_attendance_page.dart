import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/domain/subject_teacher_models.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherAttendancePage extends ConsumerStatefulWidget {
  const SubjectTeacherAttendancePage({super.key});

  @override
  ConsumerState<SubjectTeacherAttendancePage> createState() => _SubjectTeacherAttendancePageState();
}

class _SubjectTeacherAttendancePageState extends ConsumerState<SubjectTeacherAttendancePage> {
  SubjectAssignment? _selected;
  final _marks = <String, String>{};
  final _date = DateTime.now().toIso8601String().split('T').first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSelection());
  }

  Future<void> _initSelection() async {
    final assignments = await ref.read(subjectTeacherAssignmentsProvider.future);
    if (!mounted || assignments.isEmpty) return;
    setState(() => _selected = assignments.first);
    await _loadSavedMarks(assignments.first);
  }

  List<RollCallStatusOption> _statusOptions(BuildContext context) => [
        RollCallStatusOption(code: 'PRESENT', label: context.l10n.attendancePresent),
        RollCallStatusOption(code: 'ABSENT', label: context.l10n.attendanceAbsent),
        RollCallStatusOption(code: 'LATE', label: context.l10n.attendanceLate),
      ];

  List<RollCallStudent> _toRollCallStudents(List<SubjectStudent> students) => [
        for (final s in students)
          RollCallStudent(
            id: s.id,
            fullName: s.fullName,
            admissionNo: s.admissionNo,
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(subjectTeacherAssignmentsProvider);
    final studentsAsync = _selected == null
        ? const AsyncValue<List<SubjectStudent>>.data([])
        : ref.watch(subjectTeacherStudentsProvider((
            className: _selected!.className,
            streamName: _selected!.streamName,
          )));

    return ErpPageScaffold(
      title: context.l10n.subjectTeacherSubjectAttendance,
      subtitle: context.l10n.subjectTeacherSubjectAttendanceSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        if (_selected != null)
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.fact_check_outlined, size: 18),
            label: Text(context.l10n.rollCallSubmitRegister),
          ),
      ],
      child: assignmentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 12),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (assignments) {
          if (assignments.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoAssignments,
              message: context.l10n.subjectTeacherNeedAssignmentsBeforeAttendance,
              icon: Icons.event_available_outlined,
            );
          }
          if (_selected == null) {
            return const ErpTableSkeleton(rows: 8);
          }
          return studentsAsync.when(
            loading: () => const ErpTableSkeleton(rows: 12),
            error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
            data: (students) {
              for (final s in students) {
                _marks.putIfAbsent(s.id, () => 'PRESENT');
              }
              if (students.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _assignmentPicker(assignments),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: ErpEmptyState(
                        title: context.l10n.studentsLabel,
                        message: context.l10n.subjectTeacherNoStudentsInClass,
                        icon: Icons.groups_outlined,
                      ),
                    ),
                  ],
                );
              }
              final roster = _toRollCallStudents(students);
              return RollCallRegisterTable(
                students: roster,
                marks: _marks,
                statusOptions: _statusOptions(context),
                showGenderColumn: false,
                onMarkChanged: (id, code) => setState(() => _marks[id] = code),
                toolbar: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _assignmentPicker(assignments),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() {
                          for (final s in roster) {
                            _marks[s.id] = 'PRESENT';
                          }
                        }),
                        child: Text(context.l10n.rollCallMarkAllPresent),
                      ),
                    ),
                  ],
                ),
                summaryBuilder: (ctx, visible) {
                  int count(String code) => visible.where((s) => (_marks[s.id] ?? 'PRESENT') == code).length;
                  return [
                    RollCallSummaryChip(label: ctx.l10n.attendancePresent, count: count('PRESENT'), color: AppColors.success),
                    RollCallSummaryChip(label: ctx.l10n.attendanceAbsent, count: count('ABSENT'), color: Colors.red.shade600),
                    RollCallSummaryChip(label: ctx.l10n.attendanceLate, count: count('LATE'), color: Colors.amber.shade700),
                  ];
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _assignmentPicker(List<SubjectAssignment> assignments) {
    return DropdownButtonFormField<SubjectAssignment>(
      initialValue: _selected,
      decoration: InputDecoration(
        labelText: context.l10n.subjectTeacherClassSubjectLabel,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      items: [
        for (final a in assignments)
          DropdownMenuItem(
            value: a,
            child: Text('${a.subject} · ${a.classLabel} · ${a.streamName}'),
          ),
      ],
      onChanged: (v) async {
        if (v == null) return;
        setState(() {
          _selected = v;
          _marks.clear();
        });
        await _loadSavedMarks(v);
      },
    );
  }

  Future<void> _loadSavedMarks(SubjectAssignment assignment) async {
    final saved = await ref.read(subjectTeacherRepositoryProvider).loadSubjectAttendance(
          className: assignment.className,
          streamName: assignment.streamName,
          date: _date,
        );
    if (!mounted) return;
    setState(() => _marks.addAll(saved));
  }

  Future<void> _save() async {
    if (_selected == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(subjectTeacherRepositoryProvider).saveSubjectAttendance({
        'className': _selected!.className,
        'streamName': _selected!.streamName,
        'date': _date,
        'marks': _marks,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.rollCallSavedCount(_marks.length))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
