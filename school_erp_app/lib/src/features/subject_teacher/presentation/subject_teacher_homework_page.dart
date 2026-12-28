import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

class SubjectTeacherHomeworkPage extends ConsumerWidget {
  const SubjectTeacherHomeworkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(subjectTeacherHomeworkProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherAssignments,
      subtitle: context.l10n.subjectTeacherHomeworkSubtitle,
      showBack: true,
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => items.isEmpty
            ? ErpEmptyState(title: context.l10n.subjectTeacherNoAssignments, message: context.l10n.subjectTeacherNoHomeworkMessage, icon: Icons.assignment_outlined)
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final t = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(t.title),
                      subtitle: Text(context.l10n.subjectTeacherHomeworkRowSubtitle('${t.className} ${t.streamName}', t.dueDate, '${t.totalMarks}', t.type)),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
