import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';

class ClassTeacherAttendancePage extends ConsumerStatefulWidget {
  const ClassTeacherAttendancePage({super.key});

  @override
  ConsumerState<ClassTeacherAttendancePage> createState() => _ClassTeacherAttendancePageState();
}

class _ClassTeacherAttendancePageState extends ConsumerState<ClassTeacherAttendancePage> {
  final Map<String, String> _marks = {};
  bool _saving = false;

  List<RollCallStatusOption> _statusOptions(BuildContext context) => [
        RollCallStatusOption(code: 'PRESENT', label: context.l10n.attendancePresent),
        RollCallStatusOption(code: 'ABSENT', label: context.l10n.attendanceAbsent),
        RollCallStatusOption(code: 'SICK', label: context.l10n.attendanceSick),
        RollCallStatusOption(code: 'LATE', label: context.l10n.attendanceLate),
        RollCallStatusOption(code: 'EXCUSED', label: context.l10n.attendanceExcused),
      ];

  List<RollCallStudent> _toRollCallStudents(List<ClassStudent> students) => [
        for (final s in students)
          RollCallStudent(
            id: s.id,
            fullName: s.fullName,
            admissionNo: s.admissionNo,
            gender: s.gender,
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(classTeacherStudentsProvider);

    return ErpPageScaffold(
      title: context.l10n.classTeacherDailyAttendance,
      subtitle: context.l10n.classTeacherDailyAttendanceSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: _saving ? null : () => studentsAsync.whenData((s) => _save(_toRollCallStudents(s))),
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.fact_check_outlined, size: 18),
          label: Text(context.l10n.rollCallSubmitRegister),
        ),
      ],
      child: studentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 10),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.classTeacherCouldNotLoadRoster,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(classTeacherStudentsProvider), child: Text(context.l10n.retry)),
        ),
        data: (students) {
          if (students.isEmpty) {
            return ErpEmptyState(title: context.l10n.studentsLabel, message: context.l10n.classTeacherClassRosterEmpty, icon: Icons.school_outlined);
          }
          for (final s in students) {
            _marks.putIfAbsent(s.id, () => 'PRESENT');
          }
          final roster = _toRollCallStudents(students);
          final statusOptions = _statusOptions(context);
          return RollCallRegisterTable(
            students: roster,
            marks: _marks,
            statusOptions: statusOptions,
            onMarkChanged: (id, code) => setState(() => _marks[id] = code),
            toolbar: Align(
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
            summaryBuilder: (ctx, visible) {
              int count(String code) => visible.where((s) => (_marks[s.id] ?? 'PRESENT') == code).length;
              return [
                RollCallSummaryChip(label: ctx.l10n.attendancePresent, count: count('PRESENT'), color: AppColors.success),
                RollCallSummaryChip(label: ctx.l10n.attendanceAbsent, count: count('ABSENT'), color: Colors.red.shade600),
                RollCallSummaryChip(label: ctx.l10n.attendanceSick, count: count('SICK'), color: Colors.orange.shade600),
                RollCallSummaryChip(label: ctx.l10n.attendanceLate, count: count('LATE'), color: Colors.amber.shade700),
                RollCallSummaryChip(label: ctx.l10n.attendanceExcused, count: count('EXCUSED'), color: Colors.blue.shade400),
              ];
            },
          );
        },
      ),
    );
  }

  Future<void> _save(List<RollCallStudent> students) async {
    if (students.isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(classTeacherRepositoryProvider);
      final marks = {for (final s in students) s.id: _marks[s.id] ?? 'PRESENT'};
      await repo.saveAttendance(marks);
      ref.invalidate(classTeacherDashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.rollCallSavedCount(students.length))));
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
