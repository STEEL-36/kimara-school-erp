import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/grading_scheme.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class GradingSchemesPage extends ConsumerWidget {
  const GradingSchemesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schemesAsync = ref.watch(gradingSchemesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.gradingSchemesTitle,
      subtitle: context.l10n.gradingSchemesSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _openSchemeDialog(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.gradingSchemesNewScheme),
        ),
      ],
      child: schemesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.gradingSchemesLoadFailed,
          error: e,
          icon: Icons.error_outline,
          action: FilledButton(onPressed: () => ref.invalidate(gradingSchemesProvider), child: Text(context.l10n.retry)),
        ),
        data: (schemes) => ListView.separated(
          itemCount: schemes.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
          itemBuilder: (context, index) => _SchemeCard(scheme: schemes[index]),
        ),
      ),
    );
  }

  Future<void> _openSchemeDialog(BuildContext context, WidgetRef ref, {GradingScheme? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _SchemeFormDialog(existing: existing),
    );
    if (saved == true) ref.invalidate(gradingSchemesProvider);
  }
}

class _SchemeCard extends ConsumerWidget {
  const _SchemeCard({required this.scheme});
  final GradingScheme scheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErpSectionCard(
      title: scheme.name,
      subtitle: [
        GradingSchemeType.labels[scheme.schemeType] ?? scheme.schemeType,
        if (scheme.applicableClass != null) context.l10n.gradingSchemesClassLabel('${scheme.applicableClass}'),
      ].join(' · '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 36,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 44,
              columns: [
                DataColumn(label: Text(context.l10n.gradingSchemesScore)),
                DataColumn(label: Text(context.l10n.resultProcessingGrade)),
                DataColumn(label: Text(context.l10n.gradingSchemesRemark)),
              ],
              rows: [
                for (final band in scheme.bands)
                  DataRow(cells: [
                    DataCell(Text('${band.minScore}–${band.maxScore}')),
                    DataCell(Text(band.grade, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(band.remark)),
                  ]),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => _SchemeFormDialog(existing: scheme),
              ).then((saved) {
                if (saved == true) ref.invalidate(gradingSchemesProvider);
              }),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(context.l10n.gradingSchemesEdit),
            ),
          ),
        ],
      ),
    );
  }
}

class _SchemeFormDialog extends ConsumerStatefulWidget {
  const _SchemeFormDialog({this.existing});
  final GradingScheme? existing;

  @override
  ConsumerState<_SchemeFormDialog> createState() => _SchemeFormDialogState();
}

class _SchemeFormDialogState extends ConsumerState<_SchemeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  String? _applicableClass;
  late String _schemeType;
  late List<GradingBand> _bands;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameCtrl = TextEditingController(text: existing?.name ?? '');
    _applicableClass = existing?.applicableClass;
    _schemeType = existing?.schemeType ?? GradingSchemeType.general;
    _bands = existing?.bands.toList() ??
        const [
          GradingBand(minScore: 75, maxScore: 100, grade: 'A', remark: 'Excellent'),
          GradingBand(minScore: 65, maxScore: 74, grade: 'B', remark: 'Very Good'),
          GradingBand(minScore: 50, maxScore: 64, grade: 'C', remark: 'Good'),
          GradingBand(minScore: 30, maxScore: 49, grade: 'D', remark: 'Average'),
          GradingBand(minScore: 0, maxScore: 29, grade: 'F', remark: 'Fail'),
        ];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? context.l10n.gradingSchemesCreateTitle : context.l10n.gradingSchemesEditTitle),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: context.l10n.gradingSchemesSchemeName),
                  validator: (v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: _schemeType,
                  decoration: InputDecoration(labelText: context.l10n.gradingSchemesSchemeType),
                  items: GradingSchemeType.labels.entries
                      .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _schemeType = v ?? GradingSchemeType.general),
                ),
                if (_schemeType == GradingSchemeType.classSpecific)
                  AcademicClassDropdown(
                    value: _applicableClass,
                    label: context.l10n.gradingSchemesApplicableClass,
                    onChanged: (v) => setState(() => _applicableClass = v),
                    validator: (v) => v == null || v.isEmpty ? context.l10n.requiredField : null,
                  ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(context.l10n.gradingSchemesGradeBands, style: Theme.of(context).textTheme.titleSmall),
                ),
                for (var i = 0; i < _bands.length; i++) _BandEditor(
                  band: _bands[i],
                  onChanged: (band) => setState(() => _bands[i] = band),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: _saving ? null : _save, child: Text(context.l10n.save)),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final body = {
      'name': _nameCtrl.text.trim(),
      'schemeType': _schemeType,
      'applicableClass': _schemeType == GradingSchemeType.classSpecific ? _applicableClass?.trim() : null,
      'bands': _bands.map((b) => b.toJson()).toList(),
    };
    try {
      final repo = ref.read(academicStructureRepositoryProvider);
      if (widget.existing == null) {
        await repo.createGradingScheme(body: body, roleHeader: role);
      } else {
        await repo.updateGradingScheme(id: widget.existing!.id, body: body, roleHeader: role);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _BandEditor extends StatelessWidget {
  const _BandEditor({required this.band, required this.onChanged});
  final GradingBand band;
  final ValueChanged<GradingBand> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: TextFormField(
              initialValue: '${band.minScore}',
              decoration: InputDecoration(labelText: context.l10n.gradingSchemesMin, isDense: true),
              keyboardType: TextInputType.number,
              onChanged: (v) => onChanged(GradingBand(
                minScore: int.tryParse(v) ?? band.minScore,
                maxScore: band.maxScore,
                grade: band.grade,
                remark: band.remark,
              )),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            child: TextFormField(
              initialValue: '${band.maxScore}',
              decoration: InputDecoration(labelText: context.l10n.gradingSchemesMax, isDense: true),
              keyboardType: TextInputType.number,
              onChanged: (v) => onChanged(GradingBand(
                minScore: band.minScore,
                maxScore: int.tryParse(v) ?? band.maxScore,
                grade: band.grade,
                remark: band.remark,
              )),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 44,
            child: TextFormField(
              initialValue: band.grade,
              decoration: InputDecoration(labelText: context.l10n.gradingSchemesGr, isDense: true),
              onChanged: (v) => onChanged(GradingBand(
                minScore: band.minScore,
                maxScore: band.maxScore,
                grade: v,
                remark: band.remark,
              )),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: band.remark,
              decoration: InputDecoration(labelText: context.l10n.gradingSchemesRemark, isDense: true),
              onChanged: (v) => onChanged(GradingBand(
                minScore: band.minScore,
                maxScore: band.maxScore,
                grade: band.grade,
                remark: v,
              )),
            ),
          ),
        ],
      ),
    );
  }
}
