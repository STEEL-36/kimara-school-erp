import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

/// Unified Enterprise Operations Hub covering Admissions CRM, Alumni & QR Certificates,
/// PTM & Counseling/IEP, Cashless Campus Wallet POS, Store & Facilities, Gate Pickups & Consents,
/// Financial Statements/Budgets, Staff Leave (ESS) & Custom Report Builder.
class EnterpriseOperationsHubPage extends ConsumerStatefulWidget {
  const EnterpriseOperationsHubPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<EnterpriseOperationsHubPage> createState() => _EnterpriseOperationsHubPageState();
}

class _EnterpriseOperationsHubPageState extends ConsumerState<EnterpriseOperationsHubPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 8, vsync: this, initialIndex: widget.initialTabIndex);

  bool _loading = true;
  String? _banner;

  List<dynamic> _admissions = const [];
  List<dynamic> _alumni = const [];
  List<dynamic> _certificates = const [];
  List<dynamic> _ptmSlots = const [];
  List<dynamic> _counseling = const [];
  List<dynamic> _wallets = const [];
  List<dynamic> _walletTxns = const [];
  List<dynamic> _storeItems = const [];
  List<dynamic> _storeReqs = const [];
  List<dynamic> _tickets = const [];
  List<dynamic> _pickups = const [];
  List<dynamic> _consents = const [];
  List<dynamic> _budgets = const [];
  Map<String, dynamic> _statements = const {};
  List<dynamic> _staffLeaves = const [];
  Map<String, dynamic>? _customReport;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    final dio = ref.read(dioProvider);
    final roles = ref.read(authSessionProvider)?.roles ?? const <UserRole>{};
    final isLead = roles.any((r) => const {
          UserRole.superAdmin,
          UserRole.administration,
          UserRole.headmaster,
          UserRole.headmasterLower,
          UserRole.headmasterSecondary,
          UserRole.institutionDirector,
          UserRole.schoolDirector,
        }.contains(r));
    final canAdmissions = isLead ||
        roles.any((r) => const {
              UserRole.schoolSecretary,
              UserRole.academicMaster,
              UserRole.academicMasterLower,
              UserRole.academicMasterSecondary,
            }.contains(r));
    final canCounseling = isLead ||
        roles.any((r) => const {
              UserRole.schoolDoctor,
              UserRole.schoolNurse,
              UserRole.disciplineOfficer,
              UserRole.classTeacher,
            }.contains(r));
    final canFinance = roles.any((r) => const {
          UserRole.superAdmin,
          UserRole.administration,
          UserRole.headmaster,
          UserRole.headmasterLower,
          UserRole.headmasterSecondary,
          UserRole.accountsStaff,
          UserRole.procurementAccountant,
          UserRole.chiefAccountant,
        }.contains(r));

    Future<Map<String, dynamic>> safeGet(String path) async {
      try {
        final r = await dio.get<Map<String, dynamic>>(path);
        return r.data ?? const {};
      } catch (_) {
        return const {};
      }
    }

    final res = await Future.wait([
      canAdmissions ? safeGet('/api/v1/admissions/applications') : Future.value(const <String, dynamic>{}),
      safeGet('/api/v1/alumni'),
      safeGet('/api/v1/certificates'),
      safeGet('/api/v1/ptm/slots'),
      canCounseling ? safeGet('/api/v1/counseling/records') : Future.value(const <String, dynamic>{}),
      safeGet('/api/v1/wallets'),
      safeGet('/api/v1/wallets/transactions'),
      safeGet('/api/v1/store/items'),
      safeGet('/api/v1/store/requisitions'),
      safeGet('/api/v1/facilities/tickets'),
      safeGet('/api/v1/security/guardian-pickups'),
      safeGet('/api/v1/parents/consents'),
      canFinance ? safeGet('/api/v1/accounting/budgets') : Future.value(const <String, dynamic>{}),
      canFinance ? safeGet('/api/v1/accounting/statements') : Future.value(const <String, dynamic>{}),
      safeGet('/api/v1/hr/staff-leave'),
    ]);
    if (!mounted) return;
    setState(() {
      _admissions = (res[0]['items'] as List?) ?? const [];
      _alumni = (res[1]['items'] as List?) ?? const [];
      _certificates = (res[2]['items'] as List?) ?? const [];
      _ptmSlots = (res[3]['items'] as List?) ?? const [];
      _counseling = (res[4]['items'] as List?) ?? const [];
      _wallets = (res[5]['items'] as List?) ?? const [];
      _walletTxns = (res[6]['items'] as List?) ?? const [];
      _storeItems = (res[7]['items'] as List?) ?? const [];
      _storeReqs = (res[8]['items'] as List?) ?? const [];
      _tickets = (res[9]['items'] as List?) ?? const [];
      _pickups = (res[10]['items'] as List?) ?? const [];
      _consents = (res[11]['items'] as List?) ?? const [];
      _budgets = (res[12]['items'] as List?) ?? const [];
      _statements = res[13];
      _staffLeaves = (res[14]['items'] as List?) ?? const [];
      _loading = false;
    });
  }

  Future<void> _postAndReload(String path, Map<String, dynamic> body, String okMsg) async {
    try {
      await ref.read(dioProvider).post(path, data: body);
      setState(() => _banner = okMsg);
      await _loadAll();
    } on DioException catch (e) {
      setState(() => _banner = 'Error: ${e.response?.data?['error'] ?? e.message}');
    }
  }

  Future<void> _prompt2(
    String title,
    String l1,
    String l2,
    Future<void> Function(String a, String b) onOk, {
    String def1 = '',
    String def2 = '',
  }) async {
    final c1 = TextEditingController(text: def1);
    final c2 = TextEditingController(text: def2);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: c1, decoration: InputDecoration(labelText: l1)),
            const SizedBox(height: 8),
            TextField(controller: c2, decoration: InputDecoration(labelText: l2)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) await onOk(c1.text.trim(), c2.text.trim());
    c1.dispose();
    c2.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tb = (_statements['trialBalance'] as Map?)?.cast<String, dynamic>() ?? const {};
    final inc = (_statements['incomeStatement'] as Map?)?.cast<String, dynamic>() ?? const {};
    final bs = (_statements['balanceSheet'] as Map?)?.cast<String, dynamic>() ?? const {};

    return ErpPageScaffold(
      title: 'Enterprise Operations Hub',
      subtitle: 'Admissions CRM, Alumni & QR Certificates, Campus Wallet POS, Store, Statements & ESS',
      scrollBody: false,
      actions: [
        IconButton(onPressed: _loading ? null : _loadAll, icon: const Icon(Icons.refresh)),
      ],
      child: Column(
        children: [
          if (_banner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: Material(
                color: AppColors.seed.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Expanded(child: Text(_banner!, style: const TextStyle(fontWeight: FontWeight.w500))),
                      IconButton(onPressed: () => setState(() => _banner = null), icon: const Icon(Icons.close, size: 18)),
                    ],
                  ),
                ),
              ),
            ),
          TabBar(
            controller: _tabs,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Admissions CRM'),
              Tab(text: 'Alumni & Certs'),
              Tab(text: 'PTM & IEP'),
              Tab(text: 'Wallet & POS'),
              Tab(text: 'Store & Fixes'),
              Tab(text: 'Pickups & Consent'),
              Tab(text: 'Statements & Budget'),
              Tab(text: 'Staff Leave & Reports'),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabs,
                    children: [
                      // 1. Admissions CRM
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'New Admission Application',
                                  'Applicant Name',
                                  'Guardian Phone (+255...)',
                                  (a, b) => _postAndReload(
                                    '/api/v1/public/admissions/apply',
                                    {
                                      'applicantName': a,
                                      'classApplied': 'Standard I',
                                      'guardianName': 'Parent of $a',
                                      'guardianPhone': b,
                                    },
                                    'Application submitted.',
                                  ),
                                ),
                                icon: const Icon(Icons.person_add_outlined),
                                label: const Text('New Application'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final raw in _admissions.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${raw['applicantName']} (${raw['trackingCode']})'),
                                subtitle: Text('Class: ${raw['classApplied']} · Stage: ${raw['stage']} · Guardian: ${raw['guardianName']} (${raw['guardianPhone']})'),
                                trailing: FilledButton.tonal(
                                  onPressed: () => _postAndReload(
                                    '/api/v1/admissions/applications/${raw['id']}/advance',
                                    {'stage': raw['stage'] == 'APPLIED' ? 'INTERVIEW' : 'OFFERED', 'entranceScore': 85},
                                    'Application stage updated.',
                                  ),
                                  child: Text(raw['stage'] == 'APPLIED' ? 'Invite Interview' : 'Issue Offer'),
                                ),
                              ),
                            ),
                        ],
                      ),

                      // 2. Alumni & QR Certificates
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Add Alumni Profile',
                                  'Full Name',
                                  'Current University / Occupation',
                                  (a, b) => _postAndReload(
                                    '/api/v1/alumni',
                                    {'fullName': a, 'graduationYear': '2025', 'currentInstitution': b},
                                    'Alumni profile added.',
                                  ),
                                ),
                                icon: const Icon(Icons.school_outlined),
                                label: const Text('Add Alumni'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _prompt2(
                                  'Issue Verifiable Certificate / Transcript',
                                  'Student ID',
                                  'Student Full Name',
                                  (a, b) => _postAndReload(
                                    '/api/v1/certificates',
                                    {'studentId': a, 'studentName': b, 'documentType': 'TRANSCRIPT'},
                                    'Verifiable certificate issued.',
                                  ),
                                ),
                                icon: const Icon(Icons.qr_code_2_outlined),
                                label: const Text('Issue QR Certificate'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Verifiable Certificates (${_certificates.length})', style: Theme.of(context).textTheme.titleMedium),
                          for (final c in _certificates.whereType<Map>())
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.verified_outlined, color: AppColors.success),
                                title: Text('${c['title']} — ${c['studentName']}'),
                                subtitle: Text('Code: ${c['verifyCode']} · Status: ${c['status']}'),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Alumni Directory (${_alumni.length})', style: Theme.of(context).textTheme.titleMedium),
                          for (final a in _alumni.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${a['fullName']} (Class of ${a['graduationYear']})'),
                                subtitle: Text('${a['currentInstitution'] ?? ''} · ${a['occupation'] ?? ''}'),
                              ),
                            ),
                        ],
                      ),

                      // 3. PTM & Counseling / IEP
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Create PTM Slot',
                                  'Date (YYYY-MM-DD)',
                                  'Location or Meeting Link',
                                  (a, b) => _postAndReload('/api/v1/ptm/slots', {'slotDate': a, 'locationOrLink': b}, 'PTM slot created.'),
                                ),
                                icon: const Icon(Icons.calendar_month_outlined),
                                label: const Text('Add PTM Slot'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _prompt2(
                                  'Add Counseling / IEP Record',
                                  'Student ID',
                                  'Accommodations / Notes',
                                  (a, b) => _postAndReload(
                                    '/api/v1/counseling/records',
                                    {'studentId': a, 'recordType': 'IEP', 'confidentialNotes': b},
                                    'Counseling / IEP record saved.',
                                  ),
                                ),
                                icon: const Icon(Icons.psychology_outlined),
                                label: const Text('New Counseling / IEP'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final s in _ptmSlots.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${s['teacherName']} · ${s['slotDate']} (${s['startTime']}-${s['endTime']})'),
                                subtitle: Text('${s['locationOrLink']} · Status: ${s['status']}'),
                                trailing: s['status'] == 'OPEN'
                                    ? FilledButton.tonal(
                                        onPressed: () => _prompt2(
                                          'Book PTM Slot',
                                          'Student ID',
                                          'Parent Note (optional)',
                                          (a, _) => _postAndReload(
                                            '/api/v1/ptm/slots/book',
                                            {'slotId': s['id'], 'studentId': a},
                                            'PTM slot booked.',
                                          ),
                                        ),
                                        child: const Text('Book'),
                                      )
                                    : null,
                              ),
                            ),
                          for (final c in _counseling.whereType<Map>())
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.lock_outline),
                                title: Text('${c['recordType']} · ${c['studentName']}'),
                                subtitle: Text('${c['confidentialNotes']}'),
                              ),
                            ),
                        ],
                      ),

                      // 4. Cashless Campus Wallet & Canteen POS
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Top Up Student Wallet',
                                  'Student ID',
                                  'Amount (TZS)',
                                  (a, b) => _postAndReload(
                                    '/api/v1/wallets/topup',
                                    {'studentId': a, 'studentName': a, 'amountTzs': double.tryParse(b) ?? 0},
                                    'Wallet topped up.',
                                  ),
                                ),
                                icon: const Icon(Icons.add_card_outlined),
                                label: const Text('Top Up Wallet'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _prompt2(
                                  'Canteen / Tuckshop POS Charge',
                                  'Student ID',
                                  'Amount (TZS)',
                                  (a, b) => _postAndReload(
                                    '/api/v1/wallets/pos-charge',
                                    {'studentId': a, 'amountTzs': double.tryParse(b) ?? 0, 'description': 'Canteen POS'},
                                    'POS purchase recorded.',
                                  ),
                                ),
                                icon: const Icon(Icons.point_of_sale_outlined),
                                label: const Text('POS Sale'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final w in _wallets.whereType<Map>())
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.account_balance_wallet_outlined),
                                title: Text('${w['studentName']} (${w['studentId']})'),
                                subtitle: Text('Balance: TZS ${w['balanceTzs']} · Daily cap: TZS ${w['dailyLimitTzs']}'),
                              ),
                            ),
                          for (final t in _walletTxns.whereType<Map>())
                            ListTile(
                              dense: true,
                              title: Text('${t['txnType']} · TZS ${t['amountTzs']}'),
                              subtitle: Text('${t['studentId']} · ${t['description']}'),
                            ),
                        ],
                      ),

                      // 5. General Store & Facilities Maintenance
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Add Store / Uniform Item',
                                  'Item Name',
                                  'Initial Quantity',
                                  (a, b) => _postAndReload(
                                    '/api/v1/store/items',
                                    {'name': a, 'quantity': int.tryParse(b) ?? 10, 'unitPriceTzs': 15000},
                                    'Store item saved.',
                                  ),
                                ),
                                icon: const Icon(Icons.inventory_2_outlined),
                                label: const Text('Add Store Item'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _prompt2(
                                  'Report Maintenance / IT Ticket',
                                  'Location',
                                  'Issue Title',
                                  (a, b) => _postAndReload(
                                    '/api/v1/facilities/tickets',
                                    {'location': a, 'title': b, 'priority': 'HIGH'},
                                    'Maintenance ticket logged.',
                                  ),
                                ),
                                icon: const Icon(Icons.build_outlined),
                                label: const Text('Report Ticket'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _prompt2(
                                  'Request Material / Purchase',
                                  'Item Name (e.g. Chalk Boxes)',
                                  'Quantity',
                                  (name, qty) => _postAndReload(
                                    '/api/v1/store/requisitions',
                                    {
                                      'itemName': name,
                                      'quantity': int.tryParse(qty) ?? 1,
                                      'requestType': 'PROCUREMENT',
                                    },
                                    'Material requisition sent to Store / Procurement.',
                                  ),
                                ),
                                icon: const Icon(Icons.shopping_bag_outlined),
                                label: const Text('Custom Requisition'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Central Store Stock (${_storeItems.length})', style: Theme.of(context).textTheme.titleMedium),
                          for (final i in _storeItems.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${i['name']} (${i['category']})'),
                                subtitle: Text('SKU: ${i['sku']} · Qty: ${i['quantity']} · Unit TZS ${i['unitPriceTzs']}'),
                                trailing: FilledButton.tonal(
                                  onPressed: () => _postAndReload(
                                    '/api/v1/store/requisitions',
                                    {'itemId': i['id'], 'itemName': i['name'], 'quantity': 1},
                                    'Stock requisition submitted.',
                                  ),
                                  child: const Text('Request 1'),
                                ),
                              ),
                            ),
                          for (final r in _storeReqs.whereType<Map>())
                            ListTile(
                              title: Text('Requisition: ${r['itemName']} x${r['quantity']} (${r['status']})'),
                              trailing: (r['status'] == 'PENDING' || r['status'] == 'PROCUREMENT_REQUESTED')
                                  ? Wrap(
                                      spacing: 6,
                                      children: [
                                        FilledButton(
                                          onPressed: () => _postAndReload(
                                            '/api/v1/store/requisitions/approve',
                                            {'requisitionId': r['id'], 'approve': true},
                                            'Stock issued.',
                                          ),
                                          child: const Text('Approve'),
                                        ),
                                        if (r['status'] == 'PENDING')
                                          OutlinedButton(
                                            onPressed: () => _postAndReload(
                                              '/api/v1/store/requisitions/approve',
                                              {'requisitionId': r['id'], 'action': 'NEEDS_PROCUREMENT'},
                                              'Forwarded to Procurement.',
                                            ),
                                            child: const Text('To Procurement'),
                                          ),
                                      ],
                                    )
                                  : null,
                            ),
                          Text('Maintenance / Helpdesk (${_tickets.length})', style: Theme.of(context).textTheme.titleMedium),
                          for (final f in _tickets.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${f['title']} (${f['location']})'),
                                subtitle: Text('Priority: ${f['priority']} · Status: ${f['status']}'),
                                trailing: f['status'] == 'OPEN'
                                    ? TextButton(
                                        onPressed: () => _postAndReload(
                                          '/api/v1/facilities/tickets/status',
                                          {'ticketId': f['id'], 'status': 'RESOLVED'},
                                          'Ticket resolved.',
                                        ),
                                        child: const Text('Resolve'),
                                      )
                                    : null,
                              ),
                            ),
                        ],
                      ),

                      // 6. Gate Pickups & Parental Consents
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Authorize Guardian Pickup',
                                  'Student ID',
                                  'Authorized Guardian Name',
                                  (a, b) => _postAndReload(
                                    '/api/v1/security/guardian-pickups',
                                    {'studentId': a, 'guardianName': b},
                                    'Pickup OTP generated.',
                                  ),
                                ),
                                icon: const Icon(Icons.verified_user_outlined),
                                label: const Text('Authorize Pickup'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _prompt2(
                                  'Save Parental Consent',
                                  'Student ID',
                                  'Consent Type (TRIP / MEDIA_PHOTO / MEDICAL)',
                                  (a, b) => _postAndReload(
                                    '/api/v1/parents/consents',
                                    {'studentId': a, 'consentType': b, 'granted': true},
                                    'Consent saved.',
                                  ),
                                ),
                                icon: const Icon(Icons.fact_check_outlined),
                                label: const Text('Update Consent'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final p in _pickups.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${p['guardianName']} for ${p['studentName']}'),
                                subtitle: Text('OTP: ${p['pickupOtp']} · Status: ${p['status']}'),
                                trailing: p['status'] == 'PENDING'
                                    ? FilledButton(
                                        onPressed: () => _postAndReload(
                                          '/api/v1/security/guardian-pickups/verify',
                                          {'pickupId': p['id'], 'pickupOtp': p['pickupOtp']},
                                          'Student released to verified guardian.',
                                        ),
                                        child: const Text('Verify Release'),
                                      )
                                    : null,
                              ),
                            ),
                          for (final c in _consents.whereType<Map>())
                            ListTile(
                              leading: Icon(c['granted'] == true ? Icons.check_circle : Icons.cancel, color: c['granted'] == true ? AppColors.success : AppColors.danger),
                              title: Text('${c['consentType']} · ${c['studentId']}'),
                              subtitle: Text(c['granted'] == true ? 'Granted' : 'Declined'),
                            ),
                        ],
                      ),

                      // 7. Financial Statements, Budgets & Depreciation
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Set Department Budget',
                                  'Department',
                                  'Allocated Amount (TZS)',
                                  (a, b) => _postAndReload(
                                    '/api/v1/accounting/budgets',
                                    {'department': a, 'allocatedTzs': double.tryParse(b) ?? 5000000},
                                    'Department budget saved.',
                                  ),
                                  def1: 'Science Lab',
                                  def2: '4000000',
                                ),
                                icon: const Icon(Icons.savings_outlined),
                                label: const Text('Set Budget'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () => _postAndReload(
                                  '/api/v1/accounting/assets/depreciate',
                                  const {},
                                  'Monthly fixed-asset depreciation executed.',
                                ),
                                icon: const Icon(Icons.trending_down_outlined),
                                label: const Text('Run Asset Depreciation'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Live Financial Statements', style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 6),
                                  Text('Trial Balance: Debits TZS ${tb['totalDebits'] ?? 0} · Credits TZS ${tb['totalCredits'] ?? 0} · Balanced: ${tb['balanced'] ?? true}'),
                                  Text('Income Statement: Revenue TZS ${inc['revenueTzs'] ?? 0} · Expenses TZS ${inc['expensesTzs'] ?? 0} · Net Surplus TZS ${inc['netSurplusTzs'] ?? 0}'),
                                  Text('Balance Sheet: Assets TZS ${bs['assetsTzs'] ?? 0} · Liabilities TZS ${bs['liabilitiesTzs'] ?? 0} · Equity+Surplus TZS ${bs['equityPlusSurplusTzs'] ?? 0}'),
                                ],
                              ),
                            ),
                          ),
                          for (final b in _budgets.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${b['department']} (${b['fiscalYear']})'),
                                subtitle: Text('Account ${b['accountCode']} · Allocated: TZS ${b['allocatedTzs']}'),
                              ),
                            ),
                        ],
                      ),

                      // 8. Staff Leave (ESS) & Custom Report Builder
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => _prompt2(
                                  'Submit Staff Leave Request',
                                  'Dates (YYYY-MM-DD to YYYY-MM-DD)',
                                  'Reason',
                                  (a, b) {
                                    final parts = a.split('to');
                                    return _postAndReload('/api/v1/hr/staff-leave', {
                                      'startDate': parts.first.trim(),
                                      'endDate': (parts.length > 1 ? parts[1] : parts.first).trim(),
                                      'reason': b,
                                    }, 'Staff leave submitted.');
                                  },
                                  def1: '2026-08-01 to 2026-08-04',
                                ),
                                icon: const Icon(Icons.event_available_outlined),
                                label: const Text('Apply Leave'),
                              ),
                              FilledButton.tonalIcon(
                                onPressed: () async {
                                  final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
                                    '/api/v1/reports/custom',
                                    data: {'dataset': 'admissions'},
                                  );
                                  if (!mounted) return;
                                  setState(() => _customReport = res.data);
                                },
                                icon: const Icon(Icons.analytics_outlined),
                                label: const Text('Run Custom Report'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final l in _staffLeaves.whereType<Map>())
                            Card(
                              child: ListTile(
                                title: Text('${l['staffName']} · ${l['leaveType']} (${l['status']})'),
                                subtitle: Text('${l['startDate']} → ${l['endDate']} · ${l['reason']}'),
                                trailing: l['status'] == 'PENDING'
                                    ? FilledButton.tonal(
                                        onPressed: () => _postAndReload(
                                          '/api/v1/hr/staff-leave/decide',
                                          {'leaveId': l['id'], 'approve': true},
                                          'Leave approved.',
                                        ),
                                        child: const Text('Approve'),
                                      )
                                    : null,
                              ),
                            ),
                          if (_customReport != null)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Text(
                                  'Custom Report (${_customReport!['dataset']}): ${_customReport!['count']} rows · Columns: ${(_customReport!['headers'] as List?)?.join(', ')}',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
