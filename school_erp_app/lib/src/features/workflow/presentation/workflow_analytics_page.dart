import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/workflow/data/workflow_repository.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_dashboard.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_form.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class WorkflowAnalyticsPage extends ConsumerStatefulWidget {
  const WorkflowAnalyticsPage({super.key});

  @override
  ConsumerState<WorkflowAnalyticsPage> createState() => _WorkflowAnalyticsPageState();
}

class _WorkflowAnalyticsPageState extends ConsumerState<WorkflowAnalyticsPage> {
  final _boardingController = TextEditingController();
  final _medicalController = TextEditingController();
  final _dayScholarController = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _boardingController.dispose();
    _medicalController.dispose();
    _dayScholarController.dispose();
    super.dispose();
  }

  void _initFromProfiles(Map<String, dynamic> profiles) {
    if (_initialized) return;
    _boardingController.text = '${profiles['BOARDING'] ?? 72}';
    _medicalController.text = '${profiles['MEDICAL'] ?? 24}';
    _dayScholarController.text = '${profiles['DAY_SCHOLAR'] ?? 48}';
    _initialized = true;
  }

  Future<void> _saveProfiles(String role) async {
    final l10n = context.l10n;
    final boarding = int.tryParse(_boardingController.text.trim());
    final medical = int.tryParse(_medicalController.text.trim());
    final day = int.tryParse(_dayScholarController.text.trim());
    if (boarding == null || medical == null || day == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.workflowEnterValidSlaHours)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(workflowRepositoryProvider).updateSlaProfiles(
            role: role,
            boardingHours: boarding,
            medicalHours: medical,
            dayScholarHours: day,
          );
      ref.invalidate(workflowSlaProfilesProvider(role));
      ref.invalidate(workflowTrendAnalyticsProvider((role: role, days: 7, slaHours: 48)));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowSlaProfilesUpdated)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedWithError('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final role = (session == null || session.roles.isEmpty) ? UserRole.administration.name : session.roles.first.name;
    final isAdmin = role == UserRole.administration.name || role == UserRole.superAdmin.name;
    final analyticsAsync = ref.watch(workflowAnalyticsProvider(role));
    final trendAsync = ref.watch(workflowTrendAnalyticsProvider((role: role, days: 7, slaHours: 48)));
    final profileAsync = ref.watch(workflowSlaProfilesProvider(role));

    return ErpPageScaffold(
      eyebrow: l10n.intelligenceEyebrow,
      title: l10n.workflowAnalyticsTitle,
      subtitle: l10n.workflowAnalyticsSubtitle,
      actions: [
        if (isAdmin)
          FilledButton.tonalIcon(
            onPressed: () => context.go('/workflow/policy-settings'),
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: Text(l10n.policyLabel),
          ),
      ],
      child: analyticsAsync.when(
          loading: () => const ErpDashboardSkeleton(),
          error: (error, _) => Text(l10n.workflowFailedAnalytics('$error')),
          data: (data) {
            final totals = Map<String, dynamic>.from(data['totals'] as Map? ?? {});
            final rates = Map<String, dynamic>.from(data['rates'] as Map? ?? {});
            final operational = Map<String, dynamic>.from(data['operational'] as Map? ?? {});
            final stageFunnel = (data['stageFunnel'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

            final approved = ((totals['approved'] as num?) ?? 0).toDouble();
            final rejected = ((totals['rejected'] as num?) ?? 0).toDouble();
            final pending = ((totals['pending'] as num?) ?? 0).toDouble();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdaptiveDashboardGrid(
                  desktopColumns: 4,
                  tabletColumns: 2,
                  children: [
                    ErpStatCard(
                      label: l10n.workflowTotalRequests,
                      value: '${totals['requests'] ?? 0}',
                      icon: Icons.hub_outlined,
                      accentColor: AppColors.info,
                    ),
                    ErpStatCard(
                      label: l10n.approvalRateLabel,
                      value: '${(((rates['approvalRate'] as num?) ?? 0) * 100).toStringAsFixed(1)}%',
                      icon: Icons.check_circle_outline,
                      accentColor: AppColors.success,
                    ),
                    ErpStatCard(
                      label: l10n.rejectionRateLabel,
                      value: '${(((rates['rejectionRate'] as num?) ?? 0) * 100).toStringAsFixed(1)}%',
                      icon: Icons.cancel_outlined,
                      accentColor: AppColors.danger,
                    ),
                    ErpStatCard(
                      label: l10n.workflowAvgActionsPerRequest,
                      value: ((operational['avgActionsPerRequest'] as num?) ?? 0).toStringAsFixed(2),
                      icon: Icons.analytics_outlined,
                      accentColor: AppColors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                ErpSectionCard(
                  title: l10n.outcomeDistribution,
                  child: SizedBox(
                      height: 220,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(value: approved, title: l10n.approvedLabel),
                            PieChartSectionData(value: pending, title: l10n.pendingLabel),
                            PieChartSectionData(value: rejected, title: l10n.rejectedLabel),
                          ],
                        ),
                      ),
                    ),
                ),
                const SizedBox(height: AppSpacing.xl),
                ErpSectionCard(
                  title: l10n.stageFunnelLabel,
                  child: SizedBox(
                      height: 260,
                      child: BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          barGroups: [
                            for (var i = 0; i < stageFunnel.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: ((stageFunnel[i]['count'] as num?) ?? 0).toDouble(),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                ),
                const SizedBox(height: AppSpacing.xl),
                trendAsync.when(
                  loading: () => ErpSectionCard(
                    title: l10n.workflowSlaProfiles,
                    child: const ErpChartSkeleton(height: 120),
                  ),
                  error: (error, _) => ErpSectionCard(
                    title: l10n.workflowSlaProfiles,
                    child: Text(l10n.trendUnavailable('$error')),
                  ),
                  data: (trend) {
                    final profiles = Map<String, dynamic>.from(trend['slaProfileHours'] as Map? ?? const {});
                    final breachesByType =
                        Map<String, dynamic>.from(trend['slaBreachesByType'] as Map? ?? const {});
                    return ErpSectionCard(
                      title: l10n.workflowSlaProfilesByType,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: profiles.entries
                                  .map((e) => Chip(label: Text(l10n.workflowSlaHoursEntry(e.key, '${e.value}'))))
                                  .toList(),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: breachesByType.entries
                                  .map((e) => Chip(label: Text(l10n.workflowBreachEntry(e.key, '${e.value}'))))
                                  .toList(),
                            ),
                          ],
                        ),
                    );
                  },
                ),
                if (isAdmin) ...[
                  const SizedBox(height: AppSpacing.xl),
                  profileAsync.when(
                    loading: () => ErpSectionCard(
                      title: l10n.workflowSlaPolicyControls,
                      child: const ErpChartSkeleton(height: 100),
                    ),
                    error: (error, _) => ErpSectionCard(
                      title: l10n.workflowSlaPolicyControls,
                      child: Text(l10n.workflowFailedLoadingSla('$error')),
                    ),
                    data: (settings) {
                      final profiles = Map<String, dynamic>.from(settings['profiles'] as Map? ?? const {});
                      _initFromProfiles(profiles);
                      return ErpSectionCard(
                        title: l10n.workflowAdminSlaPolicyControls,
                        subtitle: l10n.workflowAdjustHoursPerCategory,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.sm),
                              AdaptiveFormRow(
                                children: [
                                  TextField(
                                    controller: _boardingController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(labelText: l10n.workflowBoardingHours),
                                  ),
                                  TextField(
                                    controller: _medicalController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(labelText: l10n.workflowMedicalHours),
                                  ),
                                  TextField(
                                    controller: _dayScholarController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(labelText: l10n.workflowDayScholarHours),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: _saving ? null : () => _saveProfiles(role),
                                child: Text(_saving ? l10n.savingLabel : l10n.workflowUpdateSlaPolicies),
                              ),
                            ],
                          ),
                      );
                    },
                  ),
                ],
              ],
            );
          },
        ),
    );
  }
}
