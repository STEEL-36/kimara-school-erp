import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class FinancePaymentPage extends ConsumerStatefulWidget {
  const FinancePaymentPage({super.key, this.initialInvoiceId});

  final String? initialInvoiceId;

  @override
  ConsumerState<FinancePaymentPage> createState() => _FinancePaymentPageState();
}

class _FinancePaymentPageState extends ConsumerState<FinancePaymentPage> {
  final _formKey = GlobalKey<FormState>();
  String? _invoiceId;
  final _amountCtrl = TextEditingController();
  final _controlNoCtrl = TextEditingController();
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
    final id = GoRouterState.of(context).uri.queryParameters['invoiceId'];
    if (id != null && id.isNotEmpty) {
      setState(() => _invoiceId = id);
      _loadAmountForInvoice(id);
    }
  }

  Future<void> _loadAmountForInvoice(String id) async {
    final invoices = await ref.read(invoicesProvider.future);
    final inv = invoices.where((Invoice e) => e.id == id).firstOrNull;
    if (inv != null) {
      final balance = inv.amountDue - inv.amountPaid;
      if (balance > 0) _amountCtrl.text = balance.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _controlNoCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _invoiceId == null) return;
    setState(() => _saving = true);
    try {
      final receipt = await ref.read(financeRepositoryProvider).registerPayment(
            invoiceId: _invoiceId!,
            amount: double.tryParse(_amountCtrl.text) ?? 0,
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError(e.toString()))));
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
      subtitle: context.l10n.financeRecordPaymentSubtitle,
      showBack: true,
      child: invoicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.financeCouldNotLoadInvoices(e.toString())),
        data: (invoices) {
          final open = invoices.where((i) => i.status != 'PAID').toList();
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _invoiceId,
                  decoration: InputDecoration(
                    labelText: context.l10n.invoiceLabel,
                    prefixIcon: Icon(Icons.receipt_outlined),
                  ),
                  items: [
                    for (final inv in open)
                      DropdownMenuItem(
                        value: inv.id,
                        child: Text('${inv.invoiceNo} · ${inv.studentName}'),
                      ),
                  ],
                  onChanged: (v) {
                    setState(() => _invoiceId = v);
                    if (v != null) _loadAmountForInvoice(v);
                  },
                  validator: (v) => v == null ? context.l10n.financeSelectInvoice : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.financeAmountTzs,
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return context.l10n.financeAmountRequired;
                    if ((double.tryParse(v) ?? 0) <= 0) return context.l10n.financeEnterValidAmount;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                DropdownButtonFormField<String>(
                  initialValue: _method,
                  decoration: InputDecoration(
                    labelText: context.l10n.financePaymentMethod,
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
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
                  onPressed: _saving ? null : _submit,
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
