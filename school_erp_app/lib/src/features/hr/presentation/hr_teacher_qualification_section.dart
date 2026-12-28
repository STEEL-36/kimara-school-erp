import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/domain/teaching_school_level.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// HR teacher qualification management — reuses employee profile APIs.
class HrTeacherQualificationSection extends ConsumerStatefulWidget {
  const HrTeacherQualificationSection({
    super.key,
    required this.employeeId,
    this.canEdit = true,
    this.defaultSubjectLevel,
  });
  final String employeeId;
  final bool canEdit;
  final String? defaultSubjectLevel;

  @override
  ConsumerState<HrTeacherQualificationSection> createState() => _HrTeacherQualificationSectionState();
}

class _HrTeacherQualificationSectionState extends ConsumerState<HrTeacherQualificationSection> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _data = await ref.read(hrRepositoryProvider).getTeacherQualifications(widget.employeeId);
    } catch (_) {
      _data = null;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return ErpSectionCard(title: context.l10n.hrfTeacherQualificationsTitle, child: const LinearProgressIndicator());
    final profile = Map<String, dynamic>.from(_data?['teacherQualification'] as Map? ?? {});
    final subjects = (_data?['subjectQualifications'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    return ErpSectionCard(
      title: context.l10n.hrfTeacherQualificationsTitle,
      subtitle: context.l10n.hrqSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (profile.isNotEmpty) ...[
            _row(context.l10n.hrqQualification, profile['qualification']),
            _row(context.l10n.hrdCertTypeDegree, profile['degree']),
            _row(context.l10n.hrqMajorSubject, profile['majorSubject']),
            _row(context.l10n.hrqLicense, profile['teachingLicenseNumber']),
            _row(context.l10n.hrqExperience, context.l10n.hrqYears('${profile['experienceYears'] ?? 0}')),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(context.l10n.hrqQualifiedSubjects, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          if (subjects.isEmpty) Text(context.l10n.hrqNoQualifiedSubjects),
          ...subjects.map(
            (s) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(s['subjectName']?.toString() ?? ''),
              subtitle: Text(TeachingSchoolLevel.labelFor(s['level']?.toString())),
              trailing: widget.canEdit
                  ? IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () async {
                        await ref.read(hrRepositoryProvider).removeTeacherSubjectQualification(
                              widget.employeeId,
                              s['id']?.toString() ?? '',
                            );
                        await _load();
                      },
                    )
                  : null,
            ),
          ),
          if (widget.canEdit) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _addSubject(context),
              icon: const Icon(Icons.add, size: 18),
              label: Text(context.l10n.hrqAddQualifiedSubject),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, Object? value) {
    final t = value?.toString();
    if (t == null || t.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text('$label: $t'),
    );
  }

  Future<void> _addSubject(BuildContext context) async {
    final nameCtrl = TextEditingController();
    var level = widget.defaultSubjectLevel ?? TeachingSchoolLevel.secondary.code;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.hrqAddQualifiedSubject),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: context.l10n.hrqSubjectName),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: level,
                decoration: InputDecoration(labelText: context.l10n.hrfSchoolLevelLabel),
                items: teachingSchoolLevelCodes
                    .map((l) => DropdownMenuItem(value: l.code, child: Text(l.label)))
                    .toList(),
                onChanged: (v) => setLocal(() => level = v ?? level),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.hrqAdd)),
          ],
        ),
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty) {
      nameCtrl.dispose();
      return;
    }
    try {
      await ref.read(hrRepositoryProvider).addTeacherSubjectQualification(widget.employeeId, {
        'subjectName': nameCtrl.text.trim(),
        'subjectId': 'sub-${nameCtrl.text.trim().toLowerCase().replaceAll(' ', '-')}',
        'level': level,
      });
      await _load();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failedWithError('$e'))),
        );
      }
    }
    nameCtrl.dispose();
  }
}
