import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Chief Accountant fee & extra-charge installment plans (Boarding vs Day, Transport, Tuition, etc.).
class FinanceCategoriesPage extends ConsumerStatefulWidget {
  const FinanceCategoriesPage({super.key});

  @override
  ConsumerState<FinanceCategoriesPage> createState() => _FinanceCategoriesPageState();
}

class _FinanceCategoriesPageState extends ConsumerState<FinanceCategoriesPage> {
  String _filter = 'ALL';

  static const _chargeTypes = <String>[
    'TUITION',
    'BOARDING',
    'TRANSPORT',
    'EXAM',
    'UNIFORM',
    'ADMISSION',
    'OTHER',
  ];

  static String _chargeTypeLabel(String type) => switch (type.toUpperCase()) {
        'TUITION' => 'Tuition Fee',
        'BOARDING' => 'Boarding & Hostel',
        'TRANSPORT' => 'School Transport',
        'EXAM' => 'Exams & NECTA',
        'UNIFORM' => 'Uniforms & Books',
        'ADMISSION' => 'Admission & Registration',
        _ => 'Other Cost',
      };

  static String _studentTypeLabel(String? type) => switch ((type ?? '').trim().toUpperCase()) {
        'BOARDING' => 'Boarding Only',
        'DAY_SCHOLAR' || 'DAY' => 'Day Scholars Only',
        _ => 'All Students',
      };

