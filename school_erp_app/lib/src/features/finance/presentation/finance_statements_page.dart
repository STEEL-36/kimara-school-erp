import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class FinanceStatementsPage extends ConsumerStatefulWidget {
  const FinanceStatementsPage({super.key});

  @override
  ConsumerState<FinanceStatementsPage> createState() => _FinanceStatementsPageState();
}

class _FinanceStatementsPageState extends ConsumerState<FinanceStatementsPage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _statements = const {};
  Map<String, dynamic> _consolidated = const {};
  List<Map<String, dynamic>> _periods = const [];
  List<Map<String, dynamic>> _budgets = const [];
  Map<String, dynamic> _aging = const {};
  List<Map<String, dynamic>> _closeouts = const [];
  List<Map<String, dynamic>> _creditRefunds = const [];
  List<Map<String, dynamic>> _accounts = const [];
  final _consolidatedIdsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _consolidatedIdsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(financeRepositoryProvider);
    try {
      final results = await Future.wait([
        repo.getFinancialStatements().catchError((_) => <String, dynamic>{}),
        repo.listFiscalPeriods().catchError((_) => <Map<String, dynamic>>[]),
        repo.listBudgets().catchError((_) => <Map<String, dynamic>>[]),
        repo.getArAgingReport().catchError((_) => <String, dynamic>{}),
        repo.listCashCloseouts().catchError((_) => <Map<String, dynamic>>[]),
        repo.listCreditRefunds().catchError((_) => <Map<String, dynamic>>[]),
        repo.listAccounts().catchError((_) => <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _statements = results[0] as Map<String, dynamic>;
        _periods = results[1] as List<Map<String, dynamic>>;
        _budgets = results[2] as List<Map<String, dynamic>>;
        _aging = results[3] as Map<String, dynamic>;
        _closeouts = results[4] as List<Map<String, dynamic>>;
        _creditRefunds = results[5] as List<Map<String, dynamic>>;
        _accounts = results[6] as List<Map<String, dynamic>>;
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

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.danger : null,
        content: Text(msg),
      ),
    );
  }

  String _errMsg(Object e) {
    if (e is DioException && e.response?.data is Map) {
      return '${(e.response!.data as Map)['error'] ?? e.message}';
    }
    return '$e';
  }

  double _num(dynamic v) => (v as num?)?.toDouble() ?? double.tryParse('$v') ?? 0.0;

  Future<void> _downloadCsvExport(Future<Map<String, dynamic>> Function() fetcher, String fallbackName) async {
    try {
      final res = await fetcher();
      final b64 = res['base64']?.toString() ?? '';
      final csvText = (res['content'] ?? res['csv'])?.toString() ?? '';
      final bytes = b64.isNotEmpty
          ? base64Decode(b64)
          : (csvText.isNotEmpty ? utf8.encode(csvText) : utf8.encode(jsonEncode(res)));
      final filename = res['fileName']?.toString().isNotEmpty == true ? res['fileName'].toString() : fallbackName;
      downloadFile(bytes: bytes, filename: filename, mimeType: res['mimeType']?.toString() ?? 'text/csv');
      _showSnack('Downloaded $filename');
    } catch (e) {
      _showSnack('Export failed: ${_errMsg(e)}', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      scrollBody: false,
      title: 'Financial Statements & Controls',
      subtitle: 'Statements, Cash Flow, Consolidated Reporting, Fiscal Periods, AR Aging & Cash Drawer Controls',
      showBack: true,
      actions: [
        IconButton(onPressed: _loadAll, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
      ],
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErpEmptyState(
                  title: 'Unable to load financial reports',
                  message: _error,
                  icon: Icons.error_outline,
                  action: FilledButton(onPressed: _loadAll, child: const Text('Retry')),
                )
              : DefaultTabController(
                  length: 5,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      children: [
                        const TabBar(
                          isScrollable: true,
                          tabs: [
                            Tab(text: 'Statements & Statutory'),
                            Tab(text: 'Periods & Budgets'),
                            Tab(text: 'AR Aging & Refunds'),
                            Tab(text: 'Cash Closeouts'),
                            Tab(text: 'Chart of Accounts'),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildStatementsTab(),
                              _buildPeriodsAndBudgetsTab(),
                              _buildArAgingAndRefundsTab(),
                              _buildCashCloseoutsTab(),
                              _buildAccountsTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatementsTab() {
    final repo = ref.read(financeRepositoryProvider);
    final inc = (_statements['incomeStatement'] as Map?) ?? const {};
    final bs = (_statements['balanceSheet'] as Map?) ?? const {};
    final cf = (_statements['cashFlowStatement'] as Map?) ?? const {};
    final tb = (_statements['trialBalance'] as Map?) ?? const {};
    final bva = ((_statements['budgetVsActual'] as List?) ?? const []).whereType<Map>().toList();
    final consSummary = (_consolidated['consolidated'] as Map?) ?? const {};

    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _downloadCsvExport(() => repo.getStatutoryReturns(format: 'csv'), 'tra_statutory_return.csv'),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Download TRA Statutory CSV (PAYE/NSSF/SDL/WCF)'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _downloadCsvExport(() => repo.getStatutoryEft(format: 'csv'), 'bank_payroll_eft.csv'),
              icon: const Icon(Icons.account_balance_outlined),
              label: const Text('Download Bank Payroll EFT CSV'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: 220,
              child: ErpStatCard(
                label: 'Total Revenue',
                value: 'TZS ${_num(inc['revenueTzs']).toStringAsFixed(0)}',
                icon: Icons.trending_up,
                accentColor: AppColors.success,
              ),
            ),
            SizedBox(
              width: 220,
              child: ErpStatCard(
                label: 'Total Expenses',
                value: 'TZS ${_num(inc['expensesTzs']).toStringAsFixed(0)}',
                icon: Icons.trending_down,
                accentColor: AppColors.warning,
              ),
            ),
            SizedBox(
              width: 220,
              child: ErpStatCard(
                label: 'Net Surplus',
                value: 'TZS ${_num(inc['netSurplusTzs']).toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet_outlined,
                accentColor: AppColors.info,
              ),
            ),
            SizedBox(
              width: 220,
              child: ErpStatCard(
                label: 'Net Cash Change',
                value: 'TZS ${_num(cf['netCashChangeTzs']).toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                accentColor: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: 'Balance Sheet & Trial Balance',
          subtitle: 'Trial Balance Balanced: ${tb['isBalanced'] == true ? 'YES' : 'CHECK'} · Debits TZS ${_num(tb['totalDebitsTzs']).toStringAsFixed(0)} · Credits TZS ${_num(tb['totalCreditsTzs']).toStringAsFixed(0)}',
          child: Column(
            children: [
              ListTile(
                dense: true,
                title: const Text('Total Assets'),
                trailing: Text('TZS ${_num(bs['assetsTzs']).toStringAsFixed(2)}'),
              ),
              ListTile(
                dense: true,
                title: const Text('Total Liabilities'),
                trailing: Text('TZS ${_num(bs['liabilitiesTzs']).toStringAsFixed(2)}'),
              ),
              ListTile(
                dense: true,
                title: const Text('Total Equity'),
                trailing: Text('TZS ${_num(bs['equityTzs']).toStringAsFixed(2)}'),
              ),
              const Divider(),
              ListTile(
                dense: true,
                title: const Text('Operating Cash Inflow / Outflow'),
                trailing: Text(
                  '+${_num(cf['operatingInflowsTzs']).toStringAsFixed(0)} / -${_num(cf['operatingOutflowsTzs']).toStringAsFixed(0)} TZS',
                ),
              ),
              ListTile(
                dense: true,
                title: const Text('Investing Cash Flow'),
                trailing: Text('TZS ${_num(cf['investingCashFlowTzs']).toStringAsFixed(2)}'),
              ),
              ListTile(
                dense: true,
                title: const Text('Financing Cash Flow'),
                trailing: Text('TZS ${_num(cf['financingCashFlowTzs']).toStringAsFixed(2)}'),
              ),
            ],
          ),
        ),
        if (bva.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          ErpSectionCard(
            title: 'Budget vs. Actual',
            child: Column(
              children: [
                for (final row in bva)
                  ListTile(
                    dense: true,
                    title: Text('${row['department']} (${row['accountCode']})'),
                    subtitle: Text('Allocated: TZS ${_num(row['allocatedTzs']).toStringAsFixed(0)} · Actual: TZS ${_num(row['actualTzs']).toStringAsFixed(0)}'),
                    trailing: Text(
                      'Var: TZS ${_num(row['varianceTzs']).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _num(row['varianceTzs']) < 0 ? AppColors.danger : AppColors.success,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Consolidated Multi-School Statement',
          subtitle: 'Leave empty to summarize active school, or enter comma-separated school IDs',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _consolidatedIdsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'School IDs (e.g. sch-1,sch-2)',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: () async {
                      try {
                        final res = await repo.getConsolidatedStatements(schoolIds: _consolidatedIdsCtrl.text);
                        if (!mounted) return;
                        setState(() => _consolidated = res);
                      } catch (e) {
                        _showSnack(_errMsg(e), isError: true);
                      }
                    },
                    child: const Text('Load Consolidated'),
                  ),
                ],
              ),
              if (consSummary.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Combined Revenue: TZS ${_num(consSummary['revenueTzs']).toStringAsFixed(0)} · '
                  'Expenses: TZS ${_num(consSummary['expensesTzs']).toStringAsFixed(0)} · '
                  'Net Surplus: TZS ${_num(consSummary['netSurplusTzs']).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodsAndBudgetsTab() {
    final repo = ref.read(financeRepositoryProvider);
    return ListView(
      children: [
        ErpSectionCard(
          title: 'Fiscal Periods (Lock & Reopen)',
          subtitle: 'Locked periods block backdated payments, voids, journal entries, and closeouts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: _openLockPeriodDialog,
                  icon: const Icon(Icons.lock_clock_outlined),
                  label: const Text('Close & Lock Fiscal Period'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_periods.isEmpty)
                const Text('No fiscal periods recorded yet.')
              else
                for (final p in _periods)
                  ListTile(
                    dense: true,
                    title: Text('${p['periodKey']} (${p['startDate']} -> ${p['endDate']})'),
                    subtitle: Text('Status: ${p['status']} ${p['notes'] ?? ''}'),
                    trailing: '${p['status']}'.toUpperCase() == 'LOCKED'
                        ? OutlinedButton(
                            onPressed: () async {
                              try {
                                await repo.reopenFiscalPeriod(periodKey: '${p['periodKey']}', reason: 'Reopened via Finance console');
                                _showSnack('Period ${p['periodKey']} reopened');
                                await _loadAll();
                              } catch (e) {
                                _showSnack(_errMsg(e), isError: true);
                              }
                            },
                            child: const Text('Reopen'),
                          )
                        : const Chip(label: Text('OPEN')),
                  ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Department Budgets (PO Overrun Guard)',
          subtitle: 'New Purchase Orders check allocated department budget',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: _openBudgetDialog,
                  icon: const Icon(Icons.add_chart_outlined),
                  label: const Text('Set Department Budget'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_budgets.isEmpty)
                const Text('No department budgets configured yet.')
              else
                for (final b in _budgets)
                  ListTile(
                    dense: true,
                    title: Text('${b['department']} · ${b['fiscalYear']} (Acct ${b['accountCode']})'),
                    trailing: Text('TZS ${_num(b['allocatedTzs']).toStringAsFixed(0)}'),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArAgingAndRefundsTab() {
    final repo = ref.read(financeRepositoryProvider);
    final buckets = (_aging['buckets'] as Map?) ?? const {};
    final items = ((_aging['items'] as List?) ?? const []).whereType<Map>().toList();

    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () async {
                try {
                  final res = await repo.sendOverdueReminders();
                  _showSnack('Sent reminders to ${res['remindedCount'] ?? 0} overdue guardians');
                } catch (e) {
                  _showSnack(_errMsg(e), isError: true);
                }
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Send Overdue Fee Reminders'),
            ),
            FilledButton.tonalIcon(
              onPressed: _openCreditRefundDialog,
              icon: const Icon(Icons.swap_horiz_outlined),
              label: const Text('Request Credit / Refund / Sibling Transfer'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            Chip(label: Text('Current: TZS ${_num(buckets['current']).toStringAsFixed(0)}')),
            Chip(label: Text('1-30d: TZS ${_num(buckets['days1to30']).toStringAsFixed(0)}')),
            Chip(label: Text('31-60d: TZS ${_num(buckets['days31to60']).toStringAsFixed(0)}')),
            Chip(label: Text('61-90d: TZS ${_num(buckets['days61to90']).toStringAsFixed(0)}')),
            Chip(label: Text('90+d: TZS ${_num(buckets['days90Plus']).toStringAsFixed(0)}')),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Receivables Aging (${items.length} open invoices)',
          child: items.isEmpty
              ? const Text('No open fee receivables.')
              : Column(
                  children: [
                    for (final row in items.take(25))
                      ListTile(
                        dense: true,
                        title: Text('${row['studentName']} · ${row['invoiceNo']}'),
                        subtitle: Text('Due: ${row['dueDate']} · ${row['daysOverdue']}d overdue · ${row['bucket']}'),
                        trailing: Text('TZS ${_num(row['balanceTzs']).toStringAsFixed(0)}'),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Overpayment Credits, Refunds & Sibling Transfers',
          child: _creditRefunds.isEmpty
              ? const Text('No credit or refund requests submitted.')
              : Column(
                  children: [
                    for (final cr in _creditRefunds)
                      ListTile(
                        dense: true,
                        title: Text('${cr['creditType']} · Student ${cr['studentId']} · TZS ${_num(cr['amountTzs']).toStringAsFixed(0)}'),
                        subtitle: Text('Status: ${cr['status']} · Reason: ${cr['reason']} ${cr['targetStudentId'] != null ? '-> Target: ${cr['targetStudentId']}' : ''}'),
                        trailing: cr['status'] == 'PENDING_APPROVAL'
                            ? Wrap(
                                spacing: 6,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      try {
                                        await repo.decideCreditRefund('${cr['id']}', approve: true);
                                        _showSnack('Credit/refund approved');
                                        await _loadAll();
                                      } catch (e) {
                                        _showSnack(_errMsg(e), isError: true);
                                      }
                                    },
                                    child: const Text('Approve'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await repo.decideCreditRefund('${cr['id']}', approve: false);
                                        _showSnack('Credit/refund rejected');
                                        await _loadAll();
                                      } catch (e) {
                                        _showSnack(_errMsg(e), isError: true);
                                      }
                                    },
                                    child: const Text('Reject'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildCashCloseoutsTab() {
    final repo = ref.read(financeRepositoryProvider);
    return ListView(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: _openCashCloseoutDialog,
            icon: const Icon(Icons.point_of_sale_outlined),
            label: const Text('Submit Cashier End-of-Day Closeout'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Daily Cash Drawer Closeout Handovers',
          child: _closeouts.isEmpty
              ? const Text('No cash drawer closeouts submitted yet.')
              : Column(
                  children: [
                    for (final c in _closeouts)
                      ListTile(
                        dense: true,
                        title: Text('${c['closeoutDate']} · Counted TZS ${_num(c['countedCashTzs']).toStringAsFixed(0)} vs Expected TZS ${_num(c['expectedCashTzs']).toStringAsFixed(0)}'),
                        subtitle: Text('Variance: TZS ${_num(c['varianceTzs']).toStringAsFixed(0)} · Status: ${c['status']} · Cashier: ${c['cashierId']}'),
                        trailing: c['status'] == 'PENDING_APPROVAL'
                            ? Wrap(
                                spacing: 6,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      try {
                                        await repo.decideCashCloseout('${c['id']}', approve: true);
                                        _showSnack('Closeout approved');
                                        await _loadAll();
                                      } catch (e) {
                                        _showSnack(_errMsg(e), isError: true);
                                      }
                                    },
                                    child: const Text('Approve'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      try {
                                        await repo.decideCashCloseout('${c['id']}', approve: false);
                                        _showSnack('Closeout rejected');
                                        await _loadAll();
                                      } catch (e) {
                                        _showSnack(_errMsg(e), isError: true);
                                      }
                                    },
                                    child: const Text('Reject'),
                                  ),
                                ],
                              )
                            : null,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildAccountsTab() {
    return ListView(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: _openAccountDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add / Update Account'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Chart of Accounts (${_accounts.length})',
          child: Column(
            children: [
              for (final a in _accounts)
                ListTile(
                  dense: true,
                  leading: Text('${a['code']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  title: Text('${a['name']}'),
                  subtitle: Text('${a['type']} · Normal: ${a['normalBalance']}'),
                  trailing: Chip(label: Text((a['isActive'] == false) ? 'INACTIVE' : 'ACTIVE')),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openLockPeriodDialog() async {
    final keyCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Close & Lock Fiscal Period'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: keyCtrl, decoration: const InputDecoration(labelText: 'Period Key (e.g. 2027-01)')),
            TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start Date (YYYY-MM-DD)')),
            TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End Date (YYYY-MM-DD)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lock Period')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(financeRepositoryProvider).closeFiscalPeriod(
            periodKey: keyCtrl.text.trim(),
            startDate: startCtrl.text.trim(),
            endDate: endCtrl.text.trim(),
          );
      _showSnack('Fiscal period locked');
      await _loadAll();
    } catch (e) {
      _showSnack(_errMsg(e), isError: true);
    }
  }

  Future<void> _openBudgetDialog() async {
    final deptCtrl = TextEditingController(text: 'Academics');
    final acctCtrl = TextEditingController(text: '5200');
    final yearCtrl = TextEditingController(text: '${DateTime.now().year}');
    final amtCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Department Budget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: 'Department')),
            TextField(controller: acctCtrl, decoration: const InputDecoration(labelText: 'Expense Account Code')),
            TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Fiscal Year')),
            TextField(controller: amtCtrl, decoration: const InputDecoration(labelText: 'Allocated TZS'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(financeRepositoryProvider).upsertBudget({
        'department': deptCtrl.text.trim(),
        'accountCode': acctCtrl.text.trim(),
        'fiscalYear': yearCtrl.text.trim(),
        'allocatedTzs': double.tryParse(amtCtrl.text.trim()) ?? 0,
      });
      _showSnack('Department budget saved');
      await _loadAll();
    } catch (e) {
      _showSnack(_errMsg(e), isError: true);
    }
  }

  Future<void> _openCreditRefundDialog() async {
    final sidCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    var type = 'REFUND';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Request Overpayment Credit / Refund'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: sidCtrl, decoration: const InputDecoration(labelText: 'Student ID')),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const [
                  DropdownMenuItem(value: 'REFUND', child: Text('REFUND')),
                  DropdownMenuItem(value: 'TRANSFER', child: Text('TRANSFER (Sibling)')),
                  DropdownMenuItem(value: 'CREDIT_CARRYOVER', child: Text('CREDIT_CARRYOVER')),
                ],
                onChanged: (v) => setS(() => type = v ?? type),
                decoration: const InputDecoration(labelText: 'Credit Action Type'),
              ),
              if (type == 'TRANSFER')
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target Sibling Student ID')),
              TextField(controller: amtCtrl, decoration: const InputDecoration(labelText: 'Amount (TZS)'), keyboardType: TextInputType.number),
              TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(financeRepositoryProvider).requestCreditRefund(
            studentId: sidCtrl.text.trim(),
            creditType: type,
            amountTzs: double.tryParse(amtCtrl.text.trim()) ?? 0,
            reason: reasonCtrl.text.trim(),
            targetStudentId: type == 'TRANSFER' ? targetCtrl.text.trim() : null,
          );
      _showSnack('Credit/refund request submitted for Chief Accountant approval');
      await _loadAll();
    } catch (e) {
      _showSnack(_errMsg(e), isError: true);
    }
  }

  Future<void> _openCashCloseoutDialog() async {
    final amtCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit End-of-Day Cash Closeout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: amtCtrl, decoration: const InputDecoration(labelText: 'Counted Physical Cash (TZS)'), keyboardType: TextInputType.number),
            TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Handover Notes')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(financeRepositoryProvider).submitCashCloseout(
            countedCashTzs: double.tryParse(amtCtrl.text.trim()) ?? 0,
            notes: notesCtrl.text.trim(),
          );
      _showSnack('Cash drawer closeout submitted');
      await _loadAll();
    } catch (e) {
      _showSnack(_errMsg(e), isError: true);
    }
  }

  Future<void> _openAccountDialog() async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    var type = 'EXPENSE';
    var normal = 'DEBIT';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add / Update GL Account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Account Code (e.g. 5450)')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Account Name')),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const ['ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setS(() {
                  type = v ?? type;
                  normal = (type == 'ASSET' || type == 'EXPENSE') ? 'DEBIT' : 'CREDIT';
                }),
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
    try {
      await ref.read(financeRepositoryProvider).upsertAccount({
        'code': codeCtrl.text.trim(),
        'name': nameCtrl.text.trim(),
        'type': type,
        'normalBalance': normal,
      });
      _showSnack('Chart of Accounts updated');
      await _loadAll();
    } catch (e) {
      _showSnack(_errMsg(e), isError: true);
    }
  }
}
