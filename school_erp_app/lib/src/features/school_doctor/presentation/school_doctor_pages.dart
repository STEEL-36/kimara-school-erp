import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_doctor_module_l10n.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/school_doctor/data/school_doctor_repository.dart';
import 'package:school_erp_app/src/features/school_doctor/providers/school_doctor_provider.dart';
import 'package:school_erp_app/src/features/student_leave/data/student_leave_repository.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SchoolDoctorProfilesPage extends ConsumerWidget {
  const SchoolDoctorProfilesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorProfilesProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'profiles'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'profiles'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadProfiles, error: e, icon: Icons.person_outline),
        data: (items) => ErpSectionCard(
          title: l10n.sdocProfilesCount(items.length),
          child: Column(children: items.map((p) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${p['fullName']} · ${p['classLabel']}'),
            subtitle: Text(l10n.sdocProfileDetail(
              '${p['bloodGroup']}',
              (p['allergies'] as List?)?.join(', ') ?? l10n.sdocNone,
              (p['chronicDiseases'] as List?)?.join(', ') ?? l10n.sdocNone,
            )),
            isThreeLine: true,
          )).toList()),
        ),
      ),
    );
  }
}

class SchoolDoctorVisitsPage extends ConsumerStatefulWidget {
  const SchoolDoctorVisitsPage({super.key});
  @override
  ConsumerState<SchoolDoctorVisitsPage> createState() => _SchoolDoctorVisitsPageState();
}

class _SchoolDoctorVisitsPageState extends ConsumerState<SchoolDoctorVisitsPage> {
  String? _selectedId;
  final _diagnosis = TextEditingController();
  final _prescription = TextEditingController();
  final _treatment = TextEditingController();

  @override
  void dispose() {
    _diagnosis.dispose();
    _prescription.dispose();
    _treatment.dispose();
    super.dispose();
  }

  void _selectVisit(Map<String, dynamic> v) {
    setState(() {
      _selectedId = v['id'] as String?;
      _diagnosis.text = v['diagnosis'] as String? ?? '';
      _prescription.text = v['prescription'] as String? ?? '';
      _treatment.text = v['treatment'] as String? ?? '';
    });
  }

