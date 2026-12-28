import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class AcademicAnalyticsPage extends ConsumerWidget {
  const AcademicAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final analyticsAsync = ref.watch(analyticsOverviewProvider);
    return ErpPageScaffold(
      title: l10n.amModAnalyticsTitle,
      subtitle: l10n.amAnalyticsPageSubtitle,
      showBack: true,
      child: analyticsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final subjects = (data['subjectAnalysis'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final rankings = (data['classRankings'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  ErpStatCard(label: l10n.amMetricSchoolAverage, value: '${data['schoolAverage'] ?? '—'}%', icon: Icons.school_outlined, accentColor: AppColors.info),
                  ErpStatCard(label: l10n.amMetricPassRate, value: '${data['passRate'] ?? '—'}%', icon: Icons.check_circle_outline, accentColor: AppColors.success),
                  ErpStatCard(label: l10n.amMetricFailureRate, value: '${data['failureRate'] ?? '—'}%', icon: Icons.cancel_outlined, accentColor: AppColors.danger),
                  ErpStatCard(label: l10n.amMetricResultsProcessed, value: '${data['totalResultsProcessed'] ?? 0}', icon: Icons.leaderboard_outlined, accentColor: SisTheme.primary),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ErpSectionCard(
                title: l10n.amSubjectAnalysis,
                child: SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      barGroups: [
                        for (var i = 0; i < subjects.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: (subjects[i]['average'] as num?)?.toDouble() ?? 0,
                                color: AppColors.info,
                                width: 20,
                              ),
                            ],
                          ),
                      ],
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) => Text(subjects[v.toInt()]['subject'] as String? ?? '', style: const TextStyle(fontSize: 10)),
                          ),
                        ),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.amTopStudents,
                child: Column(
                  children: [
                    for (final r in rankings)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(child: Text('${r['position']}')),
                        title: Text(r['student'] as String? ?? ''),
                        trailing: Text('${r['average']}%'),
                      ),
                    if (rankings.isEmpty) Text(l10n.amGenerateResultsForRankings),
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
