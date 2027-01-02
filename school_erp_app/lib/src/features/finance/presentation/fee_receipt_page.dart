import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/providers/academic_year_provider.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';

/// Fedena-style fee receipt (print-friendly layout).
class FeeReceiptPage extends ConsumerWidget {
  const FeeReceiptPage({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final invoicesAsync = ref.watch(invoicesProvider);
    final year = ref.watch(academicYearProvider);
    final paymentId = GoRouterState.of(context).uri.queryParameters['paymentId'];
    final now = DateFormat('dd MMM yyyy · HH:mm').format(DateTime.now());

    return ErpPageScaffold(
      title: l10n.financeFeeReceiptTitle,
      subtitle: l10n.financeFeeReceiptSubtitle,
      showBack: true,
      actions: [
        OutlinedButton.icon(
          onPressed: () async {
            try {
              final doc = await ref
                  .read(financeRepositoryProvider)
                  .exportReceiptPdf(invoiceId, paymentId: paymentId);
              final b64 = doc['base64']?.toString() ?? '';
              if (b64.isEmpty) {
                throw StateError('Receipt PDF unavailable');
              }
              downloadFile(
                bytes: base64Decode(b64),
                filename: doc['fileName']?.toString() ?? 'fee_receipt_$invoiceId.pdf',
                mimeType: 'application/pdf',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Official fee receipt PDF downloaded')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${l10n.financePrintInstruction} ($e)')),
                );
              }
            }
          },
          icon: const Icon(Icons.print_outlined, size: 18),
          label: Text(l10n.financePrint),
        ),
      ],
      child: invoicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.errorLabel, error: e, icon: Icons.error_outline),
        data: (items) {
          Invoice? invoice;
          for (final i in items) {
            if (i.id == invoiceId) {
              invoice = i;
              break;
            }
          }
          if (invoice == null) {
            return ErpEmptyState(
              title: l10n.financeInvoiceNotFound,
              message: l10n.financeReceiptNotAvailable,
              icon: Icons.receipt_long_outlined,
              action: FilledButton(onPressed: () => context.go('/finance/invoices'), child: Text(l10n.back)),
            );
          }
          final balance = invoice.amountDue - invoice.amountPaid;
          final schoolName = ref.watch(brandedSchoolDisplayNameProvider);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _ReceiptCard(
                schoolName: schoolName.isNotEmpty ? schoolName : l10n.admissionSchoolName,
                academicYear: year,
                receiptNo: paymentId != null && paymentId.isNotEmpty ? 'RCP-$paymentId' : 'RCP-${invoice.invoiceNo}',
                date: now,
                invoice: invoice,
                balance: balance,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.schoolName,
    required this.academicYear,
    required this.receiptNo,
    required this.date,
    required this.invoice,
    required this.balance,
  });

  final String schoolName;
  final String academicYear;
  final String receiptNo;
  final String date;
  final Invoice invoice;
  final double balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const BrandedLogoMark(size: 48, borderRadius: 8, useSchoolBranding: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schoolName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        l10n.financeAcademicYear(academicYear),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Text(
              l10n.financeReceiptHeader,
              style: theme.textTheme.labelLarge?.copyWith(
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _ReceiptRow(label: l10n.financeReceiptNumber, value: receiptNo),
            _ReceiptRow(label: l10n.dateLabel, value: date),
            _ReceiptRow(label: l10n.financeInvoiceNumber, value: invoice.invoiceNo),
            _ReceiptRow(label: l10n.studentLabel, value: invoice.studentName),
            const Divider(height: 28),
            _ReceiptRow(label: l10n.financeAmountBilled, value: 'TZS ${invoice.amountDue.toStringAsFixed(0)}'),
            _ReceiptRow(label: l10n.financeAmountPaid, value: 'TZS ${invoice.amountPaid.toStringAsFixed(0)}', emphasize: true),
            _ReceiptRow(
              label: l10n.financeBalanceDue,
              value: 'TZS ${balance.toStringAsFixed(0)}',
              emphasize: balance > 0,
            ),
            _ReceiptRow(label: l10n.statusLabel, value: invoice.status),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                l10n.financeReceiptAutoGenerated,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.financeReceivedByAccountsOffice,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            )
        : Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurface);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(child: Text(value, style: style, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
