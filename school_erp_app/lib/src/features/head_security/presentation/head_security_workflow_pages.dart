import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/head_security/data/head_security_repository.dart';
import 'package:school_erp_app/src/features/head_security/providers/head_security_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';

const _incidentStatuses = ['OPEN', 'UNDER_INVESTIGATION', 'RESOLVED', 'CLOSED'];

bool _isInvestigationIncident(Map<String, dynamic> item) {
  final status = (item['status'] as String? ?? '').toUpperCase();
  final category = (item['incidentCategory'] as String? ?? '').toLowerCase();
  return status == 'INVESTIGATING' ||
      status == 'UNDER_INVESTIGATION' ||
      category == 'investigation';
}

bool _isStudentSafetyIncident(Map<String, dynamic> item) {
  final category = (item['incidentCategory'] as String? ?? '').toUpperCase();
  final incidentType = (item['incidentType'] as String? ?? '').toLowerCase();
  return category == 'SAFETY' ||
      category.contains('STUDENT') ||
      incidentType.contains('student');
}

Future<void> _updateIncidentStatus(BuildContext context, WidgetRef ref, Map<String, dynamic> incident, String status) async {
  await ref.read(headSecurityRepositoryProvider).updateIncidentStatus({'id': incident['id'], 'status': status});
  ref.invalidate(headSecurityIncidentsProvider);
  if (context.mounted) RoleWorkflowKit.snack(context, context.l10n.secStatusUpdatedTo(status));
}

Future<void> _addInvestigationNote(BuildContext context, WidgetRef ref, Map<String, dynamic> incident) async {
  final l10n = context.l10n;
  final form = await RoleWorkflowKit.formDialog(context, title: l10n.secInvestigationNoteTitle, fields: [
    ('content', l10n.secNoteLabel),
    ('author', l10n.secAuthorLabel),
  ]);
  if (form == null) return;
  await ref.read(headSecurityRepositoryProvider).addInvestigationNote({
    'incidentId': incident['id'],
    'content': form['content'],
    'author': (form['author']?.isNotEmpty == true) ? form['author'] : l10n.secHeadOfSecurity,
    'status': 'UNDER_INVESTIGATION',
  });
  ref.invalidate(headSecurityIncidentsProvider);
  if (context.mounted) RoleWorkflowKit.snack(context, l10n.secInvestigationNoteAdded);
}

Future<void> _incidentActions(BuildContext context, WidgetRef ref, Map<String, dynamic> incident) async {
  final incidentId = incident['id'] as String? ?? '';
  if (incidentId.isEmpty) return;
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(RoleWorkflowKit.pick(incident, ['incidentNumber', 'description'], fallback: context.l10n.secIncidentFallback)),
            subtitle: Text(RoleWorkflowKit.pick(incident, ['status'])),
          ),
          for (final status in _incidentStatuses)
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(context.l10n.secSetStatus(status)),
              onTap: () => Navigator.pop(ctx, 'status:$status'),
            ),
          ListTile(
            leading: const Icon(Icons.note_add_outlined),
            title: Text(context.l10n.secAddInvestigationNote),
            onTap: () => Navigator.pop(ctx, 'note'),
          ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  if (action.startsWith('status:')) {
    await _updateIncidentStatus(context, ref, incident, action.split(':').last);
  } else if (action == 'note') {
    await _addInvestigationNote(context, ref, incident);
  }
}

class HeadSecurityPersonnelPage extends ConsumerWidget {
  const HeadSecurityPersonnelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secSecurityPersonnelTitle,
        subtitle: l10n.secSecurityPersonnelSubtitle,
        itemsAsync: ref.watch(headSecurityStaffProvider),
        onRetry: () => ref.invalidate(headSecurityStaffProvider),
        emptyIcon: Icons.groups_outlined,
        createLabel: l10n.secAssignStaff,
        onCreate: () => _assign(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['fullName', 'name']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['rank', 'dutyAssignment'])} · ${RoleWorkflowKit.pick(i, ['shift', 'status'])}',
      );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secAssignSecurityStaffTitle, fields: [
      ('fullName', l10n.secFullNameLabel),
      ('employeeNumber', l10n.secEmployeeNumberLabel),
      ('rank', l10n.secRankLabel),
      ('contact', l10n.secContactLabel),
      ('dutyAssignment', l10n.secDutyAssignmentLabel),
      ('shift', l10n.secShiftLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).assignStaff({...form, 'status': 'ON_DUTY'});
    ref.invalidate(headSecurityStaffProvider);
    RoleWorkflowKit.snack(context, l10n.secStaffAssigned);
  }
}

