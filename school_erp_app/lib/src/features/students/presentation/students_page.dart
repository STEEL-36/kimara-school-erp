import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/student_profile_sheet.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_data_table.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

Future<void> _openStudent(BuildContext context, WidgetRef ref, Student student) async {
  StudentDetail? detail;
  try {
    detail = await ref.read(studentDetailProvider(student.id).future);
  } catch (_) {}
  if (!context.mounted) return;
  await showStudentProfileSheet(context, student, detail: detail);
}

class StudentsPage extends ConsumerWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final students = ref.watch(studentsProvider);
    final l10n = context.l10n;

    return ErpPageScaffold(
      title: l10n.studentsDirectoryTitle,
      subtitle: l10n.studentsDirectorySubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go('/students/batch'),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(l10n.batchRegistration),
        ),
        FilledButton.tonalIcon(
          onPressed: () => context.go('/students/admit'),
          icon: const Icon(Icons.person_add_alt_1, size: 18),
          label: Text(l10n.addStudent),
        ),
      ],
      scrollBody: false,
      child: students.when(
        data: (items) => ErpDataTable(
            columns: [
              l10n.studentsColumnAdmissionNo,
              l10n.studentsColumnName,
              l10n.studentsColumnType,
              l10n.studentsColumnClass,
              l10n.studentsColumnStream,
              l10n.studentsColumnStatus,
            ],
            rows: items
                .map((s) => [
                      s.admissionNo,
                      s.fullName,
                      s.studentType,
                      s.className,
                      s.streamName,
                      s.studentStatus.replaceAll('_', ' '),
                    ])
                .toList(),
            emptyMessage: l10n.noStudentsRegisteredYet,
            searchHint: l10n.searchStudents,
            onRowTap: (index) => _openStudent(context, ref, items[index]),
          ),
        loading: () => const ErpTableSkeleton(rows: 8),
        error: (error, _) => ErpEmptyState(
          title: l10n.hmCouldNotLoadStudents,
          message: '$error',
          icon: Icons.school_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(studentsProvider), child: Text(l10n.retry)),
        ),
      ),
    );
  }
}
