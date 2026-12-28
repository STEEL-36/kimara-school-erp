import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_progress_ring.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_trend_chart.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Unified school-wide statistics for headmaster oversight.
class HeadmasterSchoolStatisticsPage extends ConsumerWidget {
  const HeadmasterSchoolStatisticsPage({super.key});

  static String _tzs(dynamic v) {
    final n = (v as num?)?.toInt() ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headmasterStatisticsProvider);
    return ErpPageScaffold(
      title: l10n.hmSchoolStatisticsTitle,
      subtitle: l10n.hmSchoolStatisticsSubtitle,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/executive'),
          icon: const Icon(Icons.insights_outlined, size: 18),
          label: Text(l10n.hmExecutiveView),
        ),
      ],
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(
          title: l10n.hmCouldNotLoadStatistics,
          error: e,
          icon: Icons.analytics_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(headmasterStatisticsProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (data) => _StatisticsBody(data: data, tzs: _tzs),
      ),
    );
  }
}

class _StatisticsBody extends StatelessWidget {
  const _StatisticsBody({required this.data, required this.tzs});
  final Map<String, dynamic> data;
  final String Function(dynamic) tzs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final students = data['studentStatistics'] as Map<String, dynamic>? ?? {};
    final academics = data['academicStatistics'] as Map<String, dynamic>? ?? {};
    final staff = data['staffStatistics'] as Map<String, dynamic>? ?? {};
    final discipline = data['disciplineStatistics'] as Map<String, dynamic>? ?? {};
    final operations = data['operationsStatistics'] as Map<String, dynamic>? ?? {};
    final finance = data['financeSummary'] as Map<String, dynamic>? ?? {};
    final highlights = data['highlights'] as Map<String, dynamic>? ?? {};
    final mix = (data['enrollmentMix'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final trend = (data['admissionTrend'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: 160,
              child: ErpStatCard(
                label: l10n.financeTotalStudents,
                value: '${students['totalStudents'] ?? '—'}',
                icon: Icons.school_outlined,
                accentColor: SisTheme.primary,
              ),
            ),
            SizedBox(
              width: 160,
              child: ErpStatCard(
                label: l10n.passRateLabel,
                value: '${highlights['passRate'] ?? academics['passRate'] ?? '—'}%',
                icon: Icons.grade_outlined,
                accentColor: AppColors.success,
              ),
            ),
            SizedBox(
              width: 160,
              child: ErpStatCard(
                label: l10n.hmAttendance,
                value: '${highlights['attendancePercent'] ?? academics['studentAttendancePercent'] ?? '—'}%',
                icon: Icons.event_available_outlined,
                accentColor: AppColors.info,
              ),
            ),
            SizedBox(
              width: 160,
              child: ErpStatCard(
                label: l10n.financeCollected,
                value: '${tzs(finance['totalFeesCollectedTzs'])} TZS',
                icon: Icons.payments_outlined,
                accentColor: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 900;
            final rings = ErpSectionCard(
              title: l10n.hmKeyRatios,
              child: Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.lg,
                children: [
                  AnalyticsProgressRing(
                    label: l10n.passRateLabel,
                    percent: (highlights['passRate'] as num?)?.toDouble() ?? 0,
                    color: AppColors.success,
                  ),
                  AnalyticsProgressRing(
                    label: l10n.financeFeeCollection,
                    percent: (highlights['feeCollectionPercent'] as num?)?.toDouble() ?? 0,
                    color: AppColors.info,
                  ),
                  AnalyticsProgressRing(
                    label: l10n.hmHostelOccupancy,
                    percent: (highlights['hostelOccupancyPercent'] as num?)?.toDouble() ?? 0,
                    color: SisTheme.primary,
                  ),
                  AnalyticsProgressRing(
                    label: l10n.hmAttendance,
                    percent: (highlights['attendancePercent'] as num?)?.toDouble() ?? 0,
                  ),
                ],
              ),
            );
            final enrollment = ErpSectionCard(
              title: l10n.hmEnrollmentBreakdown,
              child: Column(
                children: [
                  for (final item in mix)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(child: Text(item['label'] as String? ?? '')),
                          Text('${item['value'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  const Divider(height: AppSpacing.lg),
                  _MetricRow(l10n.hmNewAdmissions(DateTime.now().year), '${students['newAdmissions'] ?? 0}'),
                  _MetricRow(l10n.hmTransfersIn, '${students['transfersIn'] ?? 0}'),
                  _MetricRow(l10n.hmTransfersWithdrawals, '${students['transfersOut'] ?? 0}'),
                  _MetricRow(l10n.hmActiveStudents, '${students['activeStudents'] ?? 0}'),
                ],
              ),
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: enrollment),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: rings),
                ],
              );
            }
            return Column(children: [enrollment, const SizedBox(height: AppSpacing.lg), rings]);
          },
        ),
        if (trend.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          ErpSectionCard(
            title: l10n.hmAdmissionsTrend6Months,
            child: AnalyticsTrendChart(
              title: l10n.hmNewAdmissionsTitle,
              points: trend
                  .map((p) => (label: p['label'] as String? ?? '', value: (p['count'] as num?) ?? 0))
                  .toList(),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        ErpSectionCard(
          title: l10n.navAcademics,
          child: Column(
            children: [
              _MetricRow(l10n.hmSchoolAverage, '${academics['schoolAverage'] ?? '—'}%'),
              _MetricRow(l10n.passRateLabel, '${academics['passRate'] ?? '—'}%'),
              _MetricRow(l10n.hmFailureRate, '${academics['failureRate'] ?? '—'}%'),
              _MetricRow(l10n.hmUpcomingExams, '${academics['upcomingExams'] ?? 0}'),
              _MetricRow(l10n.hmPendingAcademicApprovals, '${academics['pendingAcademicApprovals'] ?? 0}'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.hmStaffAndFinance,
          child: Column(
            children: [
              _MetricRow(l10n.hmTotalStaff, '${staff['totalStaff'] ?? '—'}'),
              _MetricRow(l10n.hmTeachersPresentToday, '${staff['teachersPresentToday'] ?? '—'}'),
              _MetricRow(l10n.hmTeachersAbsentToday, '${staff['teachersAbsentToday'] ?? '—'}'),
              _MetricRow(l10n.hmPendingLeaveRequests, '${staff['staffLeaveRequests'] ?? 0}'),
              const Divider(height: AppSpacing.lg),
              _MetricRow(l10n.financeCollected, '${tzs(finance['totalFeesCollectedTzs'])} TZS'),
              _MetricRow(l10n.financeOutstandingFees, '${tzs(finance['outstandingFeesTzs'])} TZS'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.hmDisciplineAndOperations,
          child: Column(
            children: [
              _MetricRow(l10n.hmActiveDisciplineCases, '${discipline['activeCases'] ?? 0}'),
              _MetricRow(l10n.hmSuspensions, '${discipline['suspensions'] ?? 0}'),
              _MetricRow(l10n.hmExpulsionsPendingApproval, '${discipline['expulsionsPendingApproval'] ?? 0}'),
              const Divider(height: AppSpacing.lg),
              _MetricRow(l10n.hmHostelOccupancy, '${operations['hostelOccupancyPercent'] ?? '—'}%'),
              _MetricRow(l10n.hmVehiclesOnRoute, '${operations['vehiclesActive'] ?? 0}'),
              _MetricRow(l10n.hmClinicVisitsToday, '${operations['clinicVisitsToday'] ?? 0}'),
              _MetricRow(l10n.hmMedicalAlerts, '${operations['medicalAlerts'] ?? 0}'),
              _MetricRow(l10n.hmGateClearancePending, '${operations['securityIncidents'] ?? 0}'),
              _MetricRow(l10n.hmPendingWorkflows, '${operations['pendingWorkflows'] ?? 0}'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        OperationsCommandCenterView(
          commandCenter: data['commandCenter'] as Map<String, dynamic>?,
          variant: OperationsCenterVariant.director,
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
