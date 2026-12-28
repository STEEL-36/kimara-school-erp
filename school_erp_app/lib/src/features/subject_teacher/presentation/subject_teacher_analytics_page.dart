import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherAnalyticsPage extends ConsumerWidget {
  const SubjectTeacherAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(subjectTeacherAnalyticsProvider);
    return ErpPageScaffold(
      title: context.l10n.subjectTeacherAnalyticsTitle,
      subtitle: context.l10n.subjectTeacherAnalyticsSubtitle,
      showBack: true,
      child: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final grades = data['gradeDistribution'] as Map<String, dynamic>? ?? {};
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: context.l10n.subjectTeacherPerformanceOverview,
                child: Column(
                  children: [
                    _Row(context.l10n.classTeacherClassAverage, '${data['classAverage'] ?? '—'}%'),
                    _Row(context.l10n.passRateLabel, '${data['passRate'] ?? '—'}%'),
                    _Row(context.l10n.subjectTeacherFailureRate, '${data['failureRate'] ?? '—'}%'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.subjectTeacherGradeDistribution,
                child: Column(
                  children: [
                    for (final e in grades.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            SizedBox(width: 24, child: Text('${e.key}:')),
                            Expanded(child: LinearProgressIndicator(value: (e.value as num).toDouble() / 30)),
                            const SizedBox(width: 8),
                            Text('${e.value}'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.subjectTeacherHighPerformers,
                child: Column(children: [for (final n in (data['highPerformers'] as List<dynamic>? ?? [])) ListTile(contentPadding: EdgeInsets.zero, title: Text('$n'))]),
              ),
              ErpSectionCard(
                title: context.l10n.subjectTeacherNeedsIntervention,
                child: Column(children: [for (final n in (data['strugglingStudents'] as List<dynamic>? ?? [])) ListTile(contentPadding: EdgeInsets.zero, title: Text('$n'))]),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]),
      );
}
