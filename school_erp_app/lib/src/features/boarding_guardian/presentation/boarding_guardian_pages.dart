import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/boarding_guardian/data/boarding_guardian_repository.dart';
import 'package:school_erp_app/src/features/boarding_guardian/providers/boarding_guardian_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

String _welfareTypeLabel(BuildContext context, String? type) => switch (type) {
  'COMPLAINT' => context.l10n.brdComplaint,
  'HOMESICKNESS' => context.l10n.brdHomesickness,
  'BULLYING' => context.l10n.brdBullying,
  'COUNSELING_REFERRAL' => context.l10n.brdCounselingReferral,
  _ => type ?? '',
};

String _healthActionLabel(BuildContext context, String? action) => switch (action) {
  'Rest in Hostel' => context.l10n.brdRestInHostel,
  'Sent to Sick Bay' => context.l10n.brdSentToSickBay,
  'Sent to Hospital' => context.l10n.brdSentToHospital,
  _ => action ?? '',
};

String _escalationLabel(BuildContext context, String? escalation) => switch (escalation) {
  'NONE' => context.l10n.brdEscalationNone,
  'NURSE' => context.l10n.brdEscalationNurse,
  'HEAD_BOARDING' => context.l10n.brdEscalationHeadBoarding,
  'ADMIN' => context.l10n.brdAdministration,
  _ => escalation ?? '',
};

String _incidentTypeLabel(BuildContext context, String? type) => switch (type) {
  'LATE_RETURN' => context.l10n.brdLateReturn,
  'NOISE' => context.l10n.brdNoiseViolation,
  'FIGHTING' => context.l10n.brdFighting,
  'RULE_VIOLATION' => context.l10n.brdRuleViolation,
  _ => type ?? '',
};

String _disciplineActionLabel(BuildContext context, String? action) => switch (action) {
  'Verbal warning' => context.l10n.brdVerbalWarning,
  'Written warning recommendation' => context.l10n.brdWrittenWarningRec,
  'Referral to Head Matron/Patron' => context.l10n.brdReferHeadMatron,
  _ => action ?? '',
};

String _maintenanceIssueLabel(BuildContext context, String? issue) => switch (issue) {
  'PLUMBING' => context.l10n.brdIssuePlumbing,
  'ELECTRICAL' => context.l10n.brdIssueElectrical,
  'FURNITURE' => context.l10n.brdIssueFurniture,
  'SECURITY' => context.l10n.brdIssueSecurity,
  _ => issue ?? '',
};

