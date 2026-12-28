import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_data_table.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class FinancePage extends ConsumerWidget {
  const FinancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);
    final isParent = ref.watch(isParentFinanceViewProvider);

    return ErpPageScaffold(
      eyebrow: isParent ? context.l10n.familyLabel : context.l10n.revenueLabel,
      title: isParent ? context.l10n.feesPaymentsTitle : context.l10n.financeTitle,
      subtitle: isParent ? context.l10n.financeInvoicesLinkedChildrenOnly : context.l10n.financeInvoicesCollectionsBalances,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () {},
          icon: const Icon(Icons.receipt_long_outlined, size: 18),
          label: Text(context.l10n.financeNewInvoice),
        ),
      ],
      child: invoicesAsync.when(
        loading: () => const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                SizedBox(width: 260, child: ErpStatCardSkeleton()),
                SizedBox(width: 260, child: ErpStatCardSkeleton()),
                SizedBox(width: 260, child: ErpStatCardSkeleton()),
              ],
            ),
            SizedBox(height: AppSpacing.xl),
            ErpTableSkeleton(rows: 6),
          ],
        ),
        error: (error, _) => ErpEmptyState(
          title: context.l10n.financeCouldNotLoadData,
          message: '$error',
          icon: Icons.payments_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(invoicesProvider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          final totalDue = items.fold<double>(0, (sum, e) => sum + e.amountDue);
          final totalPaid = items.fold<double>(0, (sum, e) => sum + e.amountPaid);
          final outstanding = totalDue - totalPaid;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  SizedBox(
                    width: 260,
                    child: ErpStatCard(
                      label: context.l10n.financeTotalBilled,
                      value: 'TZS ${totalDue.toStringAsFixed(0)}',
                      icon: Icons.request_quote_outlined,
                      accentColor: AppColors.info,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: ErpStatCard(
                      label: context.l10n.financeCollected,
                      value: 'TZS ${totalPaid.toStringAsFixed(0)}',
                      icon: Icons.check_circle_outline,
                      accentColor: AppColors.success,
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: ErpStatCard(
                      label: context.l10n.financeOutstanding,
                      value: 'TZS ${outstanding.toStringAsFixed(0)}',
                      icon: Icons.warning_amber_outlined,
                      accentColor: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                height: 480,
                child: ErpDataTable(
                  columns: [context.l10n.invoiceLabel, context.l10n.studentLabel, context.l10n.dueLabel, context.l10n.paidLabel, context.l10n.statusLabel],
                  statusColumnIndex: 4,
                  searchHint: context.l10n.financeSearchInvoices,
                  rows: items
                      .map(
                        (e) => [
                          e.invoiceNo,
                          e.studentName,
                          e.amountDue.toStringAsFixed(0),
                          e.amountPaid.toStringAsFixed(0),
                          e.status,
                        ],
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
}
