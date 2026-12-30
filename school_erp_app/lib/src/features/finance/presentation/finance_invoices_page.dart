import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_data_table.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class FinanceInvoicesPage extends ConsumerWidget {
  const FinanceInvoicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);
    final isParent = ref.watch(isParentFinanceViewProvider);

    return ErpPageScaffold(
      title: isParent ? context.l10n.feesPaymentsTitle : context.l10n.financeFeeCollection,
      subtitle: isParent ? context.l10n.financeInvoicesLinkedChildren : context.l10n.financeInvoicesBalancesReceipts,
      showBack: true,
      actions: [
        if (!isParent)
          FilledButton.icon(
            onPressed: () => context.push('/finance/payments'),
            icon: const Icon(Icons.point_of_sale_outlined, size: 18),
            label: Text(context.l10n.financeRecordPayment),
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
        data: (items) => _InvoiceBody(items: items, isParent: isParent),
      ),
    );
  }
}

class _InvoiceBody extends StatelessWidget {
  const _InvoiceBody({required this.items, required this.isParent});

  final List<Invoice> items;
  final bool isParent;

  @override
  Widget build(BuildContext context) {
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
            columns: [
              context.l10n.invoiceLabel,
              context.l10n.studentLabel,
              'Control No.',
              context.l10n.dueLabel,
              context.l10n.paidLabel,
              context.l10n.statusLabel,
            ],
            statusColumnIndex: 5,
            searchHint: context.l10n.financeSearchInvoices,
            rows: items
                .map(
                  (e) => [
                    e.invoiceNo,
                    e.studentName,
                    e.bankControlNumber ?? '—',
                    e.amountDue.toStringAsFixed(0),
                    e.amountPaid.toStringAsFixed(0),
                    e.status,
                  ],
                )
                .toList(),
            onRowTap: (index) => _openInvoiceActions(context, items[index]),
          ),
        ),
      ],
    );
  }

  void _openInvoiceActions(BuildContext context, Invoice invoice) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(context.l10n.financeViewFeeReceipt),
              subtitle: Text(invoice.invoiceNo),
              onTap: () {
                Navigator.pop(ctx);
                context.push('/finance/receipt/${invoice.id}');
              },
            ),
            if (!isParent && invoice.status != 'PAID')
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(context.l10n.financeRecordPayment),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/finance/payments?invoiceId=${invoice.id}');
                },
              ),
          ],
        ),
      ),
    );
  }
}
