import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class ClassTeacherAnalyticsPage extends ConsumerWidget {
  const ClassTeacherAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(classTeacherAnalyticsProvider);

    return ErpPageScaffold(
      title: context.l10n.classTeacherAnalyticsTitle,
      subtitle: context.l10n.classTeacherAnalyticsSubtitle,
      showBack: true,
      child: analyticsAsync.when(
        loading: () => const ErpDashboardSkeleton(),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final subjects = (data['subjectPerformance'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final trend = (data['attendanceTrend'] as List<dynamic>? ?? []).cast<num>();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: data['classLabel'] as String? ?? context.l10n.classTeacherClassOverview,
                child: Column(
                  children: [
                    _Row(label: context.l10n.classTeacherClassAverage, value: '${data['classAverage'] ?? '—'}%'),
                    _Row(label: context.l10n.studentsLabel, value: '${data['studentCount'] ?? '—'}'),
                    _Row(label: context.l10n.classTeacherDisciplineCases, value: '${data['disciplineCases'] ?? 0}'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.subjectTeacherSubjectPerformanceReport,
                child: Column(
                  children: [
                    for (final s in subjects)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(child: Text(s['subject'] as String? ?? '')),
                            SizedBox(
                              width: 120,
                              child: LinearProgressIndicator(
                                value: ((s['average'] as num? ?? 0) / 100).clamp(0.0, 1.0),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${s['average']}%'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.classTeacherAttendanceTrendLast7Days,
                child: SizedBox(
                  height: 180,
                  child: trend.isEmpty
                      ? Center(child: Text(context.l10n.classTeacherNoTrendData))
                      : LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) => FlLine(color: context.sisBorder, strokeWidth: 1),
                            ),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: [for (var i = 0; i < trend.length; i++) FlSpot(i.toDouble(), trend[i].toDouble())],
                                isCurved: true,
                                color: Theme.of(context).colorScheme.primary,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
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