class HeadSecurityRostersPage extends ConsumerWidget {
  const HeadSecurityRostersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secDutyRostersTitle,
        subtitle: l10n.secDutyRostersSubtitle,
        itemsAsync: ref.watch(headSecurityRostersProvider),
        onRetry: () => ref.invalidate(headSecurityRostersProvider),
        emptyIcon: Icons.calendar_month_outlined,
        createLabel: l10n.secCreateRoster,
        onCreate: () => _create(context, ref),
        itemTitle: (i) => '${RoleWorkflowKit.pick(i, ['guardName', 'name'])} · ${RoleWorkflowKit.pick(i, ['shift'])}',
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['rosterDate', 'date'])} · ${RoleWorkflowKit.pick(i, ['location', 'patrolArea'])}',
      );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secDutyRosterTitle, fields: [
      ('rosterDate', l10n.dateLabel),
      ('shift', l10n.secShiftLabel),
      ('location', l10n.secLocation),
      ('patrolArea', l10n.secPatrolAreaLabel),
      ('guardName', l10n.secGuardNameLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).createRoster({...form, 'status': 'SCHEDULED'});
    ref.invalidate(headSecurityRostersProvider);
    RoleWorkflowKit.snack(context, l10n.secRosterCreated);
  }
}

class HeadSecurityAccessControlPage extends ConsumerWidget {
  const HeadSecurityAccessControlPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secAccessControlTitle,
        subtitle: l10n.secAccessControlSubtitle,
        itemsAsync: ref.watch(headSecurityAccessLogsProvider),
        onRetry: () => ref.invalidate(headSecurityAccessLogsProvider),
        emptyIcon: Icons.door_front_door_outlined,
        createLabel: l10n.secLogAccess,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['personName', 'name']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['entryPoint', 'direction'])} · ${RoleWorkflowKit.pick(i, ['logTime', 'time'])}',
        trailing: (i) => Chip(
          label: Text((i['authorized'] == false) ? l10n.secDenied : l10n.secOk),
          visualDensity: VisualDensity.compact,
        ),
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secAccessLogTitle, fields: [
      ('entryPoint', l10n.secEntryPointLabel),
      ('personName', l10n.secPersonNameLabel),
      ('personType', l10n.secPersonTypeLabel),
      ('direction', l10n.secEntryExitLabel),
      ('notes', l10n.secNotesLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordAccessLog({
      ...form,
      'authorized': true,
      'logTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(headSecurityAccessLogsProvider);
    RoleWorkflowKit.snack(context, l10n.secAccessLogged);
  }
}

class HeadSecurityVisitorsPage extends ConsumerWidget {
  const HeadSecurityVisitorsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secVisitorManagementTitle,
        subtitle: l10n.secVisitorManagementSubtitle,
        itemsAsync: ref.watch(headSecurityVisitorsProvider),
        onRetry: () => ref.invalidate(headSecurityVisitorsProvider),
        emptyIcon: Icons.badge_outlined,
        createLabel: l10n.secRegisterVisitor,
        onCreate: () => _register(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['visitorName', 'name']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['purpose', 'personVisiting'])} · ${RoleWorkflowKit.pick(i, ['status', 'entryTime'])}',
        trailing: (i) => _visitorTrailing(context, ref, i),
      );
  }

  Widget _visitorTrailing(BuildContext context, WidgetRef ref, Map<String, dynamic> v) {
    final status = (v['status'] as String? ?? '').toUpperCase();
    if (status == 'PENDING') {
      return TextButton(onPressed: () => _approve(context, ref, v), child: Text(context.l10n.hmApprove));
    }
    if (status == 'ON_CAMPUS' && (v['exitTime'] as String?)?.isEmpty != false) {
      return TextButton(onPressed: () => _exit(context, ref, v), child: Text(context.l10n.secExit));
    }
    if (status == 'EXITED') return Chip(label: Text(context.l10n.secExited));
    return const SizedBox.shrink();
  }

  Future<void> _register(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secRegisterVisitorTitle, fields: [
      ('visitorName', l10n.secVisitorNameLabel),
      ('idNumber', l10n.secIdNumberLabel),
      ('phone', l10n.secPhoneLabel),
      ('personVisiting', l10n.secVisitingLabel),
      ('purpose', l10n.secPurposeLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).registerVisitor({...form, 'status': 'PENDING'});
    ref.invalidate(headSecurityVisitorsProvider);
    RoleWorkflowKit.snack(context, l10n.secVisitorRegistered);
  }

  Future<void> _approve(BuildContext context, WidgetRef ref, Map<String, dynamic> v) async {
    await ref.read(headSecurityRepositoryProvider).approveVisitor({
      'id': v['id'],
      'entryTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(headSecurityVisitorsProvider);
    RoleWorkflowKit.snack(context, context.l10n.secVisitorApproved);
  }

  Future<void> _exit(BuildContext context, WidgetRef ref, Map<String, dynamic> v) async {
    await ref.read(headSecurityRepositoryProvider).exitVisitor({
      'id': v['id'],
      'exitTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(headSecurityVisitorsProvider);
    RoleWorkflowKit.snack(context, context.l10n.secVisitorExited);
  }
}

class HeadSecurityVehiclesPage extends ConsumerWidget {
  const HeadSecurityVehiclesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secVehicleLogsTitle,
        subtitle: l10n.secVehicleLogsSubtitle,
        itemsAsync: ref.watch(headSecurityVehiclesProvider),
        onRetry: () => ref.invalidate(headSecurityVehiclesProvider),
        emptyIcon: Icons.directions_car_outlined,
        createLabel: l10n.secRecordVehicle,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['plateNumber', 'driverName']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['vehicleType', 'purpose'])} · ${RoleWorkflowKit.pick(i, ['entryTime', 'status'])}',
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secVehicleEntryTitle, fields: [
      ('plateNumber', l10n.secPlateNumberLabel),
      ('driverName', l10n.secDriverNameLabel),
      ('vehicleType', l10n.secVehicleTypeLabel),
      ('purpose', l10n.secPurposeLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordVehicle({
      ...form,
      'entryTime': DateTime.now().toIso8601String(),
      'status': 'ON_CAMPUS',
    });
    ref.invalidate(headSecurityVehiclesProvider);
    RoleWorkflowKit.snack(context, l10n.secVehicleRecorded);
  }
}

class HeadSecurityIncidentsPage extends ConsumerWidget {
  const HeadSecurityIncidentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secSecurityIncidentsTitle,
        subtitle: l10n.secSecurityIncidentsSubtitle,
        itemsAsync: ref.watch(headSecurityIncidentsProvider),
        onRetry: () => ref.invalidate(headSecurityIncidentsProvider),
        emptyIcon: Icons.report_problem_outlined,
        createLabel: l10n.secReportIncident,
        onCreate: () => _create(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['incidentNumber', 'description'], fallback: l10n.secIncidentFallback),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location', 'incidentCategory'])} · ${RoleWorkflowKit.pick(i, ['status', 'incidentDate'])}',
        onTap: (i) => _incidentActions(context, ref, i),
      );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secSecurityIncidentTitle, fields: [
      ('location', l10n.secLocation),
      ('incidentCategory', l10n.secCategoryLabel),
      ('description', l10n.doDescription),
      ('personsInvolved', l10n.secPersonsInvolvedLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).createIncident({
      ...form,
      'incidentDate': DateTime.now().toIso8601String().split('T').first,
      'incidentTime': DateTime.now().toIso8601String(),
      'status': 'OPEN',
    });
    ref.invalidate(headSecurityIncidentsProvider);
    RoleWorkflowKit.snack(context, l10n.secIncidentReported);
  }
}

class HeadSecurityInvestigationsPage extends ConsumerWidget {
  const HeadSecurityInvestigationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secInvestigationsTitle,
        subtitle: l10n.secInvestigationsSubtitle,
        itemsAsync: ref.watch(headSecurityIncidentsProvider),
        onRetry: () => ref.invalidate(headSecurityIncidentsProvider),
        emptyIcon: Icons.manage_search_outlined,
        filter: (items) => items.where(_isInvestigationIncident).toList(),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['incidentNumber', 'description'], fallback: l10n.secInvestigationFallback),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['incidentCategory', 'location'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
        onTap: (i) => _incidentActions(context, ref, i),
      );
  }
}

