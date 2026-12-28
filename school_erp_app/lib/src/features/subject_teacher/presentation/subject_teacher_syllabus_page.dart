import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherSyllabusPage extends ConsumerWidget {
  const SubjectTeacherSyllabusPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(subjectTeacherSyllabusProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherSyllabusCoverageTitle,
      subtitle: context.l10n.subjectTeacherSyllabusCoverageSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _record(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.subjectTeacherRecordTopic),
        ),
      ],
      child: dataAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final report = data['report'] as Map<String, dynamic>? ?? {};
          final items = (data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: context.l10n.subjectTeacherCoverageSummary,
                child: Column(
                  children: [
                    _Row(label: context.l10n.subjectTeacherCoveragePercent, value: '${report['coveragePercent'] ?? '—'}%'),
                    _Row(label: context.l10n.subjectTeacherCompleted, value: '${report['completedTopics'] ?? 0}'),
                    _Row(label: context.l10n.subjectTeacherRemaining, value: '${report['remainingTopics'] ?? 0}'),
                    _Row(label: context.l10n.subjectTeacherDelayed, value: '${report['delayedCoverage'] ?? 0}'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final t = items[i];
                    return ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(t['topic'] as String? ?? ''),
                      subtitle: Text('${t['className']} ${t['streamName']} · ${t['dateCovered']}'),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final topicCtrl = TextEditingController();
    final assignments = ref.read(subjectTeacherAssignmentsProvider).valueOrNull ?? [];
    final unit = ref.read(activeAcademicUnitProvider);
    final scoped = unit == null || unit.isEmpty
        ? assignments
        : assignments.where((a) => classNameBelongsToAcademicUnit(a.className, unit)).toList();
    String? className = scoped.firstOrNull?.className;
    String? streamName = scoped.firstOrNull?.streamName;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final classStreamOptions = scoped
              .map((a) => '${a.className}|${a.streamName}')
              .toSet()
              .toList();
          final selectedKey = className != null && streamName != null ? '$className|$streamName' : null;
          return AlertDialog(
            title: Text(context.l10n.subjectTeacherRecordTopicCovered),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (classStreamOptions.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: classStreamOptions.contains(selectedKey) ? selectedKey : classStreamOptions.first,
                    decoration: InputDecoration(labelText: context.l10n.hmClass),
                    items: [
                      for (final key in classStreamOptions)
                        DropdownMenuItem(value: key, child: Text(key.replaceAll('|', ' '))),
                    ],
                    onChanged: (v) {
                      final parts = v!.split('|');
                      setLocal(() {
                        className = parts[0];
                        streamName = parts[1];
                      });
                    },
                  )
                else
                  Text(context.l10n.subjectTeacherNoAssignmentsMessage),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: topicCtrl, decoration: InputDecoration(labelText: context.l10n.subjectTeacherTopic)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
              FilledButton(
                onPressed: classStreamOptions.isEmpty ? null : () => Navigator.pop(ctx, true),
                child: Text(context.l10n.save),
              ),
            ],
          );
        },
      ),
    );
    if (saved != true || className == null || streamName == null) {
      topicCtrl.dispose();
      return;
    }
    final topic = topicCtrl.text.trim();
    topicCtrl.dispose();
    await ref.read(subjectTeacherRepositoryProvider).recordCoverage({
      'topic': topic,
      'className': className!,
      'streamName': streamName!,
      'dateCovered': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(subjectTeacherSyllabusProvider);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]),
      );
}
