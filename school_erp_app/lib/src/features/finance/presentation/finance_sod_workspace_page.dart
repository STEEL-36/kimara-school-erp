import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Role-scoped Accounting Segregation of Duties Workspace supporting:
/// - Cashier: student fee receipts, control numbers, daily cash closeout, receipt void requests, approved petty cash disbursement.
/// - Procurement Accountant: vendors, purchase orders, GRNs, supplier invoices + 3-way match, payment vouchers, assets.
/// - Chief Accountant: PO & voucher approvals, payout authorization, void approvals, petty cash approvals, reconciliations, GL, payroll.
class FinanceSodWorkspacePage extends ConsumerStatefulWidget {
  const FinanceSodWorkspacePage({super.key});

  @override
  ConsumerState<FinanceSodWorkspacePage> createState() => _FinanceSodWorkspacePageState();
}

class _FinanceSodWorkspacePageState extends ConsumerState<FinanceSodWorkspacePage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _perms = const {};
  Map<String, dynamic> _dailyCollection = const {};
  List<Map<String, dynamic>> _payments = const [];
  List<Map<String, dynamic>> _pettyCash = const [];
  List<Map<String, dynamic>> _vendors = const [];
  List<Map<String, dynamic>> _orders = const [];
  List<Map<String, dynamic>> _grns = const [];
  List<Map<String, dynamic>> _supplierInvoices = const [];
  List<Map<String, dynamic>> _vouchers = const [];
  List<Map<String, dynamic>> _reconciliations = const [];
  List<Map<String, dynamic>> _statementImports = const [];
  List<Map<String, dynamic>> _storeReqs = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<List<Map<String, dynamic>>> _safeList(Dio dio, String path) async {
    try {
      final res = await dio.get<Map<String, dynamic>>(path);
      final raw = res.data?['items'] as List<dynamic>? ?? const [];
      return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, dynamic>> _safeMap(Dio dio, String path) async {
    try {
      final res = await dio.get<Map<String, dynamic>>(path);
      return Map<String, dynamic>.from(res.data ?? const {});
    } catch (_) {
      return const {};
    }
  }

  bool _flag(String key) => _perms[key] == true;

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final dio = ref.read(dioProvider);
    try {
      final perms = await _safeMap(dio, '/api/v1/finance/permissions');
      _perms = perms;
      final futures = await Future.wait([
        _flag('canViewDailyCashReport') ? _safeMap(dio, '/api/v1/finance/daily-collection') : Future.value(const <String, dynamic>{}),
        _flag('canViewStudentFees') ? _safeList(dio, '/api/v1/finance/payments') : Future.value(const <Map<String, dynamic>>[]),
        _safeList(dio, '/api/v1/accounting/petty-cash'),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/procurement/vendors') : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/procurement/orders') : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/procurement/grn') : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/procurement/supplier-invoices') : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/accounting/payment-vouchers') : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewAccountingReports') ? _safeList(dio, '/api/v1/accounting/bank-reconcile') : Future.value(const <Map<String, dynamic>>[]),
        (_flag('canViewDailyCashReport') || _flag('canViewAccountingReports'))
            ? _safeList(dio, '/api/v1/finance/bank-statements/imports')
            : Future.value(const <Map<String, dynamic>>[]),
        _flag('canViewProcurement') ? _safeList(dio, '/api/v1/store/requisitions') : Future.value(const <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _dailyCollection = futures[0] as Map<String, dynamic>;
        _payments = futures[1] as List<Map<String, dynamic>>;
        _pettyCash = futures[2] as List<Map<String, dynamic>>;
        _vendors = futures[3] as List<Map<String, dynamic>>;
        _orders = futures[4] as List<Map<String, dynamic>>;
        _grns = futures[5] as List<Map<String, dynamic>>;
        _supplierInvoices = futures[6] as List<Map<String, dynamic>>;
        _vouchers = futures[7] as List<Map<String, dynamic>>;
        _reconciliations = futures[8] as List<Map<String, dynamic>>;
        _statementImports = futures[9] as List<Map<String, dynamic>>;
        _storeReqs = futures[10] as List<Map<String, dynamic>>;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _postAction(String path, Map<String, dynamic> body, String okMsg) async {
    try {
      await ref.read(dioProvider).post<Map<String, dynamic>>(path, data: body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(okMsg)));
      await _loadAll();
    } on DioException catch (e) {
      final err = e.response?.data is Map ? (e.response!.data['error'] ?? e.message) : e.message;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.danger, content: Text('Blocked: $err')),
      );
    }
  }

  Future<void> _uploadBankStatement() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;
    final file = picked.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) return;
    try {
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/api/v1/finance/bank-statements/import',
        data: {
          'fileName': file.name,
          'fileBase64': base64Encode(bytes),
        },
      );
      final data = res.data ?? const {};
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Statement imported: ${data['postedCount'] ?? 0} posted, ${data['duplicateCount'] ?? 0} duplicates skipped, ${data['unmatchedCount'] ?? 0} unmatched',
          ),
        ),
      );
      await _loadAll();
    } on DioException catch (e) {
      final err = e.response?.data is Map ? (e.response!.data['error'] ?? e.message) : e.message;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.danger, content: Text('Import failed: $err')),
      );
    }
  }

  Future<void> _openTwoFieldDialog({
    required String title,
    required String label1,
    required String label2,
    required Future<void> Function(String a, String b) onSave,
  }) async {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: c1, decoration: InputDecoration(labelText: label1)),
            const SizedBox(height: AppSpacing.md),
            TextField(controller: c2, decoration: InputDecoration(labelText: label2)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok == true) {
      await onSave(c1.text.trim(), c2.text.trim());
    }
  }

  Future<void> _openThreeFieldDialog({
    required String title,
    required String label1,
    required String label2,
    required String label3,
    required Future<void> Function(String a, String b, String c) onSave,
  }) async {
    final c1 = TextEditingController();
    final c2 = TextEditingController();
    final c3 = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: c1, decoration: InputDecoration(labelText: label1)),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: c2, decoration: InputDecoration(labelText: label2)),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: c3, decoration: InputDecoration(labelText: label3)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok == true) {
      await onSave(c1.text.trim(), c2.text.trim(), c3.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    final roleName = session?.primaryRoleCode ?? 'accounting';

    return ErpPageScaffold(
      eyebrow: 'SEGREGATION OF DUTIES · $roleName',
      title: 'Accounting Control Center',
      subtitle: 'Server-enforced Cashier, Procurement Accountant, and Chief Accountant workflows',
      scrollBody: true,
      actions: [
        IconButton(onPressed: _loadAll, icon: const Icon(Icons.refresh)),
      ],
      child: _loading
          ? const Center(child: Padding(padding: EdgeInsets.all(AppSpacing.xxl), child: CircularProgressIndicator()))
          : _error != null
              ? ErpEmptyState(
                  title: 'Failed to load accounting center',
                  message: _error,
                  icon: Icons.error_outline,
                  action: FilledButton(onPressed: _loadAll, child: const Text('Retry')),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildRoleCapabilityBanner(),
                    if (_flag('canCollectStudentFees') || _flag('canViewDailyCashReport')) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _buildCashierSection(),
                    ],
                    if (_flag('canViewProcurement')) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _buildProcurementSection(),
                    ],
                    if (_flag('canManageAccountingLedgerAndReconciliation') ||
                        _flag('canVoidOrAdjustReceipts') ||
                        _flag('canApprovePettyCash')) ...[
                      const SizedBox(height: AppSpacing.xl),
                      _buildChiefAccountantSection(),
                    ],
                  ],
                ),
    );
  }

  Widget _buildRoleCapabilityBanner() {
    final allowed = <String>[
      if (_flag('canCollectStudentFees')) 'Issue Fee Receipts',
      if (_flag('canDisbursePettyCash')) 'Disburse Approved Petty Cash',
      if (_flag('canViewDailyCashReport')) 'Daily Cash Report',
      if (_flag('canManageProcurement')) 'Vendors, POs, GRN & 3-Way Match',
      if (_flag('canApproveProcurementAndVouchers')) 'Approve POs & Vouchers',
      if (_flag('canVoidOrAdjustReceipts')) 'Approve Receipt Voids & Fee Waivers',
      if (_flag('canManageAccountingLedgerAndReconciliation')) 'Reconciliations & GL',
      if (_flag('canProcessPayroll')) 'Staff Payroll & Statutory',
    ];
    return ErpSectionCard(
      title: 'Active Role Authorities',
      subtitle: 'Enforced on both backend APIs and UI actions',
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final item in allowed)
            Chip(
              avatar: const Icon(Icons.verified_outlined, size: 16, color: AppColors.success),
              label: Text(item),
            ),
        ],
      ),
    );
  }

  Widget _buildCashierSection() {
    final total = (_dailyCollection['totalCollectedTzs'] as num?)?.toDouble() ?? 0;
    final count = _dailyCollection['postedCount'] ?? 0;
    return ErpSectionCard(
      title: 'Front-Office Cash & Student Receipts',
      subtitle: 'Daily collection total: TZS ${total.toStringAsFixed(0)} ($count receipts)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 240,
                child: ErpStatCard(
                  label: "Today's Collections",
                  value: 'TZS ${total.toStringAsFixed(0)}',
                  icon: Icons.point_of_sale_outlined,
                  accentColor: AppColors.success,
                ),
              ),
              SizedBox(
                width: 240,
                child: ErpStatCard(
                  label: 'Approved Petty Cash Waiting',
                  value: '${_pettyCash.where((p) => p['status'] == 'APPROVED').length}',
                  icon: Icons.payments_outlined,
                  accentColor: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (_flag('canCollectStudentFees')) ...[
                FilledButton.icon(
                  onPressed: () => context.push('/finance/payments'),
                  icon: const Icon(Icons.add_card_outlined),
                  label: const Text('Collect Fee / Issue Receipt'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Pay Installment by Control No.',
                    label1: 'Student Control Number',
                    label2: 'Installment Amount (TZS)',
                    label3: 'Bank Reference / Slip No.',
                    onSave: (ctrl, amt, ref) => _postAction(
                      '/api/v1/finance/payments/by-control-number',
                      {
                        'controlNumber': ctrl,
                        'amount': double.tryParse(amt) ?? 0,
                        'method': 'BANK',
                        if (ref.isNotEmpty) 'bankReference': ref,
                      },
                      'Installment posted & allocated to student invoices',
                    ),
                  ),
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: const Text('Pay by Control No.'),
                ),
              ],
              if (_flag('canCollectStudentFees') || _flag('canManageAccountingLedgerAndReconciliation'))
                OutlinedButton.icon(
                  onPressed: _uploadBankStatement,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: const Text('Import Bank Statement'),
                ),
              OutlinedButton.icon(
                onPressed: () => _openThreeFieldDialog(
                  title: 'Request Petty Cash Voucher',
                  label1: 'Payee Name',
                  label2: 'Purpose',
                  label3: 'Amount (TZS)',
                  onSave: (payee, purpose, amt) => _postAction(
                    '/api/v1/accounting/petty-cash',
                    {'payeeName': payee, 'purpose': purpose, 'amountTzs': double.tryParse(amt) ?? 0},
                    'Petty cash voucher submitted for Chief Accountant approval',
                  ),
                ),
                icon: const Icon(Icons.request_page_outlined),
                label: const Text('Request Petty Cash'),
              ),
              if (_flag('canCollectStudentFees'))
                OutlinedButton.icon(
                  onPressed: () => _openTwoFieldDialog(
                    title: 'Submit End-of-Day Cash Closeout',
                    label1: 'Counted Physical Cash (TZS)',
                    label2: 'Handover Notes',
                    onSave: (counted, notes) => _postAction(
                      '/api/v1/finance/cash-closeouts',
                      {'countedCashTzs': double.tryParse(counted) ?? 0, 'notes': notes},
                      'Cash drawer closeout submitted for Chief Accountant sign-off',
                    ),
                  ),
                  icon: const Icon(Icons.point_of_sale_outlined),
                  label: const Text('EOD Cash Closeout'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Recent Student Receipts', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final p in _payments.take(6))
            ListTile(
              dense: true,
              title: Text('${p['studentName'] ?? ''} · ${p['invoiceNo'] ?? p['invoiceId']} · TZS ${p['amount']} (${p['method']})'),
              subtitle: Text('Status: ${p['status']} · Ctrl: ${p['controlNumber'] ?? '-'}'),
              trailing: _flag('canRequestReceiptVoid') && p['status'] == 'POSTED'
                  ? TextButton(
                      onPressed: () => _openTwoFieldDialog(
                        title: 'Request Receipt Void',
                        label1: 'Reason for void',
                        label2: 'Supervisor reference',
                        onSave: (reason, _) => _postAction(
                          '/api/v1/finance/payments/${p['id']}/void-request',
                          {'reason': reason},
                          'Void request sent to Chief Accountant',
                        ),
                      ),
                      child: const Text('Request Void'),
                    )
                  : null,
            ),
          if (_statementImports.isNotEmpty) ...[
            const Divider(),
            const Text('Bank Statement Installment Imports', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final imp in _statementImports.take(4))
              ListTile(
                dense: true,
                title: Text('${imp['fileName']} · TZS ${imp['totalPostedTzs']}'),
                subtitle: Text(
                  'Posted: ${imp['postedCount']} · Duplicate skipped: ${imp['duplicateCount']} · Unmatched: ${imp['unmatchedCount']}',
                ),
              ),
          ],
          const Divider(),
          const Text('Petty Cash Vouchers (Disbursable only after Approval)', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final pc in _pettyCash.take(6))
            ListTile(
              dense: true,
              title: Text('${pc['voucherNumber']} · ${pc['payeeName']} · TZS ${pc['amountTzs']}'),
              subtitle: Text('${pc['purpose']} · Status: ${pc['status']}'),
              trailing: _flag('canDisbursePettyCash') && pc['status'] == 'APPROVED'
                  ? FilledButton.tonal(
                      onPressed: () => _postAction(
                        '/api/v1/accounting/petty-cash/${pc['id']}/disburse',
                        {},
                        'Petty cash disbursed',
                      ),
                      child: const Text('Disburse'),
                    )
                  : null,
            ),
        ],
      ),
    );
  }

  Widget _buildProcurementSection() {
    return ErpSectionCard(
      title: 'Procurement, 3-Way Match & Payment Vouchers',
      subtitle: 'Vendors (${_vendors.length}) · POs (${_orders.length}) · GRNs (${_grns.length}) · Vouchers (${_vouchers.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_flag('canManageProcurement'))
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Add Supplier / Vendor',
                    label1: 'Vendor Name',
                    label2: 'TIN Number',
                    label3: 'Bank Account',
                    onSave: (name, tin, bank) => _postAction(
                      '/api/v1/procurement/vendors',
                      {'name': name, 'tinNumber': tin, 'bankAccount': bank},
                      'Vendor saved',
                    ),
                  ),
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Add Vendor'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Create & Submit Purchase Order',
                    label1: 'Vendor Name',
                    label2: 'Department',
                    label3: 'Total (TZS)',
                    onSave: (vendor, dept, amt) => _postAction(
                      '/api/v1/procurement/orders',
                      {
                        'vendorName': vendor,
                        'department': dept,
                        'totalTzs': double.tryParse(amt) ?? 0,
                        'submitNow': true,
                      },
                      'Purchase Order submitted for Chief Accountant approval',
                    ),
                  ),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('New PO'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Record Goods Received Note (GRN)',
                    label1: 'Approved PO ID',
                    label2: 'Delivery Note Ref',
                    label3: 'Received Value (TZS)',
                    onSave: (poId, dn, amt) => _postAction(
                      '/api/v1/procurement/grn',
                      {'poId': poId, 'deliveryNoteRef': dn, 'totalReceivedTzs': double.tryParse(amt) ?? 0},
                      'GRN recorded',
                    ),
                  ),
                  icon: const Icon(Icons.inventory_outlined),
                  label: const Text('Record GRN'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Record Supplier Invoice (3-Way Match)',
                    label1: 'Invoice Number',
                    label2: 'PO ID (blank if utility bill)',
                    label3: 'Invoice Amount (TZS)',
                    onSave: (invNo, poId, amt) => _postAction(
                      '/api/v1/procurement/supplier-invoices',
                      {'invoiceNumber': invNo, 'poId': poId, 'amountTzs': double.tryParse(amt) ?? 0},
                      'Supplier invoice recorded',
                    ),
                  ),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Record Invoice'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Prepare Payment Voucher',
                    label1: 'Supplier Invoice ID',
                    label2: 'Payee Name',
                    label3: 'Amount (TZS)',
                    onSave: (sinvId, payee, amt) => _postAction(
                      '/api/v1/accounting/payment-vouchers',
                      {
                        if (sinvId.isNotEmpty) 'supplierInvoiceId': sinvId,
                        if (payee.isNotEmpty) 'payeeName': payee,
                        if ((double.tryParse(amt) ?? 0) > 0) 'amountTzs': double.tryParse(amt),
                      },
                      'Payment voucher submitted for Chief Accountant approval',
                    ),
                  ),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('New Voucher'),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          const Text('Purchase Orders', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final po in _orders.take(6))
            ListTile(
              dense: true,
              title: Text('${po['id']} · ${po['vendorName']} · TZS ${po['totalTzs']}'),
              subtitle: Text('Dept: ${po['department']} · Status: ${po['status']}'),
              trailing: _flag('canApproveProcurementAndVouchers') &&
                      (po['status'] == 'SUBMITTED' || po['status'] == 'PENDING_APPROVAL')
                  ? Wrap(
                      spacing: 6,
                      children: [
                        FilledButton.tonal(
                          onPressed: () => _postAction(
                            '/api/v1/procurement/orders/${po['id']}/decide',
                            {'approve': true},
                            'PO approved',
                          ),
                          child: const Text('Approve'),
                        ),
                        TextButton(
                          onPressed: () => _postAction(
                            '/api/v1/procurement/orders/${po['id']}/decide',
                            {'approve': false, 'reason': 'Rejected during review'},
                            'PO rejected',
                          ),
                          child: const Text('Reject'),
                        ),
                      ],
                    )
                  : null,
            ),
          const Divider(),
          const Text('Supplier Invoices & 3-Way Match', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final inv in _supplierInvoices.take(6))
            ListTile(
              dense: true,
              title: Text('${inv['invoiceNumber']} · ${inv['vendorName']} · TZS ${inv['amountTzs']}'),
              subtitle: Text('Match: ${inv['threeWayMatchStatus']} · ${inv['matchNotes']}'),
            ),
          const Divider(),
          const Text('Payment Vouchers', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final v in _vouchers.take(6))
            ListTile(
              dense: true,
              title: Text('${v['voucherNumber']} · ${v['payeeName']} · TZS ${v['amountTzs']}'),
              subtitle: Text('Status: ${v['status']} · Ref: ${v['payoutReference'] ?? '-'}'),
              trailing: _buildVoucherActions(v),
            ),
          if (_storeReqs.isNotEmpty) ...[
            const Divider(),
            const Text('Staff Material & Procurement Requisitions', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final req in _storeReqs.where((r) => r['status'] == 'PENDING' || r['status'] == 'PROCUREMENT_REQUESTED').take(8))
              ListTile(
                dense: true,
                title: Text('${req['itemName']} x${req['quantity']} · ${req['department']}'),
                subtitle: Text('Status: ${req['status']} · By: ${req['requesterName'] ?? req['requestedBy']}${req['notes'] != null ? ' · ${req['notes']}' : ''}'),
                trailing: _flag('canManageProcurement')
                    ? Wrap(
                        spacing: 6,
                        children: [
                          FilledButton.tonal(
                            onPressed: () => _openTwoFieldDialog(
                              title: 'Convert Requisition to PO',
                              label1: 'Vendor Name',
                              label2: 'Total Amount (TZS)',
                              onSave: (vendor, total) => _postAction(
                                '/api/v1/store/requisitions/convert-to-po',
                                {
                                  'requisitionId': req['id'],
                                  'vendorName': vendor,
                                  'totalTzs': double.tryParse(total) ?? 0,
                                },
                                'Purchase Order created & submitted for Chief approval',
                              ),
                            ),
                            child: const Text('Convert to PO'),
                          ),
                        ],
                      )
                    : null,
              ),
          ],
        ],
      ),
    );
  }

  Widget? _buildVoucherActions(Map<String, dynamic> v) {
    final status = '${v['status'] ?? ''}';
    if (_flag('canApproveProcurementAndVouchers') && status == 'SUBMITTED') {
      return Wrap(
        spacing: 6,
        children: [
          FilledButton.tonal(
            onPressed: () => _postAction(
              '/api/v1/accounting/payment-vouchers/${v['id']}/decide',
              {'approve': true},
              'Payment voucher approved',
            ),
            child: const Text('Approve'),
          ),
          TextButton(
            onPressed: () => _postAction(
              '/api/v1/accounting/payment-vouchers/${v['id']}/decide',
              {'approve': false, 'reason': 'Rejected'},
              'Payment voucher rejected',
            ),
            child: const Text('Reject'),
          ),
        ],
      );
    }
    if (_flag('canManageAccountingLedgerAndReconciliation') && status == 'APPROVED') {
      return FilledButton(
        onPressed: () => _postAction(
          '/api/v1/accounting/payment-vouchers/${v['id']}/pay',
          {},
          'Payout authorized & posted to General Ledger',
        ),
        child: const Text('Authorize Pay'),
      );
    }
    return null;
  }

  Widget _buildChiefAccountantSection() {
    final voidRequests = _payments.where((p) => p['status'] == 'VOID_REQUESTED').toList();
    final pendingPetty = _pettyCash.where((p) => p['status'] == 'PENDING_APPROVAL').toList();
    return ErpSectionCard(
      title: 'Chief Accountant Approvals, Reconciliations & Controls',
      subtitle: 'Pending Voids (${voidRequests.length}) · Pending Petty Cash (${pendingPetty.length}) · Reconciliations (${_reconciliations.length})',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (_flag('canManageAccountingLedgerAndReconciliation'))
                FilledButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Run Bank / Control-Number Reconciliation',
                    label1: 'Type (BANK or CONTROL_NUMBER)',
                    label2: 'Account / Clearing Name',
                    label3: 'Statement Sample Line Amount (TZS)',
                    onSave: (type, acct, amt) => _postAction(
                      '/api/v1/accounting/bank-reconcile',
                      {
                        'reconciliationType': type.isEmpty ? 'BANK' : type,
                        'accountName': acct.isEmpty ? 'Main Operating Bank' : acct,
                        'lines': [
                          if ((double.tryParse(amt) ?? 0) > 0) {'reference': 'STMT-1', 'amountTzs': double.tryParse(amt)},
                        ],
                      },
                      'Reconciliation saved',
                    ),
                  ),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  label: const Text('Reconcile Bank / Control No.'),
                ),
              if (_flag('canManageFeeStructuresAndWaivers')) ...[
                OutlinedButton.icon(
                  onPressed: () => context.push('/finance/pending-admissions'),
                  icon: const Icon(Icons.how_to_reg_outlined),
                  label: const Text('Pending Fee Assignment'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openTwoFieldDialog(
                    title: 'Assign Student Bank Control No.',
                    label1: 'Student ID',
                    label2: 'Permanent Bank Control Number',
                    onSave: (studentId, ctrlNo) => _postAction(
                      '/api/v1/finance/students/$studentId/control-number',
                      {'bankControlNumber': ctrlNo},
                      'Permanent control number saved on student profile',
                    ),
                  ),
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: const Text('Assign Control No.'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/finance/categories'),
                  icon: const Icon(Icons.layers_outlined),
                  label: const Text('Fee & Installment Plans'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/finance/scholarships'),
                  icon: const Icon(Icons.discount_outlined),
                  label: const Text('Fee Waivers & Structures'),
                ),
              ],
              if (_flag('canProcessPayroll')) ...[
                OutlinedButton.icon(
                  onPressed: () => context.push('/hr/payroll'),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Payroll & Statutory Returns'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Close & Lock Fiscal Period',
                    label1: 'Period Key (e.g. 2026-06)',
                    label2: 'Start Date (YYYY-MM-DD)',
                    label3: 'End Date (YYYY-MM-DD)',
                    onSave: (key, start, end) => _postAction(
                      '/api/v1/accounting/periods/close',
                      {'periodKey': key, 'startDate': start, 'endDate': end},
                      'Fiscal period locked against backdated postings',
                    ),
                  ),
                  icon: const Icon(Icons.lock_clock_outlined),
                  label: const Text('Lock Fiscal Period'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _openThreeFieldDialog(
                    title: 'Dispose Fixed Asset',
                    label1: 'Asset ID',
                    label2: 'Sale Proceeds (TZS, 0 if write-off)',
                    label3: 'Disposal Reason',
                    onSave: (assetId, proceeds, reason) => _postAction(
                      '/api/v1/accounting/assets/$assetId/dispose',
                      {'proceedsTzs': double.tryParse(proceeds) ?? 0, 'reason': reason},
                      'Asset marked DISPOSED and posted to General Ledger',
                    ),
                  ),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Dispose Asset'),
                ),
              ],
              OutlinedButton.icon(
                onPressed: () => context.push('/finance/statements'),
                icon: const Icon(Icons.analytics_outlined),
                label: const Text('Statements, Periods, AR & EFT'),
              ),
            ],
          ),
          if (voidRequests.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Text('Receipt Void Requests', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final vr in voidRequests)
              ListTile(
                dense: true,
                title: Text('${vr['invoiceNo']} · TZS ${vr['amount']} (${vr['voidReason']})'),
                trailing: Wrap(
                  spacing: 6,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _postAction(
                        '/api/v1/finance/payments/${vr['id']}/void-decide',
                        {'approve': true},
                        'Receipt voided & reversing journal posted',
                      ),
                      child: const Text('Approve Void'),
                    ),
                    TextButton(
                      onPressed: () => _postAction(
                        '/api/v1/finance/payments/${vr['id']}/void-decide',
                        {'approve': false},
                        'Void request rejected',
                      ),
                      child: const Text('Reject'),
                    ),
                  ],
                ),
              ),
          ],
          if (pendingPetty.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Text('Pending Petty Cash Approvals', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final pc in pendingPetty)
              ListTile(
                dense: true,
                title: Text('${pc['voucherNumber']} · ${pc['payeeName']} · TZS ${pc['amountTzs']}'),
                subtitle: Text('${pc['purpose']}'),
                trailing: Wrap(
                  spacing: 6,
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _postAction(
                        '/api/v1/accounting/petty-cash/${pc['id']}/decide',
                        {'approve': true},
                        'Petty cash approved for Cashier disbursement',
                      ),
                      child: const Text('Approve'),
                    ),
                    TextButton(
                      onPressed: () => _postAction(
                        '/api/v1/accounting/petty-cash/${pc['id']}/decide',
                        {'approve': false, 'reason': 'Not approved'},
                        'Petty cash rejected',
                      ),
                      child: const Text('Reject'),
                    ),
                  ],
                ),
              ),
          ],
          if (_reconciliations.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            const Text('Reconciliation Log', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final r in _reconciliations.take(5))
              ListTile(
                dense: true,
                title: Text('${r['reconciliationType']} · ${r['accountName']} (${r['status']})'),
                subtitle: Text('Matched: ${r['matchedCount']} · Unmatched: ${r['unmatchedCount']} · Variance: TZS ${r['varianceTzs']}'),
              ),
          ],
        ],
      ),
    );
  }
}
