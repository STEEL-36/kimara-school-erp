import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';

class SubjectTeacherAssessmentsPage extends ConsumerWidget {
  const SubjectTeacherAssessmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(subjectTeacherAssessmentsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherAssessmentsTitle,
      subtitle: context.l10n.subjectTeacherAssessmentsSubtitle,
      showBack: true,
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final a = items[i];
            return Card(
              child: ListTile(
                title: Text(a.name),
                subtitle: Text(context.l10n.subjectTeacherAssessmentsRowSubtitle('${a.className} ${a.streamName}', a.type.replaceAll('_', ' '), '${a.maxMarks}', '${a.weightPercent}')),
                trailing: Chip(label: Text(a.status), backgroundColor: a.status == 'OPEN' ? AppColors.warning.withValues(alpha: 0.2) : null),
              ),
            );
          },
        ),
      ),
    );
  }
}
