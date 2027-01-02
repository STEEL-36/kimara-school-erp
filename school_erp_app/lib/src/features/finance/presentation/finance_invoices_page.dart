import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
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
    final roles = ref.watch(authSessionProvider)?.roles ?? const <UserRole>{};
    final canCollectFees = !isParent &&
        roles.any((r) => const {
              UserRole.cashier,
              UserRole.accountsStaff,
              UserRole.administration,
              UserRole.superAdmin,
            }.contains(r));
    final canAssignControl = !isParent &&
        roles.any((r) => const {
              UserRole.chiefAccountant,
              UserRole.accountsStaff,
              UserRole.administration,
              UserRole.superAdmin,
            }.contains(r));

    return ErpPageScaffold(
      title: isParent ? context.l10n.feesPaymentsTitle : context.l10n.financeFeeCollection,
      subtitle: isParent ? context.l10n.financeInvoicesLinkedChildren : context.l10n.financeInvoicesBalancesReceipts,
      showBack: true,
      actions: [
        if (canCollectFees)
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
        data: (items) => _InvoiceBody(
          items: items,
          isParent: isParent,
          canCollectFees: canCollectFees,
          canAssignControl: canAssignControl,
          onAssignControl: (studentId, ctrl) async {
            await ref.read(financeRepositoryProvider).assignStudentControlNumber(
                  studentId: studentId,
                  bankControlNumber: ctrl,
                );
            ref.invalidate(invoicesProvider);
          },
        ),
      ),
    );
  }
}

class _InvoiceBody extends StatelessWidget {
  const _InvoiceBody({
    required this.items,
    required this.isParent,
    required this.canCollectFees,
    required this.canAssignControl,
    required this.onAssignControl,
  });

  final List<Invoice> items;
  final bool isParent;
  final bool canCollectFees;
  final bool canAssignControl;
  final Future<void> Function(String studentId, String controlNumber) onAssignControl;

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
                    '${e.invoiceNo}${(e.installmentLabel ?? '').isNotEmpty ? ' · ${e.installmentLabel}' : ''}',
                    '${e.studentName}${(e.admissionNo ?? '').isNotEmpty ? ' (${e.admissionNo})' : ''}',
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
            if (canCollectFees && invoice.status != 'PAID')
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(context.l10n.financeRecordPayment),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/finance/payments?invoiceId=${invoice.id}');
                },
              ),
            if (canAssignControl && invoice.studentId.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.confirmation_number_outlined),
                title: const Text('Assign / Update Bank Control No.'),
                subtitle: Text(invoice.bankControlNumber ?? 'Not assigned yet'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ctrl = TextEditingController(text: invoice.bankControlNumber ?? '');
                  final saved = await showDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: Text('Bank Control No. · ${invoice.studentName}'),
                      content: TextField(
                        controller: ctrl,
                        decoration: const InputDecoration(
                          labelText: 'Permanent Bank Control Number',
                          hintText: 'e.g. 991230004567',
                        ),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Save')),
                      ],
                    ),
                  );
                  if (saved == true && ctrl.text.trim().isNotEmpty && context.mounted) {
                    await onAssignControl(invoice.studentId, ctrl.text.trim());
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Permanent control number saved')),
                      );
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
