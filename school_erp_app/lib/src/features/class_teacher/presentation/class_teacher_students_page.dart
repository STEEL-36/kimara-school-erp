import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class ClassTeacherStudentsPage extends ConsumerWidget {
  const ClassTeacherStudentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(classTeacherStudentsProvider);
    final assignmentAsync = ref.watch(classTeacherAssignmentProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.classTeacherStudentsTitle,
      subtitle: assignmentAsync.maybeWhen(
        data: (a) => a != null ? context.l10n.classTeacherRosterLabel(a.classLabel) : context.l10n.classTeacherAssignedClassRoster,
        orElse: () => context.l10n.classTeacherViewOnlyProfiles,
      ),
      showBack: true,
      child: studentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 8),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.classTeacherCouldNotLoadStudents,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(classTeacherStudentsProvider), child: Text(context.l10n.retry)),
        ),
        data: (students) {
          if (students.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.studentsLabel,
              message: context.l10n.classTeacherNoStudentsAssignedYet,
              icon: Icons.school_outlined,
            );
          }
          return ListView.separated(
            itemCount: students.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) => _StudentTile(student: students[i]),
          );
        },
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});
  final ClassStudent student;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: context.sisPrimaryContainer,
          child: Text(student.fullName.isNotEmpty ? student.fullName[0] : '?', style: TextStyle(color: context.sisPrimary)),
        ),
        title: Text(student.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${student.admissionNo} · ${student.gender} · ${student.studentStatus}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/students/${student.id}'),
      ),
    );
  }
}
