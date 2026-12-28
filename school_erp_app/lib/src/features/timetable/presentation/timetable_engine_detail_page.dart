import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/timetable/data/timetable_engine_repository.dart';
import 'package:school_erp_app/src/features/timetable/providers/timetable_engine_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class TimetableEngineDetailPage extends ConsumerWidget {
  const TimetableEngineDetailPage({super.key, required this.timetableId});

  final String timetableId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(timetableDetailProvider(timetableId));

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.timetableEngineDetailTitle,
      showBack: true,
      actions: [
        PopupMenuButton<String>(
          onSelected: (v) => _action(context, ref, v),
          itemBuilder: (_) => [
            PopupMenuItem(value: 'generate', child: Text(context.l10n.timetableEngineAutoGenerate)),
            PopupMenuItem(value: 'submit', child: Text(context.l10n.timetableEngineSubmitForReview)),
            PopupMenuItem(value: 'approve', child: Text(context.l10n.timetableEngineAcademicApproval)),
            PopupMenuItem(value: 'publish', child: Text(context.l10n.timetablePublish)),
          ],
        ),
      ],
      child: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (detail) {
          final clashes = (detail['clashes'] as List? ?? []).cast<Map<String, dynamic>>();
          final entries = (detail['entries'] as List? ?? []).cast<Map<String, dynamic>>();
          return ListView(
            children: [
              ErpSectionCard(
                title: detail['name'] as String? ?? context.l10n.timetableEngineTimetables,
                subtitle: context.l10n.classTeacherStatusLabel('${detail['status']}'),
                child: Text(
                  detail['combinationCode'] != null
                      ? context.l10n.timetableEngineALevelCombination('${detail['combinationCode']}')
                      : context.l10n.timetableEngineClassTimetable,
                ),
              ),
              if (clashes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                ErpSectionCard(
                  title: context.l10n.timetableEngineClashesCount(clashes.length),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: clashes
                        .map((c) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text('• ${c['message']}', style: const TextStyle(color: AppColors.danger)),
                            ))
                        .toList(),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              ErpSectionCard(
                title: context.l10n.timetableEngineSchedulePeriods(entries.length),
                child: entries.isEmpty
                    ? Text(context.l10n.timetableEngineNoEntries)
                    : Column(
                        children: entries
                            .map(
                              (e) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${e['dayOfWeek']} P${e['periodNumber']} — ${e['subjectName']}'),
                                subtitle: Text('${e['teacherName']} · ${e['roomName']} · ${e['classLabel']}'),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _action(BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(timetableEngineRepositoryProvider);
    try {
      switch (action) {
        case 'generate':
          await repo.generate(timetableId);
        case 'submit':
          await repo.submitReview(timetableId);
        case 'approve':
          await repo.approve(timetableId);
        case 'publish':
          await repo.publish(timetableId);
      }
      ref.invalidate(timetableDetailProvider(timetableId));
      ref.invalidate(timetableDashboardProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.timetableEngineDoneAction(action))));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}
