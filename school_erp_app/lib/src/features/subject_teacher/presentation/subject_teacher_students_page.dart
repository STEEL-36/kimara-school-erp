import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

class SubjectTeacherStudentsPage extends ConsumerStatefulWidget {
  const SubjectTeacherStudentsPage({super.key});

  @override
  ConsumerState<SubjectTeacherStudentsPage> createState() => _SubjectTeacherStudentsPageState();
}

class _SubjectTeacherStudentsPageState extends ConsumerState<SubjectTeacherStudentsPage> {
  String? _className;
  String? _streamName;

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(subjectTeacherAssignmentsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherStudentSubjectRecords,
      subtitle: context.l10n.subjectTeacherStudentSubjectRecordsSubtitle,
      showBack: true,
      child: assignmentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (assignments) {
          final unit = ref.watch(activeAcademicUnitProvider);
          final scoped = unit == null || unit.isEmpty
              ? assignments
              : assignments.where((a) => classNameBelongsToAcademicUnit(a.className, unit)).toList();
          if (scoped.isEmpty) return ErpEmptyState(title: context.l10n.subjectTeacherNoClasses, message: context.l10n.subjectTeacherNoAssignmentsMessage, icon: Icons.school_outlined);
          _className ??= scoped.first.className;
          _streamName ??= scoped.first.streamName;
          final studentsAsync = ref.watch(subjectTeacherStudentsProvider((className: _className!, streamName: _streamName!)));

          return Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: '${_className!}|${_streamName!}',
                decoration: InputDecoration(labelText: context.l10n.hmClass, prefixIcon: const Icon(Icons.class_outlined)),
                items: [
                  for (final a in scoped)
                    DropdownMenuItem(value: '${a.className}|${a.streamName}', child: Text('${a.className} ${a.streamName}')),
                ],
                onChanged: (v) {
                  final parts = v!.split('|');
                  setState(() {
                    _className = parts[0];
                    _streamName = parts[1];
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: studentsAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
                  data: (students) => ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (_, i) {
                      final s = students[i];
                      return Card(
                        child: ListTile(
                          title: Text(s.fullName),
                          subtitle: Text(context.l10n.subjectTeacherAdmissionAttendanceMarks(s.admissionNo)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/students/${s.id}'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
