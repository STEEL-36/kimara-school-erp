import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/school_secretary/data/school_secretary_repository.dart';
import 'package:school_erp_app/src/features/school_secretary/providers/school_secretary_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';

class SchoolSecretaryStudentsPage extends ConsumerWidget {
  const SchoolSecretaryStudentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.navStudents,
      subtitle: l10n.ssStudentsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryStudentsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryStudentsProvider),
      emptyIcon: Icons.school_outlined,
      createLabel: l10n.ssUpdateContact,
      onCreate: () => _updateContact(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['fullName', 'studentName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['className', 'phone', 'email']),
    );
  }

  Future<void> _updateContact(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssUpdateStudentContactTitle, fields: [
      ('studentId', l10n.financeStudentId),
      ('phone', l10n.ssPhoneLabel),
      ('email', l10n.email),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).updateStudentContact(form);
    ref.invalidate(schoolSecretaryStudentsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssContactUpdated);
  }
}

class SchoolSecretaryStaffPage extends ConsumerWidget {
  const SchoolSecretaryStaffPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.navStaff,
      subtitle: l10n.ssStaffPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryStaffProvider),
      onRetry: () => ref.invalidate(schoolSecretaryStaffProvider),
      emptyIcon: Icons.badge_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['fullName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['role', 'department'])} · ${RoleWorkflowKit.pick(i, ['phone', 'email'])}',
    );
  }
}

class SchoolSecretaryCorrespondencePage extends ConsumerWidget {
  const SchoolSecretaryCorrespondencePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModCorrespondenceTitle,
      subtitle: l10n.ssCorrespondencePageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryCorrespondenceProvider),
      onRetry: () => ref.invalidate(schoolSecretaryCorrespondenceProvider),
      emptyIcon: Icons.mail_outline,
      createLabel: l10n.ssLogLetter,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'reference']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['direction', 'type'])} · ${RoleWorkflowKit.pick(i, ['date'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssCorrespondenceDialogTitle, fields: [
      ('subject', l10n.subjectLabel),
      ('direction', l10n.ssDirectionInOut),
      ('reference', l10n.ssReferenceLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).recordCorrespondence(form);
    ref.invalidate(schoolSecretaryCorrespondenceProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssCorrespondenceLogged);
  }
}

class SchoolSecretaryMeetingsPage extends ConsumerWidget {
  const SchoolSecretaryMeetingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModMeetingsTitle,
      subtitle: l10n.ssMeetingsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryMeetingsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryMeetingsProvider),
      emptyIcon: Icons.event_outlined,
      createLabel: l10n.ssSchedule,
      onCreate: () => _schedule(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'subject']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['scheduledAt', 'date'])} · ${RoleWorkflowKit.pick(i, ['location', 'venue'])}',
    );
  }

  Future<void> _schedule(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssScheduleMeetingTitle, fields: [
      ('title', l10n.titleLabel),
      ('scheduledAt', l10n.ssDateTimeLabel),
      ('location', l10n.secLocation),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).scheduleMeeting(form);
    ref.invalidate(schoolSecretaryMeetingsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssMeetingScheduled);
  }
}

class SchoolSecretaryVisitorsPage extends ConsumerWidget {
  const SchoolSecretaryVisitorsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModVisitorsTitle,
      subtitle: l10n.ssVisitorsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryVisitorsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryVisitorsProvider),
      emptyIcon: Icons.groups_outlined,
      createLabel: l10n.ssRegister,
      onCreate: () => _register(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['visitorName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['purpose', 'host']),
      trailing: (i) => (i['exitTime'] as String?)?.isEmpty != false
          ? TextButton(onPressed: () => _exit(context, ref, i), child: Text(l10n.secExit))
          : Chip(label: Text(l10n.secExited)),
    );
  }

  Future<void> _register(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssVisitorDialogTitle, fields: [
      ('visitorName', l10n.nameLabel),
      ('purpose', l10n.secPurpose),
      ('host', l10n.ssVisitingLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).registerVisitor({...form, 'entryTime': DateTime.now().toIso8601String()});
    ref.invalidate(schoolSecretaryVisitorsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssVisitorRegistered);
  }

  Future<void> _exit(BuildContext context, WidgetRef ref, Map<String, dynamic> v) async {
    await ref.read(schoolSecretaryRepositoryProvider).exitVisitor({'visitorId': v['id'], 'exitTime': DateTime.now().toIso8601String()});
    ref.invalidate(schoolSecretaryVisitorsProvider);
  }
}