class HeadSecurityStudentSafetyPage extends ConsumerWidget {
  const HeadSecurityStudentSafetyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secStudentSafetyTitle,
        subtitle: l10n.secStudentSafetySubtitle,
        itemsAsync: ref.watch(headSecurityIncidentsProvider),
        onRetry: () => ref.invalidate(headSecurityIncidentsProvider),
        emptyIcon: Icons.child_care_outlined,
        createLabel: l10n.secReportAlert,
        onCreate: () => _create(context, ref),
        filter: (items) => items.where(_isStudentSafetyIncident).toList(),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['incidentNumber', 'description'], fallback: l10n.secSafetyAlertFallback),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['incidentCategory', 'location'])} · ${RoleWorkflowKit.pick(i, ['status', 'incidentDate'])}',
        onTap: (i) => _incidentActions(context, ref, i),
      );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secStudentSafetyAlertTitle, fields: [
      ('location', l10n.secLocation),
      ('description', l10n.doDescription),
      ('personsInvolved', l10n.secStudentsInvolvedLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).createIncident({
      ...form,
      'incidentCategory': 'SAFETY',
      'incidentType': 'student',
      'incidentDate': DateTime.now().toIso8601String().split('T').first,
      'incidentTime': DateTime.now().toIso8601String(),
      'status': 'OPEN',
    });
    ref.invalidate(headSecurityIncidentsProvider);
    RoleWorkflowKit.snack(context, l10n.secSafetyAlertReported);
  }
}

