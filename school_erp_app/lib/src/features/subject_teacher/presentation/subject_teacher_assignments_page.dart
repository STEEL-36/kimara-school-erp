import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherAssignmentsPage extends ConsumerWidget {
  const SubjectTeacherAssignmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignmentsAsync = ref.watch(subjectTeacherAssignmentsProvider);
    final timetableAsync = ref.watch(subjectTeacherTimetableProvider);

    return ErpPageScaffold(
      title: context.l10n.subjectTeacherAssignmentsTitle,
      subtitle: context.l10n.subjectTeacherAssignmentsSubtitle,
      showBack: true,
      child: assignmentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: DataTable(
                columns: [
                  DataColumn(label: Text(context.l10n.subjectLabel)),
                  DataColumn(label: Text(context.l10n.hmClass)),
                  DataColumn(label: Text(context.l10n.streamLabel)),
                ],
                rows: [
                  for (final a in items)
                    DataRow(cells: [
                      DataCell(Text(a.subject)),
                      DataCell(Text(a.className)),
                      DataCell(Text(a.streamName)),
                    ]),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(context.l10n.subjectTeacherTeachingTimetable, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            timetableAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text(context.l10n.failedWithError('$e')),
              data: (slots) => Column(
                children: [
                  for (final s in slots)
                    ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: Text(context.l10n.subjectTeacherDayPeriod(s.day, s.period.toString())),
                      subtitle: Text('${s.classLabel} · ${s.room}'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
