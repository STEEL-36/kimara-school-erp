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
            final matching = structures.where((s) {
              final sClass = '${s['className'] ?? s['class_name'] ?? ''}'.trim().toLowerCase();
              final sType = '${s['studentType'] ?? s['student_type'] ?? ''}'.trim().toUpperCase();
              if (sClass.isNotEmpty && sClass != widget.student.className.trim().toLowerCase()) {
                return false;
              }
              if (sType.isNotEmpty && sType != widget.student.studentType.trim().toUpperCase()) {
                return false;
              }
              return true;
            }).toList();
            final visible = matching.isNotEmpty ? matching : structures;
            if (visible.isEmpty) return const SizedBox.shrink();
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in visible)
                  ActionChip(
                    label: Text(
                      context.l10n.sfafStructureChip(
                        '${s['name'] ?? context.l10n.sfafFeeFallback}',
                        '${s['amount_tzs'] ?? s['amountTzs'] ?? ''}',
                      ),
                    ),
                    onPressed: () => _applyStructure(s),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < _charges.length; i++) ...[
          _ChargeEditor(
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

  void _applyStructure(Map<String, dynamic> structure) {
    final amount = double.tryParse('${structure['amount_tzs'] ?? structure['amountTzs'] ?? 0}') ?? 0;
    if (amount <= 0) return;
    setState(() {
      final draft = _FeeChargeDraft.installment(
        label: structure['name'] as String? ?? context.l10n.sfafTuition,
        total: amount,
        feeStructureId: structure['id'] as String?,
        termLabel: structure['term_label'] as String? ?? structure['termLabel'] as String?,
      );
      _charges
        ..clear()
        ..add(draft);
      if (widget.student.transportRequired) {
        _charges.add(
          _FeeChargeDraft.term(
            label: context.l10n.sfafTransportFee,
            amount: amount * 0.08,
            term: context.l10n.sfafTerm1,
          ),
        );
      }
      if (widget.student.studentType == 'BOARDING') {
        _charges.add(
          _FeeChargeDraft.term(
            label: context.l10n.sfafBoardingFee,
            amount: amount * 0.15,
            term: context.l10n.sfafTerm1,
          ),
        );
      }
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
  const _ChargeEditor({required this.charge, required this.onChanged, this.onRemove});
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
  _FeeChargeDraft({
    required this.chargeType,
    required this.label,
    required this.totalAmount,
    required this.installmentCount,
    this.termLabel,
    this.feeStructureId,
  });

  String chargeType;
  String label;
  double totalAmount;
  int installmentCount;
  String? termLabel;
  String? feeStructureId;
  List<_InstallmentDraft> installments = [];

  factory _FeeChargeDraft.installment({
    String label = 'Tuition',
    double total = 0,
    String? feeStructureId,
    String? termLabel,
  }) {
    final draft = _FeeChargeDraft(
      chargeType: 'INSTALLMENT',
      label: label,
      totalAmount: total,
      installmentCount: 3,
      feeStructureId: feeStructureId,
      termLabel: termLabel,
    );
    draft.rebuildInstallments();
    return draft;
  }

  factory _FeeChargeDraft.term({required String label, required double amount, required String term}) {
    final draft = _FeeChargeDraft(
      chargeType: 'TERM',
      label: label,
      totalAmount: amount,
      installmentCount: 1,
      termLabel: term,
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
      'label': label.trim(),
      'chargeType': chargeType,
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
