import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherStudentLeavePage extends ConsumerWidget {
  const SubjectTeacherStudentLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveAsync = ref.watch(subjectTeacherStudentLeaveProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherStudentLeaveTitle,
      subtitle: context.l10n.subjectTeacherStudentLeaveSubtitle,
      showBack: true,
      child: leaveAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoActiveLeave,
              message: context.l10n.subjectTeacherNoActiveLeaveMessage,
              icon: Icons.event_busy_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final l = items[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event_busy_outlined, color: AppColors.warning),
                  title: Text(l.studentName),
                  subtitle: Text('${l.classLabel}\n${l.departureDate} → ${l.returnDate}\n${l.reason}'),
                  isThreeLine: true,
                  trailing: Chip(label: Text(l.status)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
