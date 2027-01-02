import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Cashier counter collection: look up student by name or admission number,
/// pick the Day / Boarding / Transport / Other installment assigned by the
/// Chief Accountant, enter amount paid, and issue a receipt.
class FinancePaymentPage extends ConsumerStatefulWidget {
  const FinancePaymentPage({super.key, this.initialInvoiceId});

  final String? initialInvoiceId;

  @override
  ConsumerState<FinancePaymentPage> createState() => _FinancePaymentPageState();
}

class _FinancePaymentPageState extends ConsumerState<FinancePaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _controlNoCtrl = TextEditingController();

  String? _invoiceId;
  String _categoryFilter = 'ALL';
  String _method = 'CASH';
  bool _saving = false;

  static const _methods = ['CASH', 'BANK', 'MOBILE_MONEY', 'CHEQUE'];

  @override
  void initState() {
    super.initState();
    _invoiceId = widget.initialInvoiceId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillFromQuery());
  }

  void _prefillFromQuery() {
    String? id;
    try {
      id = GoRouterState.of(context).uri.queryParameters['invoiceId'];
    } catch (_) {
      id = null;
    }
    if (id != null && id.isNotEmpty) {
      setState(() => _invoiceId = id);
      _selectInvoiceById(id);
    }
  }

  Future<void> _selectInvoiceById(String id) async {
    final invoices = await ref.read(invoicesProvider.future);
    final inv = invoices.where((Invoice e) => e.id == id).firstOrNull;
    if (inv != null && mounted) {
      _applySelection(inv);
    }
  }

  void _applySelection(Invoice inv) {
    setState(() {
      _invoiceId = inv.id;
      final balance = inv.balance;
      if (balance > 0) {
        _amountCtrl.text = balance.toStringAsFixed(0);
      }
      if ((inv.bankControlNumber ?? '').isNotEmpty && _controlNoCtrl.text.trim().isEmpty) {
        _controlNoCtrl.text = inv.bankControlNumber!;
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _amountCtrl.dispose();
    _controlNoCtrl.dispose();
    super.dispose();
  }

  static String _categoryLabel(String? raw) {
    final cat = (raw ?? '').trim().toUpperCase();
    return switch (cat) {
      'TUITION' => 'Tuition',
      'BOARDING' => 'Boarding',
      'TRANSPORT' => 'Transport',
      'EXAM' => 'Exam',
      'UNIFORM' => 'Uniform',
      'ADMISSION' => 'Admission',
      'OTHER' => 'Other Cost',
      _ => 'Fee',
    };
  }

  static String _studentTypeLabel(String? raw) {
    final st = (raw ?? '').trim().toUpperCase();
    return switch (st) {
      'BOARDING' => 'Boarding',
      'DAY_SCHOLAR' || 'DAY' => 'Day Scholar',
      _ => '',
    };
  }

  bool _matchesCategory(Invoice inv) {
    final cat = (inv.feeCategory ?? 'TUITION').toUpperCase();
    final stType = (inv.studentType ?? '').toUpperCase();
    return switch (_categoryFilter) {
      'TUITION' => cat == 'TUITION',
      'BOARDING' => cat == 'BOARDING' || stType == 'BOARDING',
      'TRANSPORT' => cat == 'TRANSPORT',
      'OTHER' => cat != 'TUITION' && cat != 'BOARDING' && cat != 'TRANSPORT',
      _ => true,
    };
  }

  bool _matchesQuery(Invoice inv) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return inv.studentName.toLowerCase().contains(q) ||
        (inv.admissionNo ?? '').toLowerCase().contains(q) ||
        inv.invoiceNo.toLowerCase().contains(q) ||
        (inv.bankControlNumber ?? '').toLowerCase().contains(q) ||
        (inv.installmentLabel ?? '').toLowerCase().contains(q);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _invoiceId == null) return;
    setState(() => _saving = true);
    try {
      final receipt = await ref.read(financeRepositoryProvider).registerPayment(
            invoiceId: _invoiceId!,
            amount: double.tryParse(_amountCtrl.text.trim()) ?? 0,
            method: _method,
            controlNumber: _controlNoCtrl.text.trim(),
          );
      ref.invalidate(invoicesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.financePaymentRecorded)),
      );
      final paymentId = receipt['id'] as String? ?? '';
      context.pushReplacement('/finance/receipt/$_invoiceId?paymentId=$paymentId');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failedWithError(e.toString()))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoicesAsync = ref.watch(invoicesProvider);

    return ErpPageScaffold(
      title: context.l10n.financeRecordPayment,
      subtitle: 'Search student by name or admission no., select Day / Boarding / Transport installment, and mark paid.',
      showBack: true,
      child: invoicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.financeCouldNotLoadInvoices(e.toString())),
        data: (invoices) {
          final openAll = invoices.where((i) => i.status != 'PAID' && i.balance > 0).toList();
          final filtered = openAll.where((i) => _matchesQuery(i) && _matchesCategory(i)).toList();
          final selected = openAll.where((i) => i.id == _invoiceId).firstOrNull;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    labelText: 'Search Student Name or Admission No.',
                    hintText: 'e.g. Musa Juma or ADM-2026-01',
                    prefixIcon: const Icon(Icons.person_search_outlined),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in const [
                      ('ALL', 'All Assigned'),
                      ('TUITION', 'Tuition'),
                      ('BOARDING', 'Boarding'),
                      ('TRANSPORT', 'Transport'),
                      ('OTHER', 'Other Costs'),
                    ])
                      ChoiceChip(
                        label: Text(entry.$2),
                        selected: _categoryFilter == entry.$1,
                        onSelected: (_) => setState(() => _categoryFilter = entry.$1),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (openAll.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text('All assigned student invoices are settled.'),
                    ),
                  )
                else if (filtered.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text('No unpaid installments match that name, admission number, or fee category.'),
                    ),
                  )
                else ...[
                  Text(
                    'Select Unpaid Installment (${filtered.length})',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final inv in filtered.take(30))
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _invoiceId == inv.id
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).dividerColor,
                          width: _invoiceId == inv.id ? 2 : 1,
                        ),
                      ),
                      child: ListTile(
                        selected: _invoiceId == inv.id,
                        leading: Icon(
                          _invoiceId == inv.id
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        title: Text(
                          '${inv.studentName}'
                          '${(inv.admissionNo ?? '').isNotEmpty ? ' · ${inv.admissionNo}' : ''}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${(inv.installmentLabel ?? '').isNotEmpty ? '${inv.installmentLabel} · ' : ''}'
                              '${inv.invoiceNo}'
                              '${(inv.dueDate ?? '').isNotEmpty ? ' · Due ${inv.dueDate}' : ''}',
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(_categoryLabel(inv.feeCategory)),
                                ),
                                if (_studentTypeLabel(inv.studentType).isNotEmpty)
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text(_studentTypeLabel(inv.studentType)),
                                  ),
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text('Bal: TZS ${inv.balance.toStringAsFixed(0)}'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        onTap: () => _applySelection(inv),
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.md),
                if (selected != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Card(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Text(
                          'Selected: ${selected.studentName}'
                          '${(selected.admissionNo ?? '').isNotEmpty ? ' (${selected.admissionNo})' : ''} — '
                          '${(selected.installmentLabel ?? '').isNotEmpty ? selected.installmentLabel! : selected.invoiceNo} · '
                          'Balance TZS ${selected.balance.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.financeAmountTzs,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                  validator: (v) {
                    if (_invoiceId == null) return context.l10n.financeSelectInvoice;
                    if (v == null || v.isEmpty) return context.l10n.financeAmountRequired;
                    if ((double.tryParse(v.trim()) ?? 0) <= 0) return context.l10n.financeEnterValidAmount;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration: InputDecoration(
                    labelText: context.l10n.financePaymentMethod,
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  ),
                  items: [
                    for (final m in _methods)
                      DropdownMenuItem(value: m, child: Text(m)),
                  ],
                  onChanged: (v) => setState(() => _method = v ?? 'CASH'),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _controlNoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Control Number / Bank Slip / M-Pesa Ref (Optional)',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: _saving || _invoiceId == null ? null : _submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.l10n.financeSavePrintReceipt),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
