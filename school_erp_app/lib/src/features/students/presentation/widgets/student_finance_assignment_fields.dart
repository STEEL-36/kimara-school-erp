import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Accounts department: assign tuition installments and term/one-time charges.
class StudentFinanceAssignmentFields extends ConsumerStatefulWidget {
  const StudentFinanceAssignmentFields({
    super.key,
    required this.student,
    required this.onChargesChanged,
    this.onControlNumberChanged,
  });

  final StudentDetail student;
  final ValueChanged<List<Map<String, dynamic>>> onChargesChanged;
  final ValueChanged<String>? onControlNumberChanged;

  @override
  ConsumerState<StudentFinanceAssignmentFields> createState() => _StudentFinanceAssignmentFieldsState();
}

class _StudentFinanceAssignmentFieldsState extends ConsumerState<StudentFinanceAssignmentFields> {
  final _charges = <_FeeChargeDraft>[];
  late final TextEditingController _controlNoCtrl;

  @override
  void initState() {
    super.initState();
    _controlNoCtrl = TextEditingController(text: widget.student.bankControlNumber ?? '');
    _charges.add(_FeeChargeDraft.installment());
    _emit();
  }

  @override
  void dispose() {
    _controlNoCtrl.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChargesChanged(_charges.map((c) => c.toJson()).where((c) => c.isNotEmpty).toList());
  }

