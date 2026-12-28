import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_nurse_module_l10n.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/school_nurse/data/school_nurse_repository.dart';
import 'package:school_erp_app/src/features/school_nurse/providers/school_nurse_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';

class SchoolNurseVisitsPage extends ConsumerWidget {
  const SchoolNurseVisitsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedSchoolNurseModuleTitle(l10n, 'visits'),
      subtitle: l10n.snurVisitsPageSubtitle,
      itemsAsync: ref.watch(schoolNurseVisitsProvider),
      onRetry: () => ref.invalidate(schoolNurseVisitsProvider),
      emptyIcon: Icons.medical_services_outlined,
      createLabel: l10n.snurRegisterVisit,
      onCreate: () => _registerVisit(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['complaint', 'reason'])} · ${RoleWorkflowKit.pick(i, ['status', 'visitDate'])}',
      trailing: (i) => (i['status'] as String? ?? '').toUpperCase() == 'OPEN'
          ? TextButton(onPressed: () => _closeVisit(context, ref, i), child: Text(l10n.snurClose))
          : null,
    );
  }

  Future<void> _registerVisit(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.snurClinicVisitDialog, fields: [
      ('studentName', l10n.studentNameLabel),
      ('complaint', l10n.snurComplaintSymptoms),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).registerVisit({...form, 'status': 'OPEN', 'visitDate': DateTime.now().toIso8601String().split('T').first});
    ref.invalidate(schoolNurseVisitsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurVisitRegistered);
  }

  Future<void> _closeVisit(BuildContext context, WidgetRef ref, Map<String, dynamic> visit) async {
    await ref.read(schoolNurseRepositoryProvider).closeVisit({'visitId': visit['id'], 'status': 'CLOSED'});
    ref.invalidate(schoolNurseVisitsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurVisitClosed);
  }
}

class SchoolNurseSickBayPage extends ConsumerWidget {
  const SchoolNurseSickBayPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedSchoolNurseModuleTitle(l10n, 'sickbay'),
      subtitle: l10n.snurSickBayPageSubtitle,
      itemsAsync: ref.watch(schoolNurseSickBayProvider),
      onRetry: () => ref.invalidate(schoolNurseSickBayProvider),
      emptyIcon: Icons.hotel_outlined,
      createLabel: l10n.snurAdmitPatient,
      onCreate: () => _admit(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['condition', 'notes', 'admittedAt']),
    );
  }

  Future<void> _admit(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.snurSickBayAdmission, fields: [
      ('studentName', l10n.studentNameLabel),
      ('condition', l10n.snurCondition),
      ('notes', l10n.notesLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).admitSickBay(form);
    ref.invalidate(schoolNurseSickBayProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurPatientAdmitted);
  }
}

class SchoolNurseMedicationPage extends ConsumerWidget {
  const SchoolNurseMedicationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedSchoolNurseModuleTitle(l10n, 'medication'),
      subtitle: l10n.snurMedicationPageSubtitle,
      itemsAsync: ref.watch(schoolNurseMedicationAdminProvider),
      onRetry: () => ref.invalidate(schoolNurseMedicationAdminProvider),
      emptyIcon: Icons.medication_outlined,
      createLabel: l10n.snurAdminister,
      onCreate: () => _administer(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'medicationName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['dosage', 'dose'])} · ${RoleWorkflowKit.pick(i, ['administeredAt', 'time'])}',
    );
  }

  Future<void> _administer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.snurAdministerMedication, fields: [
      ('studentName', l10n.studentNameLabel),
      ('medicationName', l10n.snurMedication),
      ('dosage', l10n.snurDosage),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).administerMedication({...form, 'administeredAt': DateTime.now().toIso8601String()});
    ref.invalidate(schoolNurseMedicationAdminProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurMedicationLogged);
  }
}

class SchoolNurseProfilesPage extends ConsumerWidget {
  const SchoolNurseProfilesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.snurHealthProfilesTitle,
      subtitle: l10n.snurHealthProfilesSubtitle,
      itemsAsync: ref.watch(schoolNurseProfilesProvider),
      onRetry: () => ref.invalidate(schoolNurseProfilesProvider),
      emptyIcon: Icons.health_and_safety_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['bloodGroup', 'allergies', 'conditions']),
    );
  }
}