  Future<void> _approve() async {
    if (_selectedId == null) return;
    await ref.read(schoolDoctorRepositoryProvider).reviewVisit({
      'id': _selectedId,
      'diagnosis': _diagnosis.text.trim(),
      'prescription': _prescription.text.trim(),
      'treatment': _treatment.text.trim(),
      'status': 'CLOSED',
    });
    ref.invalidate(schoolDoctorVisitsProvider);
    ref.invalidate(schoolDoctorDashboardProvider);
    if (mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdocVisitReviewedSnack)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorVisitsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'visits'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'visits'),
      child: Column(children: [
        ErpSectionCard(title: l10n.sdocReviewVisit, child: Column(children: [
          TextField(controller: _diagnosis, decoration: InputDecoration(labelText: l10n.sdocDiagnosisLabel, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _prescription, decoration: InputDecoration(labelText: l10n.sdocPrescriptionLabel, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _treatment, decoration: InputDecoration(labelText: l10n.sdocTreatmentPlanLabel, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _selectedId == null ? null : _approve, child: Text(l10n.sdocApproveCloseVisit)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadVisits, error: e, icon: Icons.medical_services_outlined),
          data: (items) => ErpSectionCard(
            title: l10n.sdocVisitsCount(items.length),
            child: Column(children: items.map((v) {
              final pending = v['status'] == 'PENDING_DOCTOR_REVIEW';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                selected: v['id'] == _selectedId,
                title: Text('${v['studentName']} · ${v['classLabel']}'),
                subtitle: Text(l10n.sdocVisitListDetail(
                  '${v['visitDate']}',
                  '${v['severity']}',
                  '${v['status']}',
                  '${v['symptoms']}',
                )),
                isThreeLine: true,
                trailing: pending ? Chip(label: Text(l10n.workflowActionReview, style: const TextStyle(fontSize: 11))) : null,
                onTap: () => _selectVisit(v),
              );
            }).toList()),
          ),
        ),
      ]),
    );
  }
}

class SchoolDoctorSickBayPage extends ConsumerStatefulWidget {
  const SchoolDoctorSickBayPage({super.key});
  @override
  ConsumerState<SchoolDoctorSickBayPage> createState() => _SchoolDoctorSickBayPageState();
}

class _SchoolDoctorSickBayPageState extends ConsumerState<SchoolDoctorSickBayPage> {
  String? _selectedId;
  final _treatment = TextEditingController();
  final _discharge = TextEditingController();
  var _status = 'UNDER_OBSERVATION';

  @override
  void dispose() {
    _treatment.dispose();
    _discharge.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    if (_selectedId == null) return;
    await ref.read(schoolDoctorRepositoryProvider).updateSickBay({
      'id': _selectedId,
      'status': _status,
      'treatmentGiven': _treatment.text.trim(),
      'dischargeTime': _discharge.text.trim(),
    });
    ref.invalidate(schoolDoctorSickBayProvider);
    ref.invalidate(schoolDoctorDashboardProvider);
    if (mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdocSickBayUpdatedSnack)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorSickBayProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'sickbay'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'sickbay'),
      child: Column(children: [
        ErpSectionCard(title: l10n.sdocUpdateRecord, child: Column(children: [
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: InputDecoration(labelText: l10n.statusLabel, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'UNDER_OBSERVATION', child: Text(l10n.sdocUnderObservation)),
              DropdownMenuItem(value: 'DISCHARGED', child: Text(l10n.sdocDischarged)),
            ],
            onChanged: (v) => setState(() => _status = v ?? 'UNDER_OBSERVATION'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _treatment, decoration: InputDecoration(labelText: l10n.sdocTreatmentGiven, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _discharge, decoration: InputDecoration(labelText: l10n.sdocDischargeTime, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _selectedId == null ? null : _update, child: Text(l10n.sdocSaveUpdate)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadSickBay, error: e, icon: Icons.single_bed_outlined),
          data: (items) => ErpSectionCard(
            title: l10n.sdocSickBayCount(items.length),
            child: Column(children: items.map((s) => ListTile(
              contentPadding: EdgeInsets.zero,
              selected: s['id'] == _selectedId,
              title: Text(l10n.sdocSickBayBedLine('${s['studentName']}', '${s['bedNumber']}')),
              subtitle: Text(l10n.sdocSickBayListDetail(
                '${s['status']}',
                '${s['admissionTime']}',
                '${s['symptoms']}',
              )),
              isThreeLine: true,
              onTap: () => setState(() {
                _selectedId = s['id'] as String?;
                _treatment.text = s['treatmentGiven'] as String? ?? '';
                _discharge.text = s['dischargeTime'] as String? ?? '';
                _status = s['status'] as String? ?? 'UNDER_OBSERVATION';
              }),
            )).toList()),
          ),
        ),
      ]),
    );
  }
}

class SchoolDoctorReferralsPage extends ConsumerWidget {
  const SchoolDoctorReferralsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorReferralsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'referrals'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'referrals'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadReferrals, error: e, icon: Icons.local_hospital_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.sdocReferralsCount(items.length),
          child: Column(children: items.map((r) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${r['studentName']} → ${r['hospital']}'),
            subtitle: Text('${r['referralDate']} · ${r['status']}\n${r['reason']}'),
            isThreeLine: true,
            trailing: r['status'] == 'PENDING_DOCTOR_REVIEW'
                ? FilledButton.tonal(onPressed: () async {
                    await ref.read(schoolDoctorRepositoryProvider).approveReferral({'id': r['id']});
                    ref.invalidate(schoolDoctorReferralsProvider);
                    ref.invalidate(schoolDoctorDashboardProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.sdocReferralApprovedSnack)));
                    }
                  }, child: Text(l10n.hmApprove))
                : Chip(label: Text('${r['status']}', style: const TextStyle(fontSize: 11))),
          )).toList()),
        ),
      ),
    );
  }
}

