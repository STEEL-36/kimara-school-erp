import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/presentation/widgets/academic_master_view_toggle.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Academic Master command centre — teaching & learning KPIs only.
class AcademicMasterDashboardPage extends ConsumerWidget {
  const AcademicMasterDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(academicMasterDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.amDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.amHubTitle,
        subtitle: l10n.amLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.amHubTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(academicMasterDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final academic = data['academicOverview'] as Map<String, dynamic>? ?? {};
        final exams = data['examinationOverview'] as Map<String, dynamic>? ?? {};
        final perf = data['performanceAnalytics'] as Map<String, dynamic>? ?? {};
        final attendance = data['attendanceOverview'] as Map<String, dynamic>? ?? {};
        final pending = data['pendingApprovals'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.amHubTitle,
          subtitle: l10n.amDashboardSubtitle,
          scrollBody: true,
          actions: const [
            AcademicMasterViewToggle(),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.financeWelcome(firstName),
                message: l10n.amWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionTitle(title: l10n.amSectionAcademicOverview),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(
                items: [
                  _Kpi(l10n.amKpiTotalStudents, '${academic['totalStudents'] ?? '—'}', Icons.groups_outlined, AppColors.info),
                  _Kpi(l10n.amKpiEnrolledStudents, '${academic['enrolledStudents'] ?? '—'}', Icons.verified_outlined, AppColors.success),
                  _Kpi(l10n.amKpiTotalTeachers, '${academic['totalTeachers'] ?? '—'}', Icons.person_outline, AppColors.secondary),
                  _Kpi(l10n.amKpiTotalSubjects, '${academic['totalSubjects'] ?? '—'}', Icons.subject_outlined, AppColors.accent),
                  _Kpi(l10n.amKpiTotalClasses, '${academic['totalClasses'] ?? '—'}', Icons.class_outlined, SisTheme.primary),
                  _Kpi(l10n.amKpiAcademicYear, '${academic['activeAcademicYear'] ?? '—'}', Icons.calendar_today_outlined, AppColors.success),
                  _Kpi(l10n.amKpiCurrentTerm, '${academic['currentTerm'] ?? '—'}', Icons.date_range_outlined, AppColors.warning),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 900;
                  final left = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionTitle(title: l10n.amSectionExaminationOverview),
                      const SizedBox(height: AppSpacing.md),
                      _KpiGrid(
                        items: [
                          _Kpi(l10n.amKpiUpcomingExams, '${exams['upcomingExams'] ?? 0}', Icons.upcoming_outlined, AppColors.info),
                          _Kpi(l10n.amKpiOngoingExams, '${exams['ongoingExams'] ?? 0}', Icons.play_circle_outline, AppColors.warning),
                          _Kpi(l10n.amKpiPendingMarks, '${exams['pendingMarksSubmission'] ?? 0}', Icons.edit_note_outlined, AppColors.danger),
                          _Kpi(l10n.amKpiResultsApproval, '${exams['pendingResultsApproval'] ?? 0}', Icons.rule_outlined, SisTheme.primary),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionTitle(title: l10n.amSectionPerformanceAnalytics),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: l10n.amSchoolPerformance,
                        child: Column(
                          children: [
                            _MetricRow(label: l10n.amMetricSchoolAverage, value: '${perf['schoolAverage'] ?? '—'}%'),
                            _MetricRow(label: l10n.amMetricPassRate, value: '${perf['passRate'] ?? '—'}%'),
                            _MetricRow(label: l10n.amMetricFailureRate, value: '${perf['failureRate'] ?? '—'}%'),
                            _MetricRow(label: l10n.amMetricBestClass, value: '${perf['bestPerformingClass'] ?? '—'}'),
                            _MetricRow(label: l10n.amMetricWorstClass, value: '${perf['worstPerformingClass'] ?? '—'}'),
                            _MetricRow(label: l10n.amMetricBestSubject, value: '${perf['bestPerformingSubject'] ?? '—'}'),
                            _MetricRow(label: l10n.amMetricWorstSubject, value: '${perf['worstPerformingSubject'] ?? '—'}'),
                          ],
                        ),
                      ),
                    ],
                  );
                  final right = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionTitle(title: l10n.amSectionAttendanceOverview),
                      const SizedBox(height: AppSpacing.md),
                      _KpiGrid(
                        compact: true,
                        items: [
                          _Kpi(l10n.amKpiStudentAttendance, '${attendance['studentAttendancePercent'] ?? '—'}%', Icons.school_outlined, AppColors.success),
                          _Kpi(l10n.amKpiTeacherAttendance, '${attendance['teacherAttendancePercent'] ?? '—'}%', Icons.co_present_outlined, AppColors.info),
                          _Kpi(l10n.amKpiChronicAbsenteeism, '${attendance['chronicAbsenteeismAlerts'] ?? 0}', Icons.warning_amber_outlined, AppColors.danger),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ErpSectionCard(
                        title: l10n.amPendingApprovals,
                        subtitle: l10n.amPendingApprovalsSubtitle,
                        child: Column(
                          children: [
                            _ApprovalTile(
                              icon: Icons.how_to_reg_outlined,
                              label: l10n.amApprovalPendingAdmissions,
                              count: pending['pendingAdmissions'] as int? ?? 0,
                              route: '/academics/pending-admissions',
                            ),
                            _ApprovalTile(
                              icon: Icons.schedule_outlined,
                              label: l10n.amApprovalTimetable,
                              count: pending['timetableApprovals'] as int? ?? 0,
                              route: '/academics/timetable-engine',
                            ),
                            _ApprovalTile(
                              icon: Icons.fact_check_outlined,
                              label: l10n.amApprovalMarks,
                              count: pending['marksApprovals'] as int? ?? 0,
                              route: '/academics/marks',
                            ),
                            _ApprovalTile(
                              icon: Icons.trending_up_outlined,
                              label: l10n.amApprovalPromotions,
                              count: pending['promotionApprovals'] as int? ?? 0,
                              route: '/academics/promotions',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      TextButton.icon(
                        onPressed: () => context.go('/communication-center'),
                        icon: const Icon(Icons.notifications_outlined),
                        label: Text(l10n.doViewAllAlerts),
                      ),
                    ],
                  );
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: left),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: right),
                      ],
                    );
                  }
                  return Column(children: [left, const SizedBox(height: AppSpacing.xl), right]);
                },
              ),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.academic,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.amDailyWorkflow,
                subtitle: l10n.amDailyWorkflowSubtitle,
                child: Column(
                  children: [
                    _QuickLink(
                      icon: Icons.how_to_reg_outlined,
                      label: l10n.amQuickReviewAdmissions,
                      route: '/academics/pending-admissions',
                    ),
                    _QuickLink(
                      icon: Icons.school_outlined,
                      label: l10n.amQuickManageStudents,
                      route: '/academics/students',
                    ),
                    _QuickLink(
                      icon: Icons.fact_check_outlined,
                      label: l10n.amQuickApproveMarks,
                      route: '/academics/marks',
                    ),
                    _QuickLink(
                      icon: Icons.event_available_outlined,
                      label: l10n.amQuickMonitorAttendance,
                      route: '/academics/attendance/register',
                    ),
                    _QuickLink(
                      icon: Icons.schedule_outlined,
                      label: l10n.amQuickTimetableApprovals,
                      route: '/academics/timetable-engine',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: context.sisTextPrimary,
          ),
    );
  }
}

class _Kpi {
  const _Kpi(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.items, this.compact = false});
  final List<_Kpi> items;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = compact
            ? (constraints.maxWidth > 720 ? 3 : 1)
            : (constraints.maxWidth > 960 ? 3 : (constraints.maxWidth > 560 ? 2 : 1));
        final w = cols == 1
            ? double.infinity
            : (constraints.maxWidth - AppSpacing.md * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: items
              .map(
                (k) => SizedBox(
                  width: w,
                  child: ErpStatCard(
                    label: k.label,
                    value: k.value,
                    icon: k.icon,
                    accentColor: k.color,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.sisTextSecondary))),
          Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: context.sisTextPrimary)),
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 20, color: context.sisPrimary),
      title: Text(label),
      trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
      onTap: () => context.go(route),
    );
  }
}

class _ApprovalTile extends StatelessWidget {
  const _ApprovalTile({required this.icon, required this.label, required this.count, required this.route});
  final IconData icon;
  final String label;
  final int count;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: context.sisPrimaryContainer,
        child: Icon(icon, size: 18, color: context.sisPrimary),
      ),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(label: Text('$count'), visualDensity: VisualDensity.compact),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: context.sisTextSecondary),
        ],
      ),
      onTap: () => context.go(route),
    );
  }
}
