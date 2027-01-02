import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StaffMaterialRequestPage extends ConsumerStatefulWidget {
  const StaffMaterialRequestPage({super.key});

  @override
  ConsumerState<StaffMaterialRequestPage> createState() => _StaffMaterialRequestPageState();
}

class _StaffMaterialRequestPageState extends ConsumerState<StaffMaterialRequestPage> {
  static const _departments = [
    'Academics',
    'Laboratory',
    'Boarding',
    'Kitchen',
    'Transport',
    'Health / Sickbay',
    'Security',
    'ICT / Printing',
    'Sports',
    'Administration',
    'Finance',
    'General',
  ];

  final _itemNameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _notesCtrl = TextEditingController();

  String? _selectedItemId;
  String _department = _departments.first;
  String _requestType = 'STOCK';
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  List<Map<String, dynamic>> _storeItems = const [];
  List<Map<String, dynamic>> _myRequisitions = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _itemNameCtrl.dispose();
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final results = await Future.wait([
        dio.get<Map<String, dynamic>>('/api/v1/store/items'),
        dio.get<Map<String, dynamic>>('/api/v1/store/requisitions'),
      ]);
      if (!mounted) return;
      setState(() {
        _storeItems = ((results[0].data?['items'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        _myRequisitions = ((results[1].data?['items'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _errMsg(e);
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final itemName = _itemNameCtrl.text.trim();
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (itemName.isEmpty || qty <= 0) {
      _showSnack('Enter item name and a positive quantity.', isError: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final effectiveType = (_selectedItemId == null || _selectedItemId!.isEmpty) ? 'PROCUREMENT' : _requestType;
      await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/api/v1/store/requisitions',
        data: {
          if (_selectedItemId != null && _selectedItemId!.isNotEmpty) 'itemId': _selectedItemId,
          'itemName': itemName,
          'quantity': qty,
          'department': _department,
          'requestType': effectiveType,
          if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      _itemNameCtrl.clear();
      _qtyCtrl.text = '1';
      _notesCtrl.clear();
      _selectedItemId = null;
      _showSnack('Material request submitted ($effectiveType)');
      await _loadAll();
    } catch (e) {
      _showSnack('Request failed: ${_errMsg(e)}', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _errMsg(Object e) {
    if (e is DioException && e.response?.data is Map) {
      return '${(e.response!.data as Map)['error'] ?? e.message}';
    }
    return '$e';
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: isError ? AppColors.danger : null, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      title: 'Request Materials & Supplies',
      subtitle: 'Request existing store items in any quantity, or submit non-catalog items for Procurement purchase',
      showBack: true,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErpEmptyState(
                  title: 'Unable to load store catalog',
                  message: _error,
                  icon: Icons.error_outline,
                  action: FilledButton(onPressed: _loadAll, child: const Text('Retry')),
                )
              : Material(
                  type: MaterialType.transparency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ErpSectionCard(
                        title: '1. Choose Store Item (Optional)',
                        subtitle: 'Select an item from Central Store stock, or type a new item below for Procurement',
                        child: _storeItems.isEmpty
                            ? const Text('No catalog items in stock yet — enter any needed item below for Procurement.')
                            : Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  for (final item in _storeItems.take(20))
                                    ChoiceChip(
                                      label: Text('${item['name']} (Stock: ${item['quantity'] ?? 0})'),
                                      selected: _selectedItemId == item['id'],
                                      onSelected: (selected) => setState(() {
                                        if (selected) {
                                          _selectedItemId = item['id']?.toString();
                                          _itemNameCtrl.text = item['name']?.toString() ?? '';
                                          final qtyAvail = (item['quantity'] as num?)?.toInt() ?? 0;
                                          _requestType = qtyAvail > 0 ? 'STOCK' : 'PROCUREMENT';
                                        } else {
                                          _selectedItemId = null;
                                          _requestType = 'PROCUREMENT';
                                        }
                                      }),
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: '2. Material / Procurement Request Details',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _itemNameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Item / Material Name (Required)',
                              ),
                              onChanged: (_) {
                                if (_selectedItemId != null) {
                                  setState(() => _selectedItemId = null);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _qtyCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Quantity Required'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              initialValue: _department,
                              items: [for (final d in _departments) DropdownMenuItem(value: d, child: Text(d))],
                              onChanged: (v) => setState(() => _department = v ?? _department),
                              decoration: const InputDecoration(labelText: 'Department'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              initialValue: _requestType,
                              items: const [
                                DropdownMenuItem(value: 'STOCK', child: Text('Issue from Central Store')),
                                DropdownMenuItem(value: 'PROCUREMENT', child: Text('Purchase via Procurement')),
                              ],
                              onChanged: (v) => setState(() => _requestType = v ?? _requestType),
                              decoration: const InputDecoration(labelText: 'Fulfillment Route'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _notesCtrl,
                              maxLines: 2,
                              decoration: const InputDecoration(labelText: 'Justification / Specifications (Optional)'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.icon(
                                onPressed: _submitting ? null : _submit,
                                icon: const Icon(Icons.send_outlined),
                                label: Text(_submitting ? 'Submitting...' : 'Submit Material Request'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: 'My Submitted Requests (${_myRequisitions.length})',
                        subtitle: 'Track Store issue and Procurement PO status',
                        child: _myRequisitions.isEmpty
                            ? const Text('No material requests submitted yet.')
                            : Column(
                                children: [
                                  for (final r in _myRequisitions)
                                    ListTile(
                                      dense: true,
                                      title: Text('${r['itemName']} x${r['quantity']} · ${r['department'] ?? ''}'),
                                      subtitle: Text(
                                        'Status: ${r['status']}${r['poId'] != null ? ' · PO: ${r['poId']}' : ''}${r['notes'] != null ? ' · ${r['notes']}' : ''}',
                                      ),
                                      trailing: Chip(label: Text('${r['status'] ?? 'PENDING'}')),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