class SchoolDoctorMedicalLeavePage extends ConsumerWidget {
  const SchoolDoctorMedicalLeavePage({super.key});

  Future<void> _review(BuildContext context, WidgetRef ref, String leaveId) async {
    final l10n = context.l10n;
    final findings = TextEditingController();
    var recommendation = 'RECOMMEND_APPROVAL';
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sdocMedicalLeaveReview),
        content: StatefulBuilder(
          builder: (ctx, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: findings, decoration: InputDecoration(labelText: l10n.sdocClinicalFindings), maxLines: 3),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: recommendation,
                decoration: InputDecoration(labelText: l10n.sdocRecommendation),
                items: [
                  DropdownMenuItem(value: 'RECOMMEND_APPROVAL', child: Text(l10n.sdocRecommendApproval)),
                  DropdownMenuItem(value: 'REJECT', child: Text(l10n.sdocReject)),
                  DropdownMenuItem(value: 'ESCALATE', child: Text(l10n.sdocEscalateHeadmaster)),
                ],
                onChanged: (v) => setState(() => recommendation = v ?? 'ESCALATE'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.submit)),
        ],
      ),
    );
    if (submitted != true || !context.mounted) return;
    await ref.read(studentLeaveRepositoryProvider).submitMedicalReview(leaveId, {
      'findings': findings.text.trim(),
      'recommendation': recommendation,
      'escalate': recommendation == 'ESCALATE',
    });
    findings.dispose();
    ref.invalidate(pendingLeaveRequestsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.sdocMedicalReviewSubmitted)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(pendingLeaveRequestsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'leave'),
      subtitle: l10n.sdocLeavePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadLeave, error: e, icon: Icons.event_busy_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.sdocPendingReviewsCount(items.length),
          child: Column(
            children: items
                .map(
                  (l) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${l['studentName']} · ${l['reason']}'),
                    subtitle: Text('${l['departureDate']} → ${l['returnDate']}\nStage: ${l['currentStage']}'),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: () => _review(context, ref, l['id'] as String),
                      child: Text(l10n.workflowActionReview),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class SchoolDoctorMedicationPage extends ConsumerWidget {
  const SchoolDoctorMedicationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final inventory = ref.watch(schoolDoctorMedicationInventoryProvider);
    final admin = ref.watch(schoolDoctorMedicationAdminProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'medication'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'medication'),
      child: Column(children: [
        inventory.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadInventory, error: e, icon: Icons.medication_outlined),
          data: (items) => ErpSectionCard(
            title: l10n.sdocInventoryCount(items.length),
            child: Column(children: items.map((m) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${m['medicineName']} · ${m['quantity']} ${m['unit']}'),
              subtitle: Text(l10n.sdocBatchExpiry('${m['batchNumber']}', '${m['expiryDate']}')),
              trailing: Chip(label: Text('${m['status']}', style: const TextStyle(fontSize: 11))),
            )).toList()),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        admin.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: l10n.sdocAdministrationLogCount(items.length),
            child: Column(children: items.map((a) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${a['studentName']} · ${a['medication']}'),
              subtitle: Text('${a['dosage']} · ${a['timeGiven']} · ${a['administeredBy']}'),
            )).toList()),
          ),
        ),
      ]),
    );
  }
}

class SchoolDoctorEmergenciesPage extends ConsumerWidget {
  const SchoolDoctorEmergenciesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorEmergenciesProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'emergencies'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'emergencies'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadEmergencies, error: e, icon: Icons.emergency_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.sdocCasesCount(items.length),
          child: Column(children: items.map((e) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${e['studentName']} · ${e['incidentType']}'),
            subtitle: Text(l10n.sdocEmergencyListDetail(
              '${e['incidentTime']}',
              '${e['location']}',
              '${e['status']}',
              '${e['actionTaken']}',
              e['parentNotified'] == true ? l10n.yes : l10n.no,
            )),
            isThreeLine: true,
            trailing: Chip(label: Text('${e['referralStatus']}', style: const TextStyle(fontSize: 11))),
          )).toList()),
        ),
      ),
    );
  }
}

