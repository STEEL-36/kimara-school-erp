import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class FinanceScholarshipsPage extends ConsumerWidget {
  const FinanceScholarshipsPage({super.key});

  static const _types = ['SCHOLARSHIP', 'DISCOUNT', 'WAIVER'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final itemsAsync = ref.watch(feeAdjustmentsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.financeScholarshipsWaiversTitle,
      subtitle: l10n.financeScholarshipsWaiversSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.financeAddAward),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.errorLabel, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.financeNoScholarshipsYet,
              message: l10n.financeNoScholarshipsMessage,
              icon: Icons.school_outlined,
              action: FilledButton(onPressed: () => _create(context, ref), child: Text(l10n.financeAddAward)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final a = items[i];
              final status = a['status'] as String? ?? l10n.activeLabel;
              return Card(
                child: ListTile(
                  title: Text('${a['type']} · TZS ${a['amountTzs']}'),
                  subtitle: Text(l10n.financeStudentWithReason('${a['studentId']}', '${a['reason'] ?? ''}')),
                  isThreeLine: true,
                  trailing: status == 'PENDING_APPROVAL'
                      ? Wrap(
                          spacing: 6,
                          children: [
                            FilledButton.tonal(
                              onPressed: () async {
                                await ref.read(financeRepositoryProvider).decideAdjustment('${a['id']}', approve: true);
                                ref.invalidate(feeAdjustmentsProvider);
                              },
                              child: const Text('Approve'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await ref.read(financeRepositoryProvider).decideAdjustment('${a['id']}', approve: false);
                                ref.invalidate(feeAdjustmentsProvider);
                              },
                              child: const Text('Reject'),
                            ),
                          ],
                        )
                      : Chip(label: Text(status)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final studentCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    var type = _types.first;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.financeFeeAdjustment),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: studentCtrl, decoration: InputDecoration(labelText: l10n.financeStudentId)),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: [for (final t in _types) DropdownMenuItem(value: t, child: Text(t))],
                onChanged: (v) => setState(() => type = v ?? type),
                decoration: InputDecoration(labelText: l10n.typeLabel),
              ),
              TextField(controller: amountCtrl, decoration: InputDecoration(labelText: l10n.financeAmountTzs), keyboardType: TextInputType.number),
              TextField(controller: reasonCtrl, decoration: InputDecoration(labelText: l10n.reasonLabel), maxLines: 2),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
          ],
        ),
      ),
    );
    if (saved != true) return;
    await ref.read(financeRepositoryProvider).saveAdjustment({
      'studentId': studentCtrl.text.trim(),
      'type': type,
      'amountTzs': double.tryParse(amountCtrl.text.trim()) ?? 0,
      'reason': reasonCtrl.text.trim(),
      'status': 'PENDING_APPROVAL',
    });
    ref.invalidate(feeAdjustmentsProvider);
  }
}