class SchoolSecretaryDocumentsPage extends ConsumerWidget {
  const SchoolSecretaryDocumentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModDocumentsTitle,
      subtitle: l10n.ssDocumentsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryDocumentsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryDocumentsProvider),
      emptyIcon: Icons.folder_outlined,
      createLabel: l10n.ssUploadRecord,
      onCreate: () => _upload(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'fileName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['category', 'uploadedAt']),
    );
  }

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssDocumentRecordTitle, fields: [
      ('title', l10n.titleLabel),
      ('category', l10n.ssCategoryLabel),
      ('reference', l10n.ssReferenceUrlLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).uploadDocument(form);
    ref.invalidate(schoolSecretaryDocumentsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssDocumentRecorded);
  }
}

class SchoolSecretaryCertificatesPage extends ConsumerWidget {
  const SchoolSecretaryCertificatesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModCertificatesTitle,
      subtitle: l10n.ssCertificatesPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryCertificatesProvider),
      onRetry: () => ref.invalidate(schoolSecretaryCertificatesProvider),
      emptyIcon: Icons.workspace_premium_outlined,
      createLabel: l10n.createLabel,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'certificateType', 'type']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['status', 'issuedDate']),
      onTap: (i) => _submit(context, ref, i),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssCertificateDialogTitle, fields: [
      ('studentName', l10n.studentNameLabel),
      ('certificateType', l10n.ssTypeLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).createCertificate(form);
    ref.invalidate(schoolSecretaryCertificatesProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssCertificateCreated);
  }

  Future<void> _submit(BuildContext context, WidgetRef ref, Map<String, dynamic> cert) async {
    await ref.read(schoolSecretaryRepositoryProvider).submitCertificateForApproval({'certificateId': cert['id']});
    ref.invalidate(schoolSecretaryCertificatesProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.ssSubmittedForApproval);
  }
}

class SchoolSecretaryCommunicationsPage extends ConsumerWidget {
  const SchoolSecretaryCommunicationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.ssModCommunicationsTitle,
      subtitle: l10n.ssCommunicationsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryCommunicationsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryCommunicationsProvider),
      emptyIcon: Icons.campaign_outlined,
      createLabel: l10n.send,
      onCreate: () => _send(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'title']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['message', 'sentAt']),
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sent = await showCommunicationSendDialog(
      context,
      title: l10n.ssCommunicationDialogTitle,
      onSent: () => ref.invalidate(schoolSecretaryCommunicationsProvider),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, l10n.ssMessageSent);
  }
}

class SchoolSecretaryAdmissionsPage extends ConsumerWidget {
  const SchoolSecretaryAdmissionsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.navAdmissions,
      subtitle: l10n.ssAdmissionsPageSubtitle,
      itemsAsync: ref.watch(schoolSecretaryAdmissionsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryAdmissionsProvider),
      emptyIcon: Icons.how_to_reg_outlined,
      createLabel: l10n.ssUpdateRecord,
      onCreate: () => _update(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'applicantName', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['status', 'type']),
    );
  }

  Future<void> _update(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.ssAdmissionUpdateTitle, fields: [
      ('studentName', l10n.ssApplicantLabel),
      ('status', l10n.statusLabel),
      ('notes', l10n.notesLabel),
    ]);
    if (form == null) return;
    await ref.read(schoolSecretaryRepositoryProvider).updateAdmission(form);
    ref.invalidate(schoolSecretaryAdmissionsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.ssAdmissionUpdated);
  }
}

class SchoolSecretaryReportsPage extends ConsumerWidget {
  const SchoolSecretaryReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.summaryPage(
      title: l10n.ssModReportsTitle,
      subtitle: l10n.ssReportsPageSubtitle,
      dataAsync: ref.watch(schoolSecretaryReportsProvider),
      onRetry: () => ref.invalidate(schoolSecretaryReportsProvider),
      onRefresh: () => ref.invalidate(schoolSecretaryReportsProvider),
      emptyIcon: Icons.assessment_outlined,
    );
  }
}