class BoardingGuardianStudentsPage extends ConsumerWidget {
  const BoardingGuardianStudentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(boardingGuardianStudentsProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModStudentsTitle,
      subtitle: context.l10n.bgStudentsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.brdCouldNotLoadStudents, error: e, icon: Icons.groups_outlined),
        data: (items) => ErpSectionCard(
          title: context.l10n.brdCountStudents(items.length),
          child: Column(
            children: items
                .map(
                  (s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s['fullName'] as String? ?? ''),
                    subtitle: Text(
                      context.l10n.brdGuardianStudentDetail(
                        '${s['admissionNumber'] ?? ''}',
                        '${s['classLabel'] ?? ''}',
                        '${s['roomNumber'] ?? ''}',
                        '${s['bedNumber'] ?? ''}',
                        '${s['parentContact'] ?? ''}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class BoardingGuardianAttendancePage extends ConsumerStatefulWidget {
  const BoardingGuardianAttendancePage({super.key});
  @override
  ConsumerState<BoardingGuardianAttendancePage> createState() => _BoardingGuardianAttendancePageState();
}

class _BoardingGuardianAttendancePageState extends ConsumerState<BoardingGuardianAttendancePage> {
  var _session = 'MORNING';
  final _marks = <String, String>{};
  bool _saving = false;

  List<RollCallStatusOption> _statusOptions(BuildContext context) => [
        RollCallStatusOption(code: 'PRESENT', label: context.l10n.brdPresent),
        RollCallStatusOption(code: 'ABSENT', label: context.l10n.brdAbsent),
        RollCallStatusOption(code: 'SICK', label: context.l10n.brdSick),
        RollCallStatusOption(code: 'LEAVE', label: context.l10n.brdLeave),
        RollCallStatusOption(code: 'MISSING', label: context.l10n.brdMissing),
      ];

  List<RollCallStudent> _toRollCallStudents(List<Map<String, dynamic>> raw) => [
        for (final s in raw)
          RollCallStudent(
            id: s['studentId'] as String? ?? '',
            fullName: s['fullName'] as String? ?? '',
            admissionNo: s['admissionNumber'] as String? ?? s['studentId'] as String? ?? '',
            gender: s['gender'] as String?,
          ),
      ];

  void _mergeSavedMarks(List<Map<String, dynamic>> saved) {
    for (final row in saved) {
      final id = row['studentId'] as String?;
      final status = row['status'] as String?;
      if (id != null && status != null) _marks[id] = status;
    }
  }

  Future<void> _submit(List<RollCallStudent> students) async {
    if (students.isEmpty) return;
    setState(() => _saving = true);
    try {
      final entries = [
        for (final s in students)
          {
            'studentId': s.id,
            'studentName': s.fullName,
            'status': _marks[s.id] ?? 'PRESENT',
          },
      ];
      final result = await ref.read(boardingGuardianRepositoryProvider).recordAttendanceBatch({
        'session': _session,
        'entries': entries,
      });
      ref.invalidate(boardingGuardianAttendanceProvider);
      ref.invalidate(boardingGuardianDashboardProvider);
      if (mounted) {
        final missing = result['missingAlerts'] as int? ?? 0;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missing > 0
                  ? context.l10n.bgMissingAlertSent
                  : context.l10n.rollCallSavedCount(students.length),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(boardingGuardianStudentsProvider);
    final savedAsync = ref.watch(boardingGuardianAttendanceProvider);

    return ErpPageScaffold(
      title: context.l10n.bgModAttendanceTitle,
      subtitle: context.l10n.bgModAttendanceSubtitle,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: _saving
              ? null
              : () => studentsAsync.whenData((students) => _submit(_toRollCallStudents(students))),
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.fact_check_outlined, size: 18),
          label: Text(context.l10n.rollCallSubmitRegister),
        ),
      ],
      child: studentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 12),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.brdCouldNotLoadRecords,
          error: e,
          icon: Icons.groups_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(boardingGuardianStudentsProvider), child: Text(context.l10n.retry)),
        ),
        data: (rawStudents) {
          final students = _toRollCallStudents(rawStudents);
          if (students.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.bgModStudentsTitle,
              message: context.l10n.rollCallNoStudentsAssigned,
              icon: Icons.hotel_outlined,
            );
          }
          savedAsync.whenData(_mergeSavedMarks);
          for (final s in students) {
            _marks.putIfAbsent(s.id, () => 'PRESENT');
          }
          final statusOptions = _statusOptions(context);
          return RollCallRegisterTable(
            students: students,
            marks: _marks,
            statusOptions: statusOptions,
            onMarkChanged: (id, code) => setState(() => _marks[id] = code),
            toolbar: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _session,
                    decoration: InputDecoration(
                      labelText: context.l10n.brdSession,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      DropdownMenuItem(value: 'MORNING', child: Text(context.l10n.brdMorning)),
                      DropdownMenuItem(value: 'EVENING', child: Text(context.l10n.brdEvening)),
                      DropdownMenuItem(value: 'NIGHT', child: Text(context.l10n.brdNight)),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _session = v;
                        _marks.clear();
                      });
                      ref.invalidate(boardingGuardianAttendanceProvider);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: () => setState(() {
                    for (final s in students) {
                      _marks[s.id] = 'PRESENT';
                    }
                  }),
                  child: Text(context.l10n.rollCallMarkAllPresent),
                ),
              ],
            ),
            summaryBuilder: (ctx, visible) {
              int count(String code) => visible.where((s) => (_marks[s.id] ?? 'PRESENT') == code).length;
              return [
                RollCallSummaryChip(label: ctx.l10n.brdPresent, count: count('PRESENT'), color: Colors.green.shade600),
                RollCallSummaryChip(label: ctx.l10n.brdAbsent, count: count('ABSENT'), color: Colors.red.shade600),
                RollCallSummaryChip(label: ctx.l10n.brdMissing, count: count('MISSING'), color: Colors.orange.shade800),
              ];
            },
          );
        },
      ),
    );
  }
}

