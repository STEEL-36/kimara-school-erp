import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/class_teacher/data/class_teacher_repository.dart';
import 'package:school_erp_app/src/features/class_teacher/domain/class_teacher_models.dart';
import 'package:school_erp_app/src/features/class_teacher/providers/class_teacher_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ClassTeacherPromotionsPage extends ConsumerWidget {
  const ClassTeacherPromotionsPage({super.key});

  static const _options = ['PROMOTE', 'REPEAT', 'TRANSFER_STREAM'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(classTeacherPromotionsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.classTeacherPromotionRecommendations,
      subtitle: context.l10n.classTeacherPromotionRecommendationsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _recommend(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.classTeacherRecommend),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.classTeacherNoRecommendationsYet,
              message: context.l10n.classTeacherNoRecommendationsYetMessage,
              icon: Icons.trending_up_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => _PromotionTile(rec: items[i]),
          );
        },
      ),
    );
  }

  Future<void> _recommend(BuildContext context, WidgetRef ref) async {
    final students = await ref.read(classTeacherStudentsProvider.future);
    if (!context.mounted || students.isEmpty) return;

    String? studentId;
    var studentName = '';
    var recommendation = _options.first;
    final remarksCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.classTeacherPromotionRecommendation),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: context.l10n.studentLabel),
                items: [for (final s in students) DropdownMenuItem(value: s.id, child: Text(s.fullName))],
                onChanged: (v) {
                  studentId = v;
                  studentName = students.firstWhere((s) => s.id == v).fullName;
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: recommendation,
                decoration: InputDecoration(labelText: context.l10n.classTeacherRecommendation),
                items: [for (final o in _options) DropdownMenuItem(value: o, child: Text(o.replaceAll('_', ' ')))],
                onChanged: (v) => recommendation = v ?? recommendation,
              ),
              TextField(
                controller: remarksCtrl,
                decoration: InputDecoration(labelText: context.l10n.classTeacherRemarksEvidence),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.submit)),
        ],
      ),
    );

    if (saved != true || studentId == null) return;
    await ref.read(classTeacherRepositoryProvider).createPromotion({
      'studentId': studentId,
      'studentName': studentName,
      'recommendation': recommendation,
      'remarks': remarksCtrl.text.trim(),
    });
    ref.invalidate(classTeacherPromotionsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.classTeacherRecommendationSubmitted)));
    }
  }
}

class _PromotionTile extends StatelessWidget {
  const _PromotionTile({required this.rec});
  final PromotionRecommendation rec;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rec.studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('${rec.recommendation.replaceAll('_', ' ')} · ${rec.status}'),
            if (rec.remarks.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(rec.remarks),
            ],
          ],
        ),
      ),
    );
  }
}