  static String _normStudentType(String raw) {
    final upper = raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]+'), '_');
    return switch (upper) {
      'DAY' || 'DAY_SCHOLAR' || 'DAYSCHOLAR' => 'DAY_SCHOLAR',
      'BOARDING' || 'BOARDER' => 'BOARDING',
      'ALL' || 'ANY' || '' => '',
      _ => upper,
    };
  }

  bool _matchesStudentStructure(Map<String, dynamic> s) {
    final status = '${s['status'] ?? 'ACTIVE'}'.trim().toUpperCase();
    if (status != 'ACTIVE') return false;
    final sClass = '${s['className'] ?? s['class_name'] ?? ''}'.trim().toLowerCase();
    if (sClass.isNotEmpty && sClass != widget.student.className.trim().toLowerCase()) {
      return false;
    }
    final sType = _normStudentType('${s['studentType'] ?? s['student_type'] ?? ''}');
    final studentNorm = _normStudentType(widget.student.studentType);
    if (sType.isNotEmpty && sType != studentNorm) {
      return false;
    }
    final chargeType = '${s['chargeType'] ?? s['charge_type'] ?? 'TUITION'}'.trim().toUpperCase();
    final reqTransport = s['requiresTransport'] == true || s['requires_transport'] == 1 || chargeType == 'TRANSPORT';
    if (reqTransport && !widget.student.transportRequired) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final structuresAsync = ref.watch(feeStructuresProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StudentInfoCard(student: widget.student),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: _controlNoCtrl,
          decoration: const InputDecoration(
            labelText: 'Permanent Bank Control Number (Optional)',
            hintText: 'Bank-issued control number for fee installments',
            prefixIcon: Icon(Icons.confirmation_number_outlined),
          ),
          onChanged: (v) => widget.onControlNumberChanged?.call(v),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(context.l10n.sfafAssignFees, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.sfafAssignFeesHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        structuresAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, __) => const SizedBox.shrink(),
          data: (structures) {
            final matching = structures.where(_matchesStudentStructure).toList();
            final visible = matching.isNotEmpty
                ? matching
                : structures.where((s) => '${s['status'] ?? 'ACTIVE'}'.toUpperCase() == 'ACTIVE').toList();
            if (visible.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (matching.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FilledButton.tonalIcon(
                      onPressed: () => _applyAllMatching(matching),
                      icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                      label: Text('Load All Matching Plans (${matching.length})'),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in visible)
                      ActionChip(
                        label: Text(
                          '${s['name'] ?? context.l10n.sfafFeeFallback} · TZS ${s['amount_tzs'] ?? s['amountTzs'] ?? 0} (${s['installmentCount'] ?? s['installment_count'] ?? 1} inst)',
                        ),
                        onPressed: () => _applyStructure(s),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < _charges.length; i++) ...[
          _ChargeEditor(
            key: ValueKey('charge-editor-${_charges[i].draftKey}'),
            charge: _charges[i],
            onChanged: () {
              setState(_emit);
            },
            onRemove: _charges.length > 1
                ? () {
                    setState(() {
                      _charges.removeAt(i);
                      _emit();
                    });
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        OutlinedButton.icon(
          onPressed: () {
            setState(() {
              _charges.add(_FeeChargeDraft.oneTime());
              _emit();
            });
          },
          icon: const Icon(Icons.add),
          label: Text(context.l10n.sfafAddAnotherCharge),
        ),
      ],
    );
  }

  _FeeChargeDraft _draftFromStructure(Map<String, dynamic> structure) {
    final amount = double.tryParse('${structure['amount_tzs'] ?? structure['amountTzs'] ?? 0}') ?? 0;
    final instCount = (int.tryParse('${structure['installmentCount'] ?? structure['installment_count'] ?? 1}') ?? 1)
        .clamp(1, 12);
    final rawInstallments = (structure['installments'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map(
          (m) => _InstallmentDraft(
            label: '${m['label'] ?? 'Installment'}',
            amount: double.tryParse('${m['amount'] ?? m['amountTzs'] ?? 0}') ?? 0,
            dueDate: '${m['dueDate'] ?? DateTime.now().add(const Duration(days: 15)).toIso8601String().substring(0, 10)}',
          ),
        )
        .where((i) => i.amount > 0)
        .toList();

    final count = rawInstallments.isNotEmpty ? rawInstallments.length : instCount;
    final draft = _FeeChargeDraft.installment(
      label: structure['name'] as String? ?? context.l10n.sfafTuition,
      total: amount,
      installmentCount: count,
      feeStructureId: structure['id'] as String?,
      termLabel: structure['term_label'] as String? ?? structure['termLabel'] as String?,
      feeCategory: '${structure['chargeType'] ?? structure['charge_type'] ?? 'TUITION'}'.toUpperCase(),
      chargeTypeOverride: count > 1 ? 'INSTALLMENT' : 'TERM',
    );
    if (rawInstallments.isNotEmpty) {
      draft.installments
        ..clear()
        ..addAll(rawInstallments);
    }
    return draft;
  }

  void _applyAllMatching(List<Map<String, dynamic>> matching) {
    setState(() {
      _charges.clear();
      for (final s in matching) {
        final amount = double.tryParse('${s['amount_tzs'] ?? s['amountTzs'] ?? 0}') ?? 0;
        if (amount <= 0) continue;
        _charges.add(_draftFromStructure(s));
      }
      if (_charges.isEmpty) {
        _charges.add(_FeeChargeDraft.installment());
      }
      _emit();
    });
  }

  void _applyStructure(Map<String, dynamic> structure) {
    final amount = double.tryParse('${structure['amount_tzs'] ?? structure['amountTzs'] ?? 0}') ?? 0;
    if (amount <= 0) return;
    setState(() {
      final draft = _draftFromStructure(structure);
      _charges
        ..clear()
        ..add(draft);
      _emit();
    });
  }
}

class _StudentInfoCard extends StatelessWidget {
  const _StudentInfoCard({required this.student});
  final StudentDetail student;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(student.fullName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _info(context, context.l10n.sfafAdmission, student.admissionNo),
            _info(context, context.l10n.sfafClassStream, '${student.className} ${student.streamName}'),
            _info(context, context.l10n.typeLabel, AdmissionOptions.studentTypeLabels[student.studentType] ?? student.studentType),
            _info(context, context.l10n.sfafAcademicYear, student.academicYear.isEmpty ? '—' : student.academicYear),
            if (student.transportRequired) ...[
              _info(context, context.l10n.sfafTransport, student.assignedTransportRoute ?? student.route ?? context.l10n.sfafRequired),
              if (student.assignedTransportPickupPoint != null || student.pickupPoint != null)
                _info(context, context.l10n.admitPickupPoint, student.assignedTransportPickupPoint ?? student.pickupPoint ?? '—'),
            ],
            if (student.studentType == 'BOARDING') ...[
              _info(context, context.l10n.spaDormitoryRequired, student.assignedDormitory ?? '—'),
              _info(context, context.l10n.sfafRoomBed, '${student.assignedRoom ?? '—'} / ${student.assignedBed ?? '—'}'),
            ],
            if (student.guardianPhone != null && student.guardianPhone!.isNotEmpty)
              _info(context, context.l10n.sfafGuardianPhone, student.guardianPhone!),
            if (student.fatherPhone != null && student.fatherPhone!.isNotEmpty)
              _info(context, context.l10n.sfafFatherPhone, student.fatherPhone!),
          ],
        ),
      ),
    );
  }

  Widget _info(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
            Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      );
}

class _ChargeEditor extends StatelessWidget {
  const _ChargeEditor({super.key, required this.charge, required this.onChanged, this.onRemove});
  final _FeeChargeDraft charge;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: charge.label,
                    decoration: InputDecoration(labelText: context.l10n.sfafChargeNameRequired, isDense: true),
                    onChanged: (v) {
                      charge.label = v;
                      onChanged();
                    },
                  ),
                ),
                if (onRemove != null)
                  IconButton(onPressed: onRemove, icon: const Icon(Icons.close), tooltip: context.l10n.hreRemove),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: charge.chargeType,
              decoration: InputDecoration(labelText: context.l10n.sfafPaymentType, isDense: true),
              items: [
                DropdownMenuItem(value: 'INSTALLMENT', child: Text(context.l10n.sfafInstallmentsTuition)),
                DropdownMenuItem(value: 'TERM', child: Text(context.l10n.sfafTermCharge)),
                DropdownMenuItem(value: 'ONE_TIME', child: Text(context.l10n.sfafOneTimeCharge)),
              ],
              onChanged: (v) {
                charge.chargeType = v ?? charge.chargeType;
                onChanged();
              },
            ),
            if (charge.chargeType == 'INSTALLMENT') ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: charge.totalAmount > 0 ? charge.totalAmount.toStringAsFixed(0) : '',
                      decoration: InputDecoration(labelText: context.l10n.sfafTotalAmountRequired, isDense: true),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        charge.totalAmount = double.tryParse(v) ?? 0;
                        charge.rebuildInstallments();
                        onChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: '${charge.installmentCount}',
                      decoration: InputDecoration(labelText: context.l10n.sfafInstallmentsRequired, isDense: true),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        charge.installmentCount = int.tryParse(v) ?? charge.installmentCount;
                        charge.rebuildInstallments();
                        onChanged();
                      },
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: charge.totalAmount > 0 ? charge.totalAmount.toStringAsFixed(0) : '',
                      decoration: InputDecoration(labelText: context.l10n.sfafAmountRequired, isDense: true),
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        charge.totalAmount = double.tryParse(v) ?? 0;
                        charge.rebuildInstallments();
                        onChanged();
                      },
                    ),
                  ),
                  if (charge.chargeType == 'TERM') ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        initialValue: charge.termLabel,
                        decoration: InputDecoration(labelText: context.l10n.sfafTermRequired, isDense: true),
                        onChanged: (v) {
                          charge.termLabel = v;
                          onChanged();
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (charge.installments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(context.l10n.sfafSchedule, style: Theme.of(context).textTheme.labelLarge),
              for (var i = 0; i < charge.installments.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    context.l10n.sfafInstallmentLine(
                      charge.installments[i].label,
                      charge.installments[i].amount.toStringAsFixed(0),
                      charge.installments[i].dueDate,
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeeChargeDraft {
  static int _nextDraftId = 0;

  _FeeChargeDraft({
    required this.chargeType,
    required this.label,
    required this.totalAmount,
    required this.installmentCount,
    this.termLabel,
    this.feeStructureId,
    this.feeCategory,
  }) : draftKey = ++_nextDraftId;

  final int draftKey;
  String chargeType;
  String label;
  double totalAmount;
  int installmentCount;
  String? termLabel;
  String? feeStructureId;
  String? feeCategory;
  List<_InstallmentDraft> installments = [];

  factory _FeeChargeDraft.installment({
    String label = 'Tuition',
    double total = 0,
    int installmentCount = 3,
    String? feeStructureId,
    String? termLabel,
    String? feeCategory,
    String chargeTypeOverride = 'INSTALLMENT',
  }) {
    final draft = _FeeChargeDraft(
      chargeType: chargeTypeOverride,
      label: label,
      totalAmount: total,
      installmentCount: installmentCount,
      feeStructureId: feeStructureId,
      termLabel: termLabel,
      feeCategory: feeCategory,
    );
    draft.rebuildInstallments();
    return draft;
  }

  factory _FeeChargeDraft.oneTime({String label = 'Admission fee', double amount = 0}) {
    final draft = _FeeChargeDraft(
      chargeType: 'ONE_TIME',
      label: label,
      totalAmount: amount,
      installmentCount: 1,
    );
    draft.rebuildInstallments();
    return draft;
  }

  void rebuildInstallments() {
    installments.clear();
    if (totalAmount <= 0) return;
    final count = chargeType == 'INSTALLMENT' ? installmentCount.clamp(1, 12) : 1;
    final per = totalAmount / count;
    final now = DateTime.now();
    for (var i = 0; i < count; i++) {
      final due = DateTime(now.year, now.month + (i * 3), 15);
      installments.add(_InstallmentDraft(
        label: chargeType == 'INSTALLMENT'
            ? 'Installment ${i + 1}'
            : chargeType == 'TERM'
                ? termLabel ?? label
                : label,
        amount: i == count - 1 ? totalAmount - per * (count - 1) : per,
        dueDate: due.toIso8601String().substring(0, 10),
      ));
    }
  }

  Map<String, dynamic> toJson() {
    if (label.trim().isEmpty || totalAmount <= 0 || installments.isEmpty) return {};
    return {
      if (feeStructureId != null) 'id': feeStructureId,
      'label': label.trim(),
      'chargeType': chargeType,
      if (feeCategory != null) 'feeCategory': feeCategory,
      if (termLabel != null && termLabel!.isNotEmpty) 'termLabel': termLabel,
      if (feeStructureId != null) 'feeStructureId': feeStructureId,
      'totalAmount': totalAmount,
      'installments': installments
          .map((i) => {'label': i.label, 'amount': i.amount, 'dueDate': i.dueDate})
          .toList(),
    };
  }
}

class _InstallmentDraft {
  _InstallmentDraft({required this.label, required this.amount, required this.dueDate});
  final String label;
  final double amount;
  final String dueDate;
}
