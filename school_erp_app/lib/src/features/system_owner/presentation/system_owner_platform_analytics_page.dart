import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Multi-school platform analytics for system owners.
class SystemOwnerPlatformAnalyticsPage extends ConsumerWidget {
  const SystemOwnerPlatformAnalyticsPage({super.key});

  static String _tzs(dynamic v) {
    final n = (v as num?)?.toInt() ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
    return '$n';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(systemOwnerPlatformAnalyticsProvider);
    return ErpPageScaffold(
      title: l10n.soPlatformAnalyticsTitle,
      subtitle: l10n.soPlatformAnalyticsSubtitle,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/system-owner/schools'),
          icon: const Icon(Icons.domain_outlined, size: 18),
          label: Text(l10n.soManageSchools),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.soCouldNotLoadPlatformAnalytics,
          error: e,
          icon: Icons.analytics_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(systemOwnerPlatformAnalyticsProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (data) {
          final summary = data['platformSummary'] as Map<String, dynamic>? ?? {};
          final schools = (data['schoolBreakdown'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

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
                      label: l10n.schools,
                      value: '${summary['activeSchools'] ?? 0}/${summary['totalSchools'] ?? 0}',
                      icon: Icons.domain_outlined,
                      accentColor: SisTheme.primary,
                      hint: l10n.soActiveTotalHint,
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ErpStatCard(
                      label: l10n.studentsLabel,
                      value: '${summary['totalStudents'] ?? 0}',
                      icon: Icons.school_outlined,
                      accentColor: AppColors.info,
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ErpStatCard(
                      label: l10n.staff,
                      value: '${summary['totalStaff'] ?? 0}',
                      icon: Icons.groups_outlined,
                      accentColor: AppColors.secondary,
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ErpStatCard(
                      label: l10n.soFeesCollected,
                      value: '${_tzs(summary['feesCollectedTzs'])} TZS',
                      icon: Icons.payments_outlined,
                      accentColor: AppColors.success,
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: ErpStatCard(
                      label: l10n.soCollectionRate,
                      value: '${summary['collectionPercent'] ?? 0}%',
                      icon: Icons.percent_outlined,
                      accentColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ErpSectionCard(
                title: l10n.soOutstandingFeesPlatform,
                child: Text(
                  l10n.soOutstandingPendingWorkflows('${_tzs(summary['outstandingFeesTzs'])}', '${summary['pendingWorkflows'] ?? 0}'),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.soPerSchoolBreakdown,
                child: Column(
                  children: [
                    for (final school in schools)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          school['isActive'] == false ? Icons.domain_disabled_outlined : Icons.domain_outlined,
                          color: school['isActive'] == false ? Theme.of(context).colorScheme.outline : SisTheme.primary,
                        ),
                        title: Text(school['schoolName'] as String? ?? l10n.school),
                        subtitle: Text(
                          l10n.soSchoolBreakdownSubtitle(
                            '${school['structureType'] ?? ''}',
                            '${school['students'] ?? 0}',
                            '${school['passRate'] ?? '—'}',
                            '${_tzs(school['feesCollectedTzs'])}',
                          ),
                        ),
                        isThreeLine: school['error'] != null,
                        trailing: school['schoolId'] != null
                            ? TextButton(
                                onPressed: () => context.go('/system-owner/schools/${school['schoolId']}'),
                                child: Text(l10n.open),
                              )
                            : null,
                      ),
                    if (schools.isEmpty) Text(l10n.soNoSchoolsYet),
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