class BoardingGuardianWelfarePage extends ConsumerStatefulWidget {
  const BoardingGuardianWelfarePage({super.key});
  @override
  ConsumerState<BoardingGuardianWelfarePage> createState() => _BoardingGuardianWelfarePageState();
}

class _BoardingGuardianWelfarePageState extends ConsumerState<BoardingGuardianWelfarePage> {
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();
  final _description = TextEditingController();
  var _type = 'COMPLAINT';

  @override
  void dispose() {
    _studentId.dispose();
    _studentName.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(boardingGuardianRepositoryProvider).saveWelfare({'studentId': _studentId.text.trim(), 'studentName': _studentName.text.trim(), 'noteType': _type, 'description': _description.text.trim()});
    ref.invalidate(boardingGuardianWelfareProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdWelfareNoteSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianWelfareProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModWelfareTitle,
      subtitle: context.l10n.bgWelfarePageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdNewNote, child: Column(children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: context.l10n.brdType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'COMPLAINT', child: Text(context.l10n.brdComplaint)),
              DropdownMenuItem(value: 'HOMESICKNESS', child: Text(context.l10n.brdHomesickness)),
              DropdownMenuItem(value: 'BULLYING', child: Text(context.l10n.brdBullying)),
              DropdownMenuItem(value: 'COUNSELING_REFERRAL', child: Text(context.l10n.brdCounselingReferral)),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'COMPLAINT'),
          ),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentId, decoration: InputDecoration(labelText: context.l10n.financeStudentId, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentName, decoration: InputDecoration(labelText: context.l10n.studentNameLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _description, decoration: InputDecoration(labelText: context.l10n.doDescription, border: const OutlineInputBorder()), maxLines: 3),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdNotesCount(items.length),
            child: Column(
              children: items
                  .map(
                    (w) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${w['studentName']} · ${_welfareTypeLabel(context, w['noteType'] as String?)}'),
                      subtitle: Text('${w['description']}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianHealthPage extends ConsumerStatefulWidget {
  const BoardingGuardianHealthPage({super.key});
  @override
  ConsumerState<BoardingGuardianHealthPage> createState() => _BoardingGuardianHealthPageState();
}

class _BoardingGuardianHealthPageState extends ConsumerState<BoardingGuardianHealthPage> {
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();
  final _symptoms = TextEditingController();
  var _action = 'Rest in Hostel';
  var _escalation = 'NONE';

  @override
  void dispose() {
    _studentId.dispose();
    _studentName.dispose();
    _symptoms.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(boardingGuardianRepositoryProvider).saveHealth({'studentId': _studentId.text.trim(), 'studentName': _studentName.text.trim(), 'symptoms': _symptoms.text.trim(), 'actionTaken': _action, 'escalation': _escalation});
    ref.invalidate(boardingGuardianHealthProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdHealthRecordSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianHealthProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModHealthTitle,
      subtitle: context.l10n.bgHealthPageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdNewRecord, child: Column(children: [
          TextField(controller: _studentId, decoration: InputDecoration(labelText: context.l10n.financeStudentId, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentName, decoration: InputDecoration(labelText: context.l10n.studentNameLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _symptoms, decoration: InputDecoration(labelText: context.l10n.brdSymptoms, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _action,
            decoration: InputDecoration(labelText: context.l10n.brdActionTaken, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'Rest in Hostel', child: Text(context.l10n.brdRestInHostel)),
              DropdownMenuItem(value: 'Sent to Sick Bay', child: Text(context.l10n.brdSentToSickBay)),
              DropdownMenuItem(value: 'Sent to Hospital', child: Text(context.l10n.brdSentToHospital)),
            ],
            onChanged: (v) => setState(() => _action = v ?? 'Rest in Hostel'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _escalation,
            decoration: InputDecoration(labelText: context.l10n.brdEscalation, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'NONE', child: Text(context.l10n.brdEscalationNone)),
              DropdownMenuItem(value: 'NURSE', child: Text(context.l10n.brdEscalationNurse)),
              DropdownMenuItem(value: 'HEAD_BOARDING', child: Text(context.l10n.brdEscalationHeadBoarding)),
              DropdownMenuItem(value: 'ADMIN', child: Text(context.l10n.brdAdministration)),
            ],
            onChanged: (v) => setState(() => _escalation = v ?? 'NONE'),
          ),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdTodayCount(items.length),
            child: Column(
              children: items
                  .map(
                    (h) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${h['studentName']} · ${h['symptoms']}'),
                      subtitle: Text(
                        '${_healthActionLabel(context, h['actionTaken'] as String?)} · ${_escalationLabel(context, h['escalation'] as String?)}',
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianDisciplinePage extends ConsumerStatefulWidget {
  const BoardingGuardianDisciplinePage({super.key});
  @override
  ConsumerState<BoardingGuardianDisciplinePage> createState() => _BoardingGuardianDisciplinePageState();
}

class _BoardingGuardianDisciplinePageState extends ConsumerState<BoardingGuardianDisciplinePage> {
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();
  final _description = TextEditingController();
  var _incidentType = 'LATE_RETURN';
  var _action = 'Verbal warning';

  @override
  void dispose() {
    _studentId.dispose();
    _studentName.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(boardingGuardianRepositoryProvider).saveDiscipline({'studentId': _studentId.text.trim(), 'studentName': _studentName.text.trim(), 'incidentType': _incidentType, 'description': _description.text.trim(), 'actionTaken': _action});
    ref.invalidate(boardingGuardianDisciplineProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdDisciplineCaseRecorded)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianDisciplineProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModDisciplineTitle,
      subtitle: context.l10n.bgDisciplinePageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdNewCase, child: Column(children: [
          DropdownButtonFormField<String>(
            initialValue: _incidentType,
            decoration: InputDecoration(labelText: context.l10n.brdIncidentType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'LATE_RETURN', child: Text(context.l10n.brdLateReturn)),
              DropdownMenuItem(value: 'NOISE', child: Text(context.l10n.brdNoiseViolation)),
              DropdownMenuItem(value: 'FIGHTING', child: Text(context.l10n.brdFighting)),
              DropdownMenuItem(value: 'RULE_VIOLATION', child: Text(context.l10n.brdRuleViolation)),
            ],
            onChanged: (v) => setState(() => _incidentType = v ?? 'LATE_RETURN'),
          ),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentId, decoration: InputDecoration(labelText: context.l10n.financeStudentId, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentName, decoration: InputDecoration(labelText: context.l10n.studentNameLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _description, decoration: InputDecoration(labelText: context.l10n.doDescription, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _action,
            decoration: InputDecoration(labelText: context.l10n.brdAction, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'Verbal warning', child: Text(context.l10n.brdVerbalWarning)),
              DropdownMenuItem(value: 'Written warning recommendation', child: Text(context.l10n.brdWrittenWarningRec)),
              DropdownMenuItem(value: 'Referral to Head Matron/Patron', child: Text(context.l10n.brdReferHeadMatron)),
            ],
            onChanged: (v) => setState(() => _action = v ?? 'Verbal warning'),
          ),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdCountCases(items.length),
            child: Column(
              children: items
                  .map(
                    (d) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${d['studentName']} · ${_incidentTypeLabel(context, d['incidentType'] as String?)}'),
                      subtitle: Text('${d['description']} · ${_disciplineActionLabel(context, d['actionTaken'] as String?)}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianInspectionPage extends ConsumerStatefulWidget {
  const BoardingGuardianInspectionPage({super.key});
  @override
  ConsumerState<BoardingGuardianInspectionPage> createState() => _BoardingGuardianInspectionPageState();
}

class _BoardingGuardianInspectionPageState extends ConsumerState<BoardingGuardianInspectionPage> {
  final _room = TextEditingController();
  final _findings = TextEditingController();
  final _recommendations = TextEditingController();
  var _cleanliness = 'GOOD';

  @override
  void dispose() {
    _room.dispose();
    _findings.dispose();
    _recommendations.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(boardingGuardianRepositoryProvider).saveInspection({'roomNumber': _room.text.trim(), 'cleanliness': _cleanliness, 'bedArrangement': 'GOOD', 'propertyStorage': 'GOOD', 'safety': 'GOOD', 'findings': _findings.text.trim(), 'recommendations': _recommendations.text.trim()});
    ref.invalidate(boardingGuardianInspectionsProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdInspectionSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianInspectionsProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModInspectionTitle,
      subtitle: context.l10n.bgInspectionPageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdNewInspection, child: Column(children: [
          TextField(controller: _room, decoration: InputDecoration(labelText: context.l10n.brdRoomNumber, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _cleanliness,
            decoration: InputDecoration(labelText: context.l10n.brdCleanliness, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'GOOD', child: Text(context.l10n.brdGood)),
              DropdownMenuItem(value: 'FAIR', child: Text(context.l10n.brdFair)),
              DropdownMenuItem(value: 'POOR', child: Text(context.l10n.brdPoor)),
            ],
            onChanged: (v) => setState(() => _cleanliness = v ?? 'GOOD'),
          ),
          const SizedBox(height: AppSpacing.md), TextField(controller: _findings, decoration: InputDecoration(labelText: context.l10n.brdFindings, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.md), TextField(controller: _recommendations, decoration: InputDecoration(labelText: context.l10n.brdRecommendations, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdInspectionsCount(items.length),
            child: Column(
              children: items
                  .map(
                    (i) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.l10n.brdRoomInspectionLine(
                          '${i['roomNumber'] ?? ''}',
                          '${i['inspectionDate'] ?? ''}',
                        ),
                      ),
                      subtitle: Text('${i['findings']}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianLeavePage extends ConsumerWidget {
  const BoardingGuardianLeavePage({super.key});

  Future<void> _verify(WidgetRef ref, Map<String, dynamic> leave, String type) async {
    await ref.read(boardingGuardianRepositoryProvider).verifyLeave({'leaveRequestId': leave['id'], 'studentId': leave['studentId'], 'verificationType': type});
    if (ref.context.mounted) ScaffoldMessenger.of(ref.context).showSnackBar(SnackBar(content: Text(ref.context.l10n.bgVerified(type))));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(boardingGuardianLeaveProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModLeaveTitle,
      subtitle: context.l10n.bgLeavePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.brdCouldNotLoadLeave, error: e, icon: Icons.event_available_outlined),
        data: (items) => ErpSectionCard(
          title: context.l10n.brdLeaveRecordsCount(items.length),
          child: Column(children: items.map((l) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${l['studentName']} · ${l['leaveType']}'),
            subtitle: Text('${l['status']} · ${l['departureTime']} → ${l['returnTime']}'),
            trailing: l['status'] == 'APPROVED' ? Wrap(children: [
              TextButton(onPressed: () => _verify(ref, l, 'DEPARTURE'), child: Text(context.l10n.brdDepart)),
              TextButton(onPressed: () => _verify(ref, l, 'ARRIVAL'), child: Text(context.l10n.brdReturn)),
            ]) : null,
          )).toList()),
        ),
      ),
    );
  }
}

class BoardingGuardianVisitorsPage extends ConsumerStatefulWidget {
  const BoardingGuardianVisitorsPage({super.key});
  @override
  ConsumerState<BoardingGuardianVisitorsPage> createState() => _BoardingGuardianVisitorsPageState();
}

class _BoardingGuardianVisitorsPageState extends ConsumerState<BoardingGuardianVisitorsPage> {
  final _visitor = TextEditingController();
  final _relationship = TextEditingController();
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();

  @override
  void dispose() {
    _visitor.dispose();
    _relationship.dispose();
    _studentId.dispose();
    _studentName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(boardingGuardianRepositoryProvider).saveVisitor({'visitorName': _visitor.text.trim(), 'relationship': _relationship.text.trim(), 'studentId': _studentId.text.trim(), 'studentName': _studentName.text.trim(), 'visitDate': DateTime.now().toIso8601String().split('T').first, 'entryTime': '—', 'exitTime': '—'});
    ref.invalidate(boardingGuardianVisitorsProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdVisitorRecorded)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianVisitorsProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModVisitorsTitle,
      subtitle: context.l10n.bgVisitorsPageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdRegisterVisitor, child: Column(children: [
          TextField(controller: _visitor, decoration: InputDecoration(labelText: context.l10n.brdVisitorName, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _relationship, decoration: InputDecoration(labelText: context.l10n.brdRelationship, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentId, decoration: InputDecoration(labelText: context.l10n.financeStudentId, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md), TextField(controller: _studentName, decoration: InputDecoration(labelText: context.l10n.studentNameLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.save)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdVisitorsCount(items.length),
            child: Column(children: items.map((v) => ListTile(contentPadding: EdgeInsets.zero, title: Text('${v['visitorName']} · ${v['studentName']}'), subtitle: Text('${v['visitDate']} · ${v['status']}'))).toList()),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianMaintenancePage extends ConsumerStatefulWidget {
  const BoardingGuardianMaintenancePage({super.key});
  @override
  ConsumerState<BoardingGuardianMaintenancePage> createState() => _BoardingGuardianMaintenancePageState();
}

class _BoardingGuardianMaintenancePageState extends ConsumerState<BoardingGuardianMaintenancePage> {
  final _description = TextEditingController();
  var _issueType = 'PLUMBING';

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      await ref.read(boardingGuardianRepositoryProvider).saveMaintenance({'issueType': _issueType, 'description': _description.text.trim()});
      ref.invalidate(boardingGuardianMaintenanceProvider);
      ref.invalidate(boardingGuardianDashboardProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.brdMaintenanceSubmitted)));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(boardingGuardianMaintenanceProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModMaintenanceTitle,
      subtitle: context.l10n.bgMaintenancePageSubtitle,
      child: Column(children: [
        ErpSectionCard(title: context.l10n.brdNewRequest, child: Column(children: [
          DropdownButtonFormField<String>(
            initialValue: _issueType,
            decoration: InputDecoration(labelText: context.l10n.classTeacherIssueType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'PLUMBING', child: Text(context.l10n.brdIssuePlumbing)),
              DropdownMenuItem(value: 'ELECTRICAL', child: Text(context.l10n.brdIssueElectrical)),
              DropdownMenuItem(value: 'FURNITURE', child: Text(context.l10n.brdIssueFurniture)),
              DropdownMenuItem(value: 'SECURITY', child: Text(context.l10n.brdIssueSecurity)),
            ],
            onChanged: (v) => setState(() => _issueType = v ?? 'PLUMBING'),
          ),
          const SizedBox(height: AppSpacing.md), TextField(controller: _description, decoration: InputDecoration(labelText: context.l10n.doDescription, border: const OutlineInputBorder()), maxLines: 3),
          const SizedBox(height: AppSpacing.lg), FilledButton(onPressed: _submit, child: Text(context.l10n.submit)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(apiErrorMessage(e)),
          data: (items) => ErpSectionCard(
            title: context.l10n.brdRequestsCount(items.length),
            child: Column(
              children: items
                  .map(
                    (m) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${_maintenanceIssueLabel(context, m['issueType'] as String?)} · ${m['status']}'),
                      subtitle: Text('${m['description']}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ]),
    );
  }
}

class BoardingGuardianReportsPage extends ConsumerWidget {
  const BoardingGuardianReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(boardingGuardianReportsProvider);
    return ErpPageScaffold(
      title: context.l10n.bgModReportsTitle,
      subtitle: context.l10n.bgReportsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.brdCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (data) {
          final attendance = (data['attendanceReport'] as List<dynamic>? ?? []).length;
          final missing = (data['missingStudentReport'] as List<dynamic>? ?? []).length;
          final welfare = (data['welfareSummary'] as List<dynamic>? ?? []).length;
          final discipline = (data['disciplineCases'] as List<dynamic>? ?? []).length;
          return ErpSectionCard(
            title: context.l10n.brdSummary,
            child: Column(children: [
              ListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.brdDailyAttendanceRecords), trailing: Text('$attendance')),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.brdMissingStudentAlerts), trailing: Text('$missing')),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.brdWelfareNotes), trailing: Text('$welfare')),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.hmDisciplineCases), trailing: Text('$discipline')),
            ]),
          );
        },
      ),
    );
  }
}