class HeadSecurityEmergenciesPage extends ConsumerWidget {
  const HeadSecurityEmergenciesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secEmergenciesTitle,
        subtitle: l10n.secEmergenciesSubtitle,
        itemsAsync: ref.watch(headSecurityEmergenciesProvider),
        onRetry: () => ref.invalidate(headSecurityEmergenciesProvider),
        emptyIcon: Icons.emergency_outlined,
        createLabel: l10n.secRecordEmergency,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['emergencyType', 'location']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['responseTeam', 'actionsTaken'])} · ${RoleWorkflowKit.pick(i, ['status', 'incidentTime'])}',
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secEmergencyRecordTitle, fields: [
      ('emergencyType', l10n.secEmergencyTypeLabel),
      ('location', l10n.secLocation),
      ('responseTeam', l10n.secResponseTeamLabel),
      ('actionsTaken', l10n.secActionsTakenLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordEmergency({
      ...form,
      'incidentTime': DateTime.now().toIso8601String(),
      'status': 'ACTIVE',
    });
    ref.invalidate(headSecurityEmergenciesProvider);
    RoleWorkflowKit.snack(context, l10n.secEmergencyRecorded);
  }
}

class HeadSecurityDrillsPage extends ConsumerWidget {
  const HeadSecurityDrillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secEmergencyDrillsTitle,
        subtitle: l10n.secEmergencyDrillsSubtitle,
        itemsAsync: ref.watch(headSecurityDrillsProvider),
        onRetry: () => ref.invalidate(headSecurityDrillsProvider),
        emptyIcon: Icons.fire_extinguisher_outlined,
        createLabel: l10n.secRecordDrill,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['drillType', 'outcome']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['drillDate', 'participationRate'])} · ${RoleWorkflowKit.pick(i, ['notes'])}',
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secEmergencyDrillTitle, fields: [
      ('drillType', l10n.secDrillTypeLabel),
      ('drillDate', l10n.dateLabel),
      ('participationRate', l10n.secParticipationRateLabel),
      ('outcome', l10n.secOutcomeLabel),
      ('notes', l10n.secNotesLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordDrill(form);
    ref.invalidate(headSecurityDrillsProvider);
    RoleWorkflowKit.snack(context, l10n.secDrillRecorded);
  }
}

class HeadSecurityCctvPage extends ConsumerWidget {
  const HeadSecurityCctvPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secCctvMonitoringTitle,
        subtitle: l10n.secCctvMonitoringSubtitle,
        itemsAsync: ref.watch(headSecurityCctvProvider),
        onRetry: () => ref.invalidate(headSecurityCctvProvider),
        emptyIcon: Icons.videocam_outlined,
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['cameraName', 'name']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location'])} · ${RoleWorkflowKit.pick(i, ['recordingStatus', 'status'])}',
        trailing: (i) => Chip(
          label: Text(RoleWorkflowKit.pick(i, ['status'], fallback: l10n.secUnknown)),
          visualDensity: VisualDensity.compact,
        ),
      );
  }
}

class HeadSecurityPatrolsPage extends ConsumerWidget {
  const HeadSecurityPatrolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secPatrolRecordsTitle,
        subtitle: l10n.secPatrolRecordsSubtitle,
        itemsAsync: ref.watch(headSecurityPatrolsProvider),
        onRetry: () => ref.invalidate(headSecurityPatrolsProvider),
        emptyIcon: Icons.route_outlined,
        createLabel: l10n.secRecordPatrol,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => '${RoleWorkflowKit.pick(i, ['patrolOfficer', 'officer'])} · ${RoleWorkflowKit.pick(i, ['patrolArea', 'area'])}',
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['findings', 'notes'])} · ${RoleWorkflowKit.pick(i, ['patrolTime', 'status'])}',
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secPatrolRecordTitle, fields: [
      ('patrolOfficer', l10n.secPatrolOfficerLabel),
      ('patrolArea', l10n.secPatrolAreaLabel),
      ('findings', l10n.secFindingsLabel),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordPatrol({
      ...form,
      'patrolTime': DateTime.now().toIso8601String(),
      'status': 'COMPLETED',
    });
    ref.invalidate(headSecurityPatrolsProvider);
    RoleWorkflowKit.snack(context, l10n.secPatrolRecorded);
  }
}

