import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Fee structures from the finance API (MySQL when enabled on server).
class FinanceCategoriesPage extends ConsumerWidget {
  const FinanceCategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final structuresAsync = ref.watch(feeStructuresProvider);

    return ErpPageScaffold(
      title: context.l10n.financeFeeCategories,
      subtitle: context.l10n.financeFeeCategoriesSubtitle,
      showBack: true,
      child: structuresAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.financeCouldNotLoadFeeStructures,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(feeStructuresProvider),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.financeNoFeeStructures,
              message: context.l10n.financeNoFeeStructuresMessage,
              icon: Icons.label_off_outlined,
            );
          }
          return ErpSectionCard(
            title: context.l10n.financeActiveFeeStructures,
            child: Column(
              children: [
                for (final item in items) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.label_outline),
                    title: Text(item['name'] as String? ?? context.l10n.financeFeeStructure),
                    subtitle: Text(
                      '${item['termLabel'] ?? item['term_label'] ?? '—'} · '
                      'TZS ${item['amountTzs'] ?? item['amount_tzs'] ?? '—'}'
                      '${item['className'] != null || item['class_name'] != null ? ' · ${item['className'] ?? item['class_name']}' : ''}',
                    ),
                    trailing: Chip(
                      label: Text((item['status'] as String? ?? context.l10n.activeLabel).toString()),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  if (item != items.last) const Divider(height: 1),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  context.l10n.financeUseFeeCollectionHint,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
