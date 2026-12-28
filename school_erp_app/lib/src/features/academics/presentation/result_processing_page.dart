import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/result_bundle.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ResultProcessingPage extends ConsumerWidget {
  const ResultProcessingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(resultsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.resultProcessingTitle,
      subtitle: context.l10n.resultProcessingSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _generate(context, ref),
          icon: const Icon(Icons.play_arrow, size: 18),
          label: Text(context.l10n.resultProcessingGenerateResults),
        ),
      ],
      child: resultsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (bundles) {
          if (bundles.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.resultProcessingNoResultsYet,
              message: context.l10n.resultProcessingNoResultsMessage,
              icon: Icons.leaderboard_outlined,
            );
          }
          return ListView.separated(
            itemCount: bundles.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
            itemBuilder: (_, i) => _BundleCard(bundle: bundles[i]),
          );
        },
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final examCtrl = TextEditingController();
    String? className;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final exams = await ref.read(academicStructureRepositoryProvider).listExaminations(roleHeader: role);
    if (!context.mounted) return;
    String? selectedExamId;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Text(context.l10n.resultProcessingGenerateResults),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (exams.isNotEmpty)
                    DropdownButtonFormField<String?>(
                      initialValue: selectedExamId,
                      decoration: InputDecoration(labelText: context.l10n.resultProcessingExaminationOptional),
                      items: [
                        DropdownMenuItem(value: null, child: Text(context.l10n.resultProcessingByExamName)),
                        ...exams.map(
                          (e) => DropdownMenuItem(
                            value: e.id,
                            child: Text('${e.name} · ${e.className}'),
                          ),
                        ),
                      ],
                      onChanged: (v) => setLocal(() => selectedExamId = v),
                    ),
                  TextField(
                    controller: examCtrl,
                    decoration: InputDecoration(labelText: context.l10n.resultProcessingExamName, hintText: context.l10n.resultProcessingExamNameHint),
                  ),
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => setLocal(() => className = v),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.resultProcessingGenerate)),
              ],
            ),
          );
        },
      ),
    );
    if (ok != true) {
      examCtrl.dispose();
      return;
    }
    try {
      await ref.read(academicStructureRepositoryProvider).generateResults(
            examName: examCtrl.text.trim(),
            className: className ?? '',
            roleHeader: role,
            examinationId: selectedExamId,
          );
      ref.invalidate(resultsProvider);
      ref.invalidate(analyticsOverviewProvider);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.resultProcessingResultsGenerated)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      examCtrl.dispose();
    }
  }
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({required this.bundle});
  final ResultBundle bundle;

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: '${bundle.examName} · ${bundle.className}',
      subtitle: '${bundle.term} · ${bundle.academicYear}',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text(context.l10n.resultProcessingPos)),
            DataColumn(label: Text(context.l10n.studentsColumnName)),
            DataColumn(label: Text(context.l10n.resultProcessingAverage)),
            DataColumn(label: Text(context.l10n.resultProcessingGrade)),
            DataColumn(label: Text(context.l10n.resultProcessingGpa)),
            const DataColumn(label: Text('Standing')),
          ],
          rows: [
            for (final r in bundle.results)
              DataRow(cells: [
                DataCell(Text('${r.position}')),
                DataCell(Text(r.studentName)),
                DataCell(Text('${r.average}%')),
                DataCell(Text(r.grade)),
                DataCell(Text('${r.gpa}')),
                DataCell(Text(r.division)),
              ]),
          ],
        ),
      ),
    );
  }
}
