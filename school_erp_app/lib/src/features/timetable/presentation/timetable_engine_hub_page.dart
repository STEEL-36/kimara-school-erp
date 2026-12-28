import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/timetable/data/timetable_engine_repository.dart';
import 'package:school_erp_app/src/features/timetable/providers/timetable_engine_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class TimetableEngineHubPage extends ConsumerWidget {
  const TimetableEngineHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(timetableDashboardProvider);
    final listAsync = ref.watch(timetablesListProvider(null));

    return ErpPageScaffold(
      title: context.l10n.timetableEngineTitle,
      subtitle: context.l10n.timetableEngineSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _createTimetable(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.timetableEngineNewTimetable),
        ),
      ],
      child: dashAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 4),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (dash) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = (constraints.maxWidth - AppSpacing.md * 2) / 3;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.timetableEngineActiveTimetables,
                          value: '${dash['activeTimetables'] ?? 0}',
                          icon: Icons.calendar_month_outlined,
                          accentColor: AppColors.seed,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.timetableEngineClashAlerts,
                          value: '${dash['clashCount'] ?? 0}',
                          icon: Icons.warning_amber_outlined,
                          accentColor: AppColors.danger,
                        ),
                      ),
                      SizedBox(
                        width: w,
                        child: ErpStatCard(
                          label: context.l10n.timetableEnginePublished,
                          value: '${dash['publishedCount'] ?? 0}',
                          icon: Icons.publish_outlined,
                          accentColor: AppColors.success,
                        ),
                      ),
                    ],
                  );
                },
              ),
              if ((dash['clashCount'] as int? ?? 0) > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    context.l10n.timetableEngineClashesDetected('${dash['clashCount']}'),
                    style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: listAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text(context.l10n.failedWithError('$e')),
                  data: (items) => ErpSectionCard(
                    title: context.l10n.timetableEngineTimetables,
                    child: items.isEmpty
                        ? Text(context.l10n.timetableEngineNoTimetablesYet)
                        : Column(
                            children: items
                                .map(
                                  (t) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(t['name'] as String? ?? ''),
                                    subtitle: Text(
                                      '${t['status']}'
                                      '${t['combinationCode'] != null ? ' · ${t['combinationCode']}' : ''}',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => context.push('/academics/timetable-engine/${t['id']}'),
                                  ),
                                )
                                .toList(),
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

  Future<void> _createTimetable(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final combination = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.timetableEngineNewTimetable),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, decoration: InputDecoration(labelText: context.l10n.studentsColumnName)),
            TextField(
              controller: combination,
              decoration: InputDecoration(
                labelText: context.l10n.timetableEngineCombinationOptional,
                hintText: context.l10n.timetableEngineCombinationHint,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.examinationsCreate)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final created = await ref.read(timetableEngineRepositoryProvider).createTimetable({
      'name': name.text.trim().isEmpty ? context.l10n.timetableEngineNewTimetable : name.text.trim(),
      if (combination.text.trim().isNotEmpty) 'combinationCode': combination.text.trim().toUpperCase(),
      'classId': 'cls-form3',
      'streamId': 'stream-a',
    });
    name.dispose();
    combination.dispose();
    ref.invalidate(timetablesListProvider);
    ref.invalidate(timetableDashboardProvider);
    if (context.mounted) context.push('/academics/timetable-engine/${created['id']}');
  }
}