class SchoolNurseReferralsPage extends ConsumerWidget {
  const SchoolNurseReferralsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.snurReferralsTitle,
      subtitle: l10n.snurReferralsPageSubtitle,
      itemsAsync: ref.watch(schoolNurseReferralsProvider),
      onRetry: () => ref.invalidate(schoolNurseReferralsProvider),
      emptyIcon: Icons.local_hospital_outlined,
      createLabel: l10n.snurDraftReferral,
      onCreate: () => _draft(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'facility']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['reason', 'status']),
    );
  }

  Future<void> _draft(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.snurMedicalReferral, fields: [
      ('studentName', l10n.studentNameLabel),
      ('facility', l10n.snurHospitalClinic),
      ('reason', l10n.reasonLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).draftReferral(form);
    ref.invalidate(schoolNurseReferralsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurReferralDrafted);
  }
}

class SchoolNurseMedicalLeavePage extends ConsumerWidget {
  const SchoolNurseMedicalLeavePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: localizedSchoolNurseModuleTitle(l10n, 'leave'),
      subtitle: l10n.snurMedicalLeavePageSubtitle,
      itemsAsync: ref.watch(schoolNurseMedicalLeaveProvider),
      onRetry: () => ref.invalidate(schoolNurseMedicalLeaveProvider),
      emptyIcon: Icons.sick_outlined,
      createLabel: l10n.snurDraftLeave,
      onCreate: () => _draft(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['days', 'duration'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
    );
  }

  Future<void> _draft(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: localizedSchoolNurseModuleTitle(l10n, 'leave'), fields: [
      ('studentName', l10n.studentNameLabel),
      ('days', l10n.snurDaysRecommended),
      ('reason', l10n.reasonLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).draftMedicalLeave(form);
    ref.invalidate(schoolNurseMedicalLeaveProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurLeaveDraftSaved);
  }
}

class SchoolNurseChronicPage extends ConsumerWidget {
  const SchoolNurseChronicPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.snurChronicPageTitle,
      subtitle: l10n.snurChronicPageSubtitle,
      itemsAsync: ref.watch(schoolNurseChronicProvider),
      onRetry: () => ref.invalidate(schoolNurseChronicProvider),
      emptyIcon: Icons.monitor_heart_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'condition', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['notes', 'managementPlan']),
    );
  }
}

class SchoolNurseEmergenciesPage extends ConsumerWidget {
  const SchoolNurseEmergenciesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.snurEmergenciesTitle,
      subtitle: l10n.snurEmergenciesPageSubtitle,
      itemsAsync: ref.watch(schoolNurseEmergenciesProvider),
      onRetry: () => ref.invalidate(schoolNurseEmergenciesProvider),
      emptyIcon: Icons.emergency_outlined,
      createLabel: l10n.snurRecordEmergency,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'incidentType', 'title']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['description', 'recordedAt']),
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.snurHealthEmergency, fields: [
      ('studentName', l10n.studentNameLabel),
      ('incidentType', l10n.typeLabel),
      ('description', l10n.snurDescription),
    ]);
    if (form == null) return;
    await ref.read(schoolNurseRepositoryProvider).recordEmergency({...form, 'recordedAt': DateTime.now().toIso8601String()});
    ref.invalidate(schoolNurseEmergenciesProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.snurEmergencyRecorded);
  }
}

class SchoolNurseCommunicationsPage extends ConsumerWidget {
  const SchoolNurseCommunicationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.snurCommunicationsTitle,
      subtitle: l10n.snurCommunicationsPageSubtitle,
      itemsAsync: ref.watch(schoolNurseCommunicationsProvider),
      onRetry: () => ref.invalidate(schoolNurseCommunicationsProvider),
      emptyIcon: Icons.mail_outline,
      createLabel: l10n.snurNotifyParent,
      onCreate: () => _notify(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'studentName', 'title']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['message', 'sentAt']),
    );
  }

  Future<void> _notify(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sent = await showCommunicationSendDialog(
      context,
      title: l10n.snurNotifyParent,
      parentsOnly: true,
      onSent: () => ref.invalidate(schoolNurseCommunicationsProvider),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, l10n.snurNotificationSent);
  }
}

class SchoolNurseDailyLogPage extends ConsumerWidget {
  const SchoolNurseDailyLogPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: localizedSchoolNurseModuleTitle(l10n, 'daily'),
      subtitle: localizedSchoolNurseModuleSubtitle(l10n, 'daily'),
      dataAsync: ref.watch(schoolNurseDailyLogProvider),
      onRetry: () => ref.invalidate(schoolNurseDailyLogProvider),
      onRefresh: () => ref.invalidate(schoolNurseDailyLogProvider),
      emptyIcon: Icons.today_outlined,
      kpiKeys: [
        (l10n.snurKpiVisitsToday, 'visitsToday'),
        (l10n.snurKpiSickBayCount, 'sickBayCount'),
        (l10n.snurKpiEmergenciesCount, 'emergencies'),
        (l10n.snurKpiMedicationDoses, 'medicationDoses'),
      ],
    );
  }
}