class SchoolDoctorScreeningsPage extends ConsumerStatefulWidget {
  const SchoolDoctorScreeningsPage({super.key});
  @override
  ConsumerState<SchoolDoctorScreeningsPage> createState() => _SchoolDoctorScreeningsPageState();
}

class _SchoolDoctorScreeningsPageState extends ConsumerState<SchoolDoctorScreeningsPage> {
  final _studentId = TextEditingController();
  final _studentName = TextEditingController();
  final _classLabel = TextEditingController();
  final _date = TextEditingController(text: '2025-05-30');
  final _result = TextEditingController();
  final _notes = TextEditingController();
  var _type = 'VISION';

  @override
  void dispose() {
    _studentId.dispose();
    _studentName.dispose();
    _classLabel.dispose();
    _date.dispose();
    _result.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(schoolDoctorRepositoryProvider).recordScreening({
      'studentId': _studentId.text.trim(),
      'studentName': _studentName.text.trim(),
      'classLabel': _classLabel.text.trim(),
      'screeningType': _type,
      'screeningDate': _date.text.trim(),
      'result': _result.text.trim(),
      'notes': _notes.text.trim(),
    });
    ref.invalidate(schoolDoctorScreeningsProvider);
    ref.invalidate(schoolDoctorDashboardProvider);
    if (mounted) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdocScreeningRecorded)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorScreeningsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'screenings'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'screenings'),
      child: Column(children: [
        ErpSectionCard(title: l10n.sdocRecordScreening, child: Column(children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: InputDecoration(labelText: l10n.sdocScreeningType, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'VISION', child: Text(l10n.sdocVision)),
              DropdownMenuItem(value: 'HEARING', child: Text(l10n.sdocHearing)),
              DropdownMenuItem(value: 'BMI', child: Text(l10n.sdocBmi)),
              DropdownMenuItem(value: 'DENTAL', child: Text(l10n.sdocDental)),
            ],
            onChanged: (v) => setState(() => _type = v ?? 'VISION'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _studentId, decoration: InputDecoration(labelText: l10n.financeStudentId, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _studentName, decoration: InputDecoration(labelText: l10n.studentNameLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _classLabel, decoration: InputDecoration(labelText: l10n.sdocClassLabel, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          ErpDateField(controller: _date, label: l10n.sdocScreeningDate, useOutlineBorder: true),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _result, decoration: InputDecoration(labelText: l10n.sdocResult, border: const OutlineInputBorder())),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _notes, decoration: InputDecoration(labelText: l10n.notesLabel, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _submit, child: Text(l10n.sdocSaveScreening)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) => ErpSectionCard(
            title: l10n.sdocScreeningsCount(items.length),
            child: Column(children: items.map((s) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${s['studentName']} · ${s['screeningType']}'),
              subtitle: Text('${s['screeningDate']} · ${s['result']}\n${s['notes']}'),
              isThreeLine: true,
            )).toList()),
          ),
        ),
      ]),
    );
  }
}

class SchoolDoctorChronicPage extends ConsumerWidget {
  const SchoolDoctorChronicPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorChronicProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'chronic'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'chronic'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadConditions, error: e, icon: Icons.monitor_heart_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.sdocActiveConditionsCount(items.length),
          child: Column(children: items.map((c) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${c['studentName']} · ${c['condition']}'),
            subtitle: Text(l10n.sdocChronicListDetail(
              '${c['status']}',
              '${c['treatmentPlan']}',
              '${c['emergencyInstructions']}',
            )),
            isThreeLine: true,
          )).toList()),
        ),
      ),
    );
  }
}

