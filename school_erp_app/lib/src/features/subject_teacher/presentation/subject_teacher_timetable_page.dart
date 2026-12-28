import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherTimetablePage extends ConsumerWidget {
  const SubjectTeacherTimetablePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timetableAsync = ref.watch(subjectTeacherTimetableProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherMyTimetable,
      subtitle: context.l10n.subjectTeacherTimetableSubtitle,
      showBack: true,
      child: timetableAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (slots) {
          if (slots.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoTimetable,
              message: context.l10n.subjectTeacherNoTimetableMessage,
              icon: Icons.calendar_view_week_outlined,
            );
          }
          final byDay = <String, List<dynamic>>{};
          for (final s in slots) {
            byDay.putIfAbsent(s.day, () => []).add(s);
          }
          return ListView(
            children: [
              for (final day in byDay.keys) ...[
                Text(day, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      for (final s in byDay[day]!)
                        ListTile(
                          leading: CircleAvatar(child: Text('P${s.period}')),
                          title: Text('${s.subject} · ${s.classLabel}'),
                          subtitle: Text(context.l10n.subjectTeacherRoomLabel(s.room)),
                          trailing: const Icon(Icons.schedule_outlined),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ],
          );
        },
      ),
    );
  }
}
