import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';

class SubjectTeacherReportsPage extends ConsumerWidget {
  const SubjectTeacherReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(subjectTeacherReportsProvider);
    return ErpPageScaffold(
      title: context.l10n.subjectTeacherReportsTitle,
      subtitle: context.l10n.subjectTeacherReportsSubtitle,
      showBack: true,
      child: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final perf = data['subjectPerformanceReport'] as Map<String, dynamic>? ?? {};
          final passFail = data['passFailReport'] as Map<String, dynamic>? ?? {};
          final grades = data['gradeAnalysis'] as Map<String, dynamic>? ?? {};
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: context.l10n.subjectTeacherSubjectPerformanceReport,
                child: Column(
                  children: [
                    _Row(context.l10n.classTeacherClassAverage, '${perf['classAverage'] ?? '—'}%'),
                    _Row(context.l10n.passRateLabel, '${passFail['pass'] ?? perf['passRate'] ?? '—'}%'),
                    _Row(context.l10n.subjectTeacherFailRate, '${passFail['fail'] ?? perf['failureRate'] ?? '—'}%'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ErpSectionCard(
                title: context.l10n.subjectTeacherGradeAnalysis,
                child: Column(
                  children: [for (final e in grades.entries) _Row(context.l10n.subjectTeacherGradeLabel(e.key), context.l10n.subjectTeacherStudentsCount('${e.value}'))],
                ),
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