class FinanceJournalPage extends ConsumerWidget {
  const FinanceJournalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entriesAsync = ref.watch(journalEntriesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.financeGeneralLedgerTitle,
      subtitle: l10n.financeGeneralLedgerSubtitle,
      showBack: true,
      child: entriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.errorLabel, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.financeNoJournalEntries,
              message: l10n.financeNoJournalEntriesMessage,
              icon: Icons.account_balance_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) {
              final e = items[i];
              final lines = (e['lines'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e['periodLabel'] as String? ?? e['referenceId'] as String? ?? l10n.entryLabel, style: Theme.of(context).textTheme.titleMedium),
                      Text('${e['referenceType'] ?? ''} · ${e['status'] ?? ''} · ${e['postedAt'] ?? ''}', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: AppSpacing.sm),
                      for (final line in lines)
                        Text('${line['account']}  Dr ${line['debit']}  Cr ${line['credit']}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FinanceBillingRunsPage extends ConsumerWidget {
  const FinanceBillingRunsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final runsAsync = ref.watch(billingRunsProvider);
    final structuresAsync = ref.watch(feeStructuresProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.financeBillingRunsTitle,
      subtitle: l10n.financeBillingRunsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _runBilling(context, ref, structuresAsync.valueOrNull ?? []),
          icon: const Icon(Icons.play_arrow, size: 18),
          label: Text(l10n.financeRunBilling),
        ),
      ],
      child: runsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.errorLabel, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.financeNoBillingRuns,
              message: l10n.financeNoBillingRunsMessage,
              icon: Icons.receipt_long_outlined,
              action: FilledButton(onPressed: () => _runBilling(context, ref, structuresAsync.valueOrNull ?? []), child: Text(l10n.financeRunBilling)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final r = items[i];
              return Card(
                child: ListTile(
                  title: Text(r['label'] as String? ?? r['id'] as String? ?? l10n.financeBillingRunFallback),
                  subtitle: Text(l10n.financeInvoicesCountWithStatus('${r['invoicesCreated'] ?? r['invoices_created'] ?? '—'}', '${r['status'] ?? ''}')),
                  trailing: Text(r['createdAt'] as String? ?? r['created_at']?.toString() ?? '', style: Theme.of(context).textTheme.labelSmall),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _runBilling(BuildContext context, WidgetRef ref, List<Map<String, dynamic>> structures) async {
    final l10n = context.l10n;
    final activeStructures = structures
        .where((s) => '${s['status'] ?? 'ACTIVE'}'.toUpperCase() == 'ACTIVE')
        .toList();
    if (activeStructures.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.financeCreateFeeStructureFirst)));
      return;
    }
    var feeId = activeStructures.first['id'] as String? ?? '';
    final labelCtrl = TextEditingController(text: l10n.financeTermBilling(DateTime.now().year));
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.financeRunBilling),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: feeId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Fee / Charge Plan'),
                items: [
                  for (final s in activeStructures)
                    DropdownMenuItem<String>(
                      value: s['id'] as String? ?? '',
                      child: Text(
                        '${s['name'] ?? 'Plan'} (${s['studentType'] ?? 'All'} · ${s['installmentCount'] ?? 1} inst · TZS ${s['amountTzs'] ?? s['amount_tzs'] ?? 0})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) {
                  if (v != null && v.isNotEmpty) {
                    setDialogState(() => feeId = v);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(controller: labelCtrl, decoration: InputDecoration(labelText: l10n.financeRunLabel)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.runLabel)),
          ],
        ),
      ),
    );
    if (saved != true) return;
    await ref.read(financeRepositoryProvider).runBillingRun({
      'feeStructureId': feeId,
      'label': labelCtrl.text.trim(),
    });
    ref.invalidate(billingRunsProvider);
    ref.invalidate(invoicesProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.financeBillingRunCompleted)));
    }
  }
}

class FinanceChartOfAccountsPage extends ConsumerWidget {
  const FinanceChartOfAccountsPage({super.key});

  static const _typeColors = {
    'ASSET': Colors.blue,
    'LIABILITY': Colors.orange,
    'EQUITY': Colors.purple,
    'INCOME': Colors.green,
    'EXPENSE': Colors.red,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accountsAsync = ref.watch(chartOfAccountsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.financeChartOfAccountsTitle,
      subtitle: l10n.financeChartOfAccountsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _addAccount(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Account'),
        ),
      ],
      child: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.errorLabel, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.financeNoAccounts,
              message: l10n.financeNoAccountsMessage,
              icon: Icons.list_alt_outlined,
            );
          }
          final grouped = <String, List<Map<String, dynamic>>>{};
          for (final acct in items) {
            final type = acct['type'] as String? ?? l10n.otherLabel;
            grouped.putIfAbsent(type, () => []).add(acct);
          }
          final types = ['ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE'].where(grouped.containsKey).toList();
          return ListView(
            children: [
              for (final type in types) ...[
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
                  child: Text(type, style: Theme.of(context).textTheme.titleSmall),
                ),
                for (final acct in grouped[type]!)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (_typeColors[type] ?? Colors.grey).withValues(alpha: 0.15),
                        child: Text(acct['code'] as String? ?? '', style: Theme.of(context).textTheme.labelSmall),
                      ),
                      title: Text(acct['name'] as String? ?? ''),
                      subtitle: Text(l10n.financeNormalBalance('${acct['code']}', '${acct['normalBalance'] ?? ''}')),
                      trailing: Chip(
                        label: Text(type),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _addAccount(BuildContext context, WidgetRef ref) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    var type = 'EXPENSE';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add / Update GL Account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Account Code')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Account Name')),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const ['ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setS(() => type = v ?? type),
                decoration: const InputDecoration(labelText: 'Account Type'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await ref.read(financeRepositoryProvider).upsertAccount({
      'code': codeCtrl.text.trim(),
      'name': nameCtrl.text.trim(),
      'type': type,
      'normalBalance': (type == 'ASSET' || type == 'EXPENSE') ? 'DEBIT' : 'CREDIT',
    });
    ref.invalidate(chartOfAccountsProvider);
  }
}