class SchoolDoctorSportsClearancePage extends ConsumerWidget {
  const SchoolDoctorSportsClearancePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorSportsClearanceProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'sports'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'sports'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadClearances, error: e, icon: Icons.sports_soccer_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.sdocRequestsCount(items.length),
          child: Column(children: items.map((s) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${s['studentName']} · ${s['activity']}'),
            subtitle: Text('${s['requestDate']} · ${s['clearanceStatus']}\n${s['notes']}'),
            isThreeLine: true,
            trailing: s['clearanceStatus'] == 'PENDING'
                ? FilledButton.tonal(onPressed: () async {
                    await ref.read(schoolDoctorRepositoryProvider).approveSportsClearance({'id': s['id'], 'clearanceStatus': 'APPROVED'});
                    ref.invalidate(schoolDoctorSportsClearanceProvider);
                    ref.invalidate(schoolDoctorDashboardProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.sdocClearanceApprovedSnack)));
                    }
                  }, child: Text(l10n.hmApprove))
                : Chip(label: Text('${s['clearanceStatus']}', style: const TextStyle(fontSize: 11))),
          )).toList()),
        ),
      ),
    );
  }
}

class SchoolDoctorCommunicationsPage extends ConsumerWidget {
  const SchoolDoctorCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorCommunicationsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'comms'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'comms'),
      child: Column(children: [
        ErpSectionCard(
          title: l10n.sdocSendMessage,
          child: CommunicationSendCard(
            parentsOnly: true,
            defaultChannel: 'SMS',
            communicationTypes: [
              ('MEDICAL_ALERT', l10n.sdocMedicalAlert),
              ('REFERRAL_NOTICE', l10n.sdocReferralNotice),
              ('LEAVE_NOTICE', l10n.sdocLeaveNotice),
            ],
            defaultCommunicationType: 'MEDICAL_ALERT',
            onSent: () => ref.invalidate(schoolDoctorCommunicationsProvider),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text(context.l10n.failedWithError('$e')),
          data: (items) {
            final list = items.cast<Map<String, dynamic>>();
            return ErpSectionCard(
              title: l10n.sdocCommunicationLogCount(list.length),
              child: Column(
                children: [
                  for (final item in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(item['subject'] as String? ?? ''),
                      subtitle: Text(item['message'] as String? ?? ''),
                    ),
                  if (list.isEmpty) Text(l10n.communicationCenterNoAuditEntriesYet),
                ],
              ),
            );
          },
        ),
      ]),
    );
  }
}

class SchoolDoctorReportsPage extends ConsumerWidget {
  const SchoolDoctorReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDoctorReportsProvider);
    return ErpPageScaffold(
      title: localizedSchoolDoctorModuleTitle(l10n, 'reports'),
      subtitle: localizedSchoolDoctorModuleSubtitle(l10n, 'reports'),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.sdocCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (d) {
          final stats = d['studentHealthStatistics'] as Map<String, dynamic>? ?? {};
          return Column(children: [
            ErpSectionCard(title: l10n.sdocSummary, child: Text(
              l10n.sdocReportsSummary(
                '${(d['dailyClinicReport'] as List?)?.length ?? 0}',
                '${(d['sickBayOccupancy'] as List?)?.length ?? 0}',
                '${(d['monthlyReferrals'] as List?)?.length ?? 0}',
                '${(d['emergencyCases'] as List?)?.length ?? 0}',
                '${stats['totalProfiles'] ?? 0}',
                '${stats['chronicConditions'] ?? 0}',
              ),
            )),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.sdocAvailableReports, child: Column(children: [
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocDailyClinicReport)),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocSickBayOccupancy)),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocMonthlyReferrals)),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocEmergencyCasesReport)),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocScreeningsVaccination)),
              ListTile(contentPadding: EdgeInsets.zero, title: Text(l10n.sdocChronicDiseaseAnalysis)),
            ])),
          ]);
        },
      ),
    );
  }
}
