import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_form.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/services/modules/modules_repository.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';

/// Fedena-style daily attendance register (class roll call).
class AttendanceRegisterPage extends ConsumerStatefulWidget {
  const AttendanceRegisterPage({super.key});

  @override
  ConsumerState<AttendanceRegisterPage> createState() => _AttendanceRegisterPageState();
}

class _AttendanceRegisterPageState extends ConsumerState<AttendanceRegisterPage> {
  String? _classKey;
  DateTime _date = DateTime.now();
  final Map<String, String> _marks = {};
  bool _saving = false;

  String _classLabel(Student s) => '${s.className} ${s.streamName}'.trim();

  List<RollCallStatusOption> _statusOptions(BuildContext context) => [
        RollCallStatusOption(code: 'PRESENT', label: context.l10n.attendancePresent),
        RollCallStatusOption(code: 'ABSENT', label: context.l10n.attendanceAbsent),
        RollCallStatusOption(code: 'LATE', label: context.l10n.attendanceLate),
      ];

  List<RollCallStudent> _toRollCallStudents(List<Student> students) => [
        for (final s in students)
          RollCallStudent(
            id: s.id,
            fullName: s.fullName,
            admissionNo: s.admissionNo,
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsProvider);

    return ErpPageScaffold(
      title: context.l10n.attendanceRegisterTitle,
      subtitle: context.l10n.attendanceRegisterSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: _saving ? null : () => studentsAsync.whenData((all) => _save(all)),
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.fact_check_outlined, size: 18),
          label: Text(context.l10n.rollCallSubmitRegister),
        ),
      ],
      child: studentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 12),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hmCouldNotLoadStudents,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(studentsProvider), child: Text(context.l10n.retry)),
        ),
        data: (all) {
          final unit = ref.watch(activeAcademicUnitProvider);
          final scoped = unit == null || unit.isEmpty
              ? all
              : all.where((s) => classNameBelongsToAcademicUnit(s.className, unit)).toList();
          final classes = scoped.map(_classLabel).toSet().toList()..sort();
          if (classes.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.attendanceNoClasses,
              message: context.l10n.attendanceNoClassesMessage,
              icon: Icons.school_outlined,
            );
          }
          _classKey ??= classes.first;
          final roster = scoped.where((s) => _classLabel(s) == _classKey).toList()
            ..sort((a, b) => a.fullName.compareTo(b.fullName));

          for (final s in roster) {
            _marks.putIfAbsent(s.id, () => 'PRESENT');
          }

          final classKey = _classKey!;
          final tableStudents = _toRollCallStudents(roster);
          final statusOptions = _statusOptions(context);

          return RollCallRegisterTable(
            students: tableStudents,
            marks: _marks,
            statusOptions: statusOptions,
            showGenderColumn: false,
            onMarkChanged: (id, code) => setState(() => _marks[id] = code),
            toolbar: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdaptiveFormRow(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: classKey,
                      decoration: InputDecoration(
                        labelText: context.l10n.hmClass,
                        prefixIcon: const Icon(Icons.class_outlined),
                        isDense: true,
                      ),
                      items: [for (final c in classes) DropdownMenuItem(value: c, child: Text(c))],
                      onChanged: (v) => setState(() {
                        _classKey = v;
                        _marks.clear();
                      }),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _date,
                            firstDate: DateTime(_date.year - 1),
                            lastDate: DateTime(_date.year + 1),
                          );
                          if (picked != null) setState(() => _date = picked);
                        },
                        icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(
                          '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() {
                      for (final s in tableStudents) {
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
      ),
    );
  }

  Future<void> _save(List<Student> students) async {
    if (_classKey == null) return;
    final roster = students.where((s) => _classLabel(s) == _classKey).toList();
    final present = roster.where((s) => (_marks[s.id] ?? 'PRESENT') == 'PRESENT').length;
    final absent = roster.where((s) => (_marks[s.id] ?? 'PRESENT') == 'ABSENT').length;
    final late = roster.where((s) => (_marks[s.id] ?? 'PRESENT') == 'LATE').length;
    final dateStr =
        '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

    setState(() => _saving = true);
    try {
      final marks = {for (final s in roster) s.id: _marks[s.id] ?? 'PRESENT'};
      await ref.read(modulesRepositoryProvider).markAttendance(
            className: _classKey!,
            date: dateStr,
            present: present,
            absent: absent,
            late: late,
            marks: marks,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.rollCallSavedCount(roster.length))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.saveFailed(e.toString()))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
