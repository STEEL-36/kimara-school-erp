import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/promotion.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class PromotionsPage extends ConsumerWidget {
  const PromotionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingPromotionsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.promotionsTitle,
      subtitle: context.l10n.promotionsSubtitle,
      showBack: true,
      child: pendingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(title: context.l10n.promotionsNoPending, message: context.l10n.promotionsNoPendingMessage, icon: Icons.task_alt_outlined);
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => _PromotionCard(candidate: items[i]),
          );
        },
      ),
    );
  }
}

class _PromotionCard extends ConsumerWidget {
  const _PromotionCard({required this.candidate});
  final PromotionCandidate candidate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meetsCriteria = candidate.averageScore >= 50 && candidate.attendancePercent >= 75 && candidate.subjectPassRate >= 50;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(candidate.studentName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text(context.l10n.promotionsRecommendation(candidate.currentClass, candidate.proposedClass, candidate.recommendation)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                _MetricChip(label: context.l10n.resultProcessingAverage, value: '${candidate.averageScore}%', ok: candidate.averageScore >= 50),
                _MetricChip(label: context.l10n.attendanceLabel, value: '${candidate.attendancePercent}%', ok: candidate.attendancePercent >= 75),
                _MetricChip(label: context.l10n.passRateLabel, value: '${candidate.subjectPassRate}%', ok: candidate.subjectPassRate >= 50),
              ],
            ),
            if (!meetsCriteria)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(context.l10n.promotionsCriteriaNotMet, style: const TextStyle(color: AppColors.warning)),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => _action(context, ref, action: 'repeat'), child: Text(context.l10n.promotionsRepeat)),
                if (candidate.recommendation == 'GRADUATE')
                  TextButton(onPressed: () => _action(context, ref, action: 'graduate'), child: Text(context.l10n.promotionsGraduate)),
                const SizedBox(width: 8),
                FilledButton(onPressed: () => _action(context, ref, action: 'promote'), child: Text(context.l10n.hmPromote)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _action(BuildContext context, WidgetRef ref, {required String action}) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final repo = ref.read(academicStructureRepositoryProvider);
    switch (action) {
      case 'repeat':
        await repo.repeatPromotion(id: candidate.id, roleHeader: role);
      case 'graduate':
        await repo.graduatePromotion(id: candidate.id, roleHeader: role);
      default:
        await repo.approvePromotion(id: candidate.id, roleHeader: role);
    }
    ref.invalidate(pendingPromotionsProvider);
    if (context.mounted) {
      final label = switch (action) {
        'repeat' => context.l10n.promotionsMarkedRepeat,
        'graduate' => context.l10n.promotionsGraduated,
        _ => context.l10n.promotionsApproved,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label)));
    }
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value, required this.ok});
  final String label;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(ok ? Icons.check_circle : Icons.warning_amber, size: 16, color: ok ? AppColors.success : AppColors.warning),
      label: Text('$label: $value'),
    );
  }
}
