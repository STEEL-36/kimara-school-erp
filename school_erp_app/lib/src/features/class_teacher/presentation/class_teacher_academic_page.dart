import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class ClassTeacherAcademicPage extends ConsumerWidget {
  const ClassTeacherAcademicPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(classTeacherDashboardProvider);

    return ErpPageScaffold(
      title: context.l10n.classTeacherAcademicMonitoring,
      subtitle: context.l10n.classTeacherAcademicMonitoringSubtitle,
      showBack: true,
      child: overviewAsync.when(
        loading: () => const ErpDashboardSkeleton(),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          if (data['needsAssignment'] == true) {
            return ErpEmptyState(
              title: context.l10n.classTeacherNoClassAssignment,
              message: context.l10n.classTeacherNoClassAssignmentMessage,
              icon: Icons.class_outlined,
            );
          }

          final academic = data['academicSummary'] as Map<String, dynamic>? ?? {};
          final top = (academic['topPerformingStudents'] as List<dynamic>? ?? []).cast<String>();
          final atRisk = (academic['studentsAtRisk'] as List<dynamic>? ?? []).cast<String>();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: context.l10n.classTeacherClassPerformance,
                child: Column(
                  children: [
                    _Row(label: context.l10n.classTeacherClassAverage, value: '${academic['classAverage'] ?? '—'}%'),
                    _Row(label: context.l10n.classTeacherMissingSubjectMarks, value: '${academic['missingMarks'] ?? 0}'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.classTeacherTopPerformingStudents,
                child: top.isEmpty
                    ? Text(context.l10n.classTeacherNoDataYet)
                    : Column(
                        children: [
                          for (final name in top)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.star_outline, color: AppColors.success),
                              title: Text(name),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.classTeacherStudentsRequiringSupport,
                child: atRisk.isEmpty
                    ? Text(context.l10n.classTeacherNoStudentsFlagged)
                    : Column(
                        children: [
                          for (final name in atRisk)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.warning_amber_outlined, color: AppColors.warning),
                              title: Text(name),
                              subtitle: Text(context.l10n.classTeacherDecliningPerformanceOrMissingMarks),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.actionsTitle,
                subtitle: context.l10n.classTeacherNotifySubjectTeachersOrAcademicOffice,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.mail_outline, color: context.sisPrimary),
                      title: Text(context.l10n.classTeacherNotifySubjectTeachersMissingMarks),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.classTeacherNotificationQueued)),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.school_outlined, color: context.sisPrimary),
                      title: Text(context.l10n.classTeacherEscalateToAcademicMaster),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.classTeacherEscalationSent)),
                      ),
                    ),
                  ],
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
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