class HeadSecurityLostFoundPage extends ConsumerWidget {
  const HeadSecurityLostFoundPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secLostFoundTitle,
        subtitle: l10n.secLostFoundSubtitle,
        itemsAsync: ref.watch(headSecurityLostFoundProvider),
        onRetry: () => ref.invalidate(headSecurityLostFoundProvider),
        emptyIcon: Icons.search_outlined,
        createLabel: l10n.secRecordItem,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['description', 'itemType']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['foundLocation', 'recordDate'])} · ${RoleWorkflowKit.pick(i, ['status', 'claimedBy'])}',
      );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(context, title: l10n.secLostFoundItemTitle, fields: [
      ('itemType', l10n.secLostFoundTypeLabel),
      ('description', l10n.doDescription),
      ('foundLocation', l10n.secLocation),
    ]);
    if (form == null) return;
    await ref.read(headSecurityRepositoryProvider).recordLostFound({
      ...form,
      'recordDate': DateTime.now().toIso8601String().split('T').first,
      'status': 'UNCLAIMED',
    });
    ref.invalidate(headSecurityLostFoundProvider);
    RoleWorkflowKit.snack(context, l10n.secItemRecorded);
  }
}

class HeadSecurityEquipmentPage extends ConsumerWidget {
  const HeadSecurityEquipmentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secSecurityEquipmentTitle,
        subtitle: l10n.secSecurityEquipmentSubtitle,
        itemsAsync: ref.watch(headSecurityEquipmentProvider),
        onRetry: () => ref.invalidate(headSecurityEquipmentProvider),
        emptyIcon: Icons.build_outlined,
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['equipmentName', 'name']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['equipmentType', 'assignedTo'])} · ${RoleWorkflowKit.pick(i, ['status'])}',
      );
  }
}

class HeadSecurityCommunicationsPage extends ConsumerWidget {
  const HeadSecurityCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
        title: l10n.secCommunicationsTitle,
        subtitle: l10n.secCommunicationsSubtitle,
        itemsAsync: ref.watch(headSecurityCommunicationsProvider),
        onRetry: () => ref.invalidate(headSecurityCommunicationsProvider),
        emptyIcon: Icons.campaign_outlined,
        createLabel: l10n.secSendAlert,
        onCreate: () => _send(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'recipient']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['message'])} · ${RoleWorkflowKit.pick(i, ['communicationType', 'sentDate'])}',
      );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sent = await showCommunicationSendDialog(
      context,
      title: l10n.secSecurityCommunicationTitle,
      showEveryoneOption: true,
      onSent: () => ref.invalidate(headSecurityCommunicationsProvider),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, l10n.secCommunicationSent);
  }
}

class HeadSecurityReportsPage extends ConsumerWidget {
  const HeadSecurityReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reportsAsync = ref.watch(headSecurityReportsProvider);
    final summaryAsync = reportsAsync.whenData((data) {
      final daily = data['dailySecurityReport'] as Map<String, dynamic>? ?? {};
      return <String, dynamic>{
        'incidents': daily['incidents'] ?? 0,
        'visitors': daily['visitors'] ?? 0,
        'patrols': daily['patrols'] ?? 0,
        'summary': l10n.secDailySecuritySnapshotSummary,
        ...data,
      };
    });
    return RoleWorkflowKit.summaryPage(
      title: l10n.secSecurityReportsTitle,
      subtitle: l10n.secSecurityReportsSubtitle,
      dataAsync: summaryAsync,
      onRetry: () => ref.invalidate(headSecurityReportsProvider),
      onRefresh: () => ref.invalidate(headSecurityReportsProvider),
      emptyIcon: Icons.assessment_outlined,
      kpiKeys: [
        (l10n.secIncidentsKpi, 'incidents'),
        (l10n.secVisitorsKpi, 'visitors'),
        (l10n.secPatrolsKpi, 'patrols'),
      ],
    );
  }
}
