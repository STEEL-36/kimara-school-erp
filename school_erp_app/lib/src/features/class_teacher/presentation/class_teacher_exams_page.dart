import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class ClassTeacherExamsPage extends ConsumerWidget {
  const ClassTeacherExamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(classTeacherDashboardProvider);
    final studentsAsync = ref.watch(classTeacherStudentsProvider);

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.classTeacherExamMonitoring,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.classTeacherExamMonitoring,
        showBack: true,
        child: ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(
            title: context.l10n.classTeacherExamMonitoring,
            showBack: true,
            child: ErpEmptyState(title: context.l10n.classTeacherNoClassAssignment, message: '${data['error']}'),
          );
        }

        final academic = data['academicSummary'] as Map<String, dynamic>? ?? {};
        final classLabel = (data['assignment'] as Map?)?['classLabel'] ?? context.l10n.classTeacherYourClass;
        final pendingMarks = academic['pendingMarks'] ?? academic['marksPendingApproval'] ?? 0;
        final classAverage = academic['classAverage'] ?? academic['averageScore'] ?? '—';

        return studentsAsync.when(
          loading: () => ErpPageScaffold(
            title: context.l10n.classTeacherExamMonitoring,
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => ErpPageScaffold(
            title: context.l10n.classTeacherExamMonitoring,
            showBack: true,
            child: ErpEmptyState(title: context.l10n.error, error: e),
          ),
          data: (students) {
            final total = students.length;
            final registered = students.where((s) => s.studentStatus == 'ACTIVE').length;

            return ErpPageScaffold(
              title: context.l10n.classTeacherExamMonitoring,
              subtitle: context.l10n.classTeacherViewOnlySubtitle(classLabel),
              showBack: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: SisTheme.radiusLg,
                      border: Border.all(color: context.sisBorder),
                    ),
                    child: Text(
                      context.l10n.classTeacherExamMonitoringNotice,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ErpSectionCard(
                    title: context.l10n.classTeacherClassParticipation,
                    child: Column(
                      children: [
                        _StatRow(label: context.l10n.classTeacherStudentsInClass, value: '$total'),
                        _StatRow(label: context.l10n.classTeacherActiveExamEligible, value: '$registered / $total'),
                        _StatRow(label: context.l10n.classTeacherPendingMarkApprovals, value: '$pendingMarks'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ErpSectionCard(
                    title: context.l10n.classTeacherRecentResultsViewOnly,
                    child: Column(
                      children: [
                        _StatRow(label: context.l10n.classTeacherClassAverage, value: '$classAverage'),
                        _StatRow(
                          label: context.l10n.classTeacherStudentsBelowPassMark,
                          value: '${academic['belowPassCount'] ?? academic['studentsBelowPass'] ?? '—'}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))],
      ),
    );
  }
}