  bool _matchesFilter(Map<String, dynamic> item) {
    final sType = '${item['studentType'] ?? item['student_type'] ?? ''}'.trim().toUpperCase();
    final cType = '${item['chargeType'] ?? item['charge_type'] ?? 'TUITION'}'.trim().toUpperCase();
    final reqTransport = item['requiresTransport'] == true || item['requires_transport'] == 1 || cType == 'TRANSPORT';
    return switch (_filter) {
      'BOARDING' => sType == 'BOARDING',
      'DAY_SCHOLAR' => sType == 'DAY_SCHOLAR' || sType == 'DAY',
      'TRANSPORT' => reqTransport || cType == 'TRANSPORT',
      'OTHER' => cType != 'TUITION' && cType != 'TRANSPORT',
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final structuresAsync = ref.watch(feeStructuresProvider);
    final roles = ref.watch(authSessionProvider)?.roles ?? const <UserRole>{};
    final canManage = roles.any(
      (r) =>
          r == UserRole.chiefAccountant ||
          r == UserRole.accountsStaff ||
          r == UserRole.administration ||
          r == UserRole.superAdmin,
    );

    return ErpPageScaffold(
      title: context.l10n.financeFeeCategories,
      subtitle: context.l10n.financeFeeCategoriesSubtitle,
      showBack: true,
      actions: [
        if (canManage)
          FilledButton.icon(
            onPressed: () => _openPlanDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Fee / Charge Plan'),
          ),
      ],
      child: structuresAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.financeCouldNotLoadFeeStructures,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(feeStructuresProvider),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.financeNoFeeStructures,
              message: context.l10n.financeNoFeeStructuresMessage,
              icon: Icons.label_off_outlined,
              action: canManage
                  ? FilledButton.icon(
                      onPressed: () => _openPlanDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create First Fee Plan'),
                    )
                  : null,
            );
          }
          final filtered = items.where(_matchesFilter).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in const [
                    ('ALL', 'All Plans'),
                    ('BOARDING', 'Boarding Fees'),
                    ('DAY_SCHOLAR', 'Day Scholar Fees'),
                    ('TRANSPORT', 'Transport Installments'),
                    ('OTHER', 'Other Extra Costs'),
                  ])
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _filter == entry.$1,
                      onSelected: (_) => setState(() => _filter = entry.$1),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ErpSectionCard(
                title: context.l10n.financeActiveFeeStructures,
                subtitle: 'Chief Accountant controls Boarding vs Day fees, transport/extra charges, and installment schedules.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                        child: Text('No fee or charge plans match this filter.'),
                      )
                    else
                      for (var i = 0; i < filtered.length; i++) ...[
                        _PlanTile(
                          item: filtered[i],
                          canManage: canManage,
                          onEdit: () => _openPlanDialog(context, existing: filtered[i]),
                          onToggleStatus: () => _toggleStatus(filtered[i]),
                        ),
                        if (i < filtered.length - 1) const Divider(height: 16),
                      ],
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      context.l10n.financeUseFeeCollectionHint,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _toggleStatus(Map<String, dynamic> item) async {
    final id = item['id'] as String? ?? '';
    if (id.isEmpty) return;
    final currentStatus = '${item['status'] ?? 'ACTIVE'}'.toUpperCase();
    final nextStatus = currentStatus == 'ACTIVE' ? 'INACTIVE' : 'ACTIVE';
    try {
      await ref.read(financeRepositoryProvider).updateFeeStructure(id, {'status': nextStatus});
      ref.invalidate(feeStructuresProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Plan marked $nextStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _openPlanDialog(BuildContext context, {Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?['name'] as String? ?? '');
    final classCtrl = TextEditingController(text: (existing?['className'] ?? existing?['class_name'] ?? '') as String);
    final termCtrl = TextEditingController(text: (existing?['termLabel'] ?? existing?['term_label'] ?? 'Term I') as String);
    final existingAmt = double.tryParse('${existing?['amountTzs'] ?? existing?['amount_tzs'] ?? 0}') ?? 0;
    final amountCtrl = TextEditingController(text: existingAmt > 0 ? existingAmt.toStringAsFixed(0) : '');
    final existingCount = int.tryParse('${existing?['installmentCount'] ?? existing?['installment_count'] ?? 3}') ?? 3;
    final countCtrl = TextEditingController(text: '$existingCount');
    final firstDueCtrl = TextEditingController(
      text: ((existing?['installments'] as List<dynamic>?)?.firstOrNull as Map?)?['dueDate']?.toString() ??
          DateTime.now().add(const Duration(days: 15)).toIso8601String().substring(0, 10),
    );
    final intervalCtrl = TextEditingController(text: '90');

    var chargeType = '${existing?['chargeType'] ?? existing?['charge_type'] ?? 'TUITION'}'.toUpperCase();
    if (!_chargeTypes.contains(chargeType)) chargeType = 'TUITION';
    var studentType = '${existing?['studentType'] ?? existing?['student_type'] ?? ''}'.toUpperCase();
    if (studentType == 'DAY') studentType = 'DAY_SCHOLAR';
    var requiresTransport = existing?['requiresTransport'] == true ||
        existing?['requires_transport'] == 1 ||
        chargeType == 'TRANSPORT';

    List<Map<String, dynamic>> buildPreview() {
      final total = double.tryParse(amountCtrl.text.trim()) ?? 0;
      final count = (int.tryParse(countCtrl.text.trim()) ?? 1).clamp(1, 12);
      if (total <= 0) return const [];
      final anchor = DateTime.tryParse(firstDueCtrl.text.trim()) ?? DateTime.now().add(const Duration(days: 15));
      final stepDays = (int.tryParse(intervalCtrl.text.trim()) ?? 90).clamp(1, 365);
      final per = (total / count).floorToDouble();
      var assigned = 0.0;
      final rows = <Map<String, dynamic>>[];
      for (var i = 0; i < count; i++) {
        final share = i == count - 1 ? total - assigned : per;
        assigned += share;
        final due = anchor.add(Duration(days: i * stepDays)).toIso8601String().substring(0, 10);
        rows.add({
          'label': count == 1 ? termCtrl.text.trim() : 'Installment ${i + 1}/$count',
          'amount': share,
          'dueDate': due,
        });
      }
      return rows;
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final preview = buildPreview();
          return AlertDialog(
            title: Text(isEdit ? 'Edit Fee / Installment Plan' : 'New Fee / Extra Charge Plan'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Plan Name (e.g. Form I Boarding Tuition / Bus Transport)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: chargeType,
                      decoration: const InputDecoration(labelText: 'Charge Category'),
                      items: [
                        for (final c in _chargeTypes)
                          DropdownMenuItem(value: c, child: Text(_chargeTypeLabel(c))),
                      ],
                      onChanged: (v) {
                        setDialogState(() {
                          chargeType = v ?? 'TUITION';
                          if (chargeType == 'TRANSPORT') {
                            requiresTransport = true;
                            if (studentType.isEmpty) studentType = 'DAY_SCHOLAR';
                          } else if (chargeType == 'BOARDING' && studentType.isEmpty) {
                            studentType = 'BOARDING';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: studentType,
                      decoration: const InputDecoration(labelText: 'Applies To (Boarding vs Day)'),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('All Students (Boarding & Day)')),
                        DropdownMenuItem(value: 'BOARDING', child: Text('Boarding Students Only')),
                        DropdownMenuItem(value: 'DAY_SCHOLAR', child: Text('Day Scholars Only')),
                      ],
                      onChanged: (v) => setDialogState(() => studentType = v ?? ''),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Only students who use School Transport'),
                      subtitle: const Text('Check for transport bus plans so non-transport students are excluded'),
                      value: requiresTransport,
                      onChanged: (v) => setDialogState(() => requiresTransport = v),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: classCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Class (optional)',
                              hintText: 'Leave blank for all classes',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: termCtrl,
                            decoration: const InputDecoration(labelText: 'Term / Period Label'),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Total Amount (TZS)'),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: countCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Installments (1–12)'),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: firstDueCtrl,
                            decoration: const InputDecoration(labelText: '1st Due Date (YYYY-MM-DD)'),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: intervalCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Interval (days)'),
                            onChanged: (_) => setDialogState(() {}),
                          ),
                        ),
                      ],
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Installment Breakdown Preview', style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 6),
                      for (final row in preview)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${row['label']} — TZS ${(row['amount'] as double).toStringAsFixed(0)} · Due ${row['dueDate']}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
              FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty || (double.tryParse(amountCtrl.text.trim()) ?? 0) <= 0) {
                    return;
                  }
                  Navigator.pop(ctx, true);
                },
                child: Text(isEdit ? 'Save Plan' : 'Create Plan'),
              ),
            ],
          );
        },
      ),
    );

    if (saved != true) return;
    final payload = <String, dynamic>{
      'name': nameCtrl.text.trim(),
      'chargeType': chargeType,
      'studentType': studentType.isEmpty ? null : studentType,
      'requiresTransport': requiresTransport,
      'className': classCtrl.text.trim().isEmpty ? null : classCtrl.text.trim(),
      'termLabel': termCtrl.text.trim().isEmpty ? 'Term I' : termCtrl.text.trim(),
      'amountTzs': double.tryParse(amountCtrl.text.trim()) ?? 0,
      'installmentCount': (int.tryParse(countCtrl.text.trim()) ?? 1).clamp(1, 12),
      'firstDueDate': firstDueCtrl.text.trim(),
      'intervalDays': (int.tryParse(intervalCtrl.text.trim()) ?? 90).clamp(1, 365),
    };

    try {
      final repo = ref.read(financeRepositoryProvider);
      if (isEdit) {
        await repo.updateFeeStructure('${existing['id']}', payload);
      } else {
        await repo.createFeeStructure(payload);
      }
      ref.invalidate(feeStructuresProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text(isEdit ? 'Fee plan updated' : 'Fee plan created')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text('Failed to save fee plan: $e')));
    }
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.item,
    required this.canManage,
    required this.onEdit,
    required this.onToggleStatus,
  });

  final Map<String, dynamic> item;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String? ?? context.l10n.financeFeeStructure;
    final term = '${item['termLabel'] ?? item['term_label'] ?? '—'}';
    final amount = double.tryParse('${item['amountTzs'] ?? item['amount_tzs'] ?? 0}') ?? 0;
    final className = (item['className'] ?? item['class_name'])?.toString();
    final studentType = (item['studentType'] ?? item['student_type'])?.toString();
    final chargeType = '${item['chargeType'] ?? item['charge_type'] ?? 'TUITION'}'.toUpperCase();
    final reqTransport = item['requiresTransport'] == true || item['requires_transport'] == 1 || chargeType == 'TRANSPORT';
    final count = int.tryParse('${item['installmentCount'] ?? item['installment_count'] ?? 1}') ?? 1;
    final status = '${item['status'] ?? 'ACTIVE'}'.toUpperCase();
    final installments = (item['installments'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            chargeType == 'TRANSPORT'
                ? Icons.directions_bus_outlined
                : (studentType == 'BOARDING' ? Icons.bed_outlined : Icons.payments_outlined),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
            '$term · TZS ${amount.toStringAsFixed(0)} · '
            '$count ${count == 1 ? 'installment' : 'installments'}'
            '${className != null && className.isNotEmpty ? ' · $className' : ' · All classes'}',
          ),
          trailing: canManage
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Edit plan & installments',
                      onPressed: onEdit,
                    ),
                    IconButton(
                      icon: Icon(status == 'ACTIVE' ? Icons.pause_circle_outline : Icons.play_circle_outline),
                      tooltip: status == 'ACTIVE' ? 'Deactivate plan' : 'Reactivate plan',
                      onPressed: onToggleStatus,
                    ),
                  ],
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 40, bottom: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Chip(
                label: Text(_FinanceCategoriesPageState._chargeTypeLabel(chargeType)),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Text(_FinanceCategoriesPageState._studentTypeLabel(studentType)),
                visualDensity: VisualDensity.compact,
              ),
              if (reqTransport)
                const Chip(
                  label: Text('Transport Users'),
                  visualDensity: VisualDensity.compact,
                ),
              Chip(
                label: Text(status),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        if (installments.length > 1)
          Padding(
            padding: const EdgeInsets.only(left: 40, bottom: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final inst in installments)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      '${inst['label'] ?? 'Inst'}: TZS ${(double.tryParse('${inst['amount'] ?? 0}') ?? 0).toStringAsFixed(0)} (${inst['dueDate'] ?? '—'})',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
