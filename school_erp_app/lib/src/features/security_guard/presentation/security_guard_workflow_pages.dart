import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/security_guard/data/security_guard_repository.dart';
import 'package:school_erp_app/src/features/security_guard/providers/security_guard_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

String _secStatusLabel(BuildContext context, String status) {
  switch (status.toUpperCase()) {
    case 'EXITED':
      return context.l10n.secStatusExited;
    case 'RETURNED':
      return context.l10n.secStatusReturned;
    case 'RESOLVED':
      return context.l10n.secStatusResolved;
    case 'RESPONDED':
      return context.l10n.secStatusResponded;
    case 'OPEN':
      return context.l10n.secStatusOpen;
    case 'MISSING':
      return context.l10n.secStatusMissing;
    case 'OK':
      return context.l10n.secStatusOk;
    default:
      return status;
  }
}

class SecurityGuardVisitorsPage extends ConsumerWidget {
  const SecurityGuardVisitorsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitorsAsync = ref.watch(securityGuardVisitorsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.secVisitorsTitle,
      subtitle: context.l10n.secVisitorsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _checkIn(context, ref),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: Text(context.l10n.secCheckIn),
        ),
      ],
      child: visitorsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.secNoVisitorsToday,
              message: context.l10n.secNoVisitorsTodayMessage,
              icon: Icons.groups_outlined,
              action: FilledButton(onPressed: () => _checkIn(context, ref), child: Text(context.l10n.secCheckIn)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final v = items[i];
              final exited = (v['exitTime'] as String?)?.isNotEmpty == true;
              return Card(
                child: ListTile(
                  title: Text(v['visitorName'] as String? ?? v['name'] as String? ?? context.l10n.secVisitorFallback),
                  subtitle: Text(
                    '${v['purpose'] ?? ''} · ${context.l10n.secInLabel}: ${v['entryTime'] ?? v['checkInTime'] ?? context.l10n.secDash}',
                  ),
                  trailing: exited
                      ? Chip(label: Text(context.l10n.secStatusExited))
                      : TextButton(onPressed: () => _exit(context, ref, v), child: Text(context.l10n.secMarkExit)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _checkIn(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final purposeCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.secVisitorCheckIn),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.secFullName)),
            TextField(controller: idCtrl, decoration: InputDecoration(labelText: context.l10n.secIdOrPhone)),
            TextField(controller: purposeCtrl, decoration: InputDecoration(labelText: context.l10n.secPurposeOfVisit)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.secCheckIn)),
        ],
      ),
    );
    if (saved != true) return;
    await ref.read(securityGuardRepositoryProvider).registerVisitor({
      'visitorName': nameCtrl.text.trim(),
      'idNumber': idCtrl.text.trim(),
      'purpose': purposeCtrl.text.trim(),
      'entryTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(securityGuardVisitorsProvider);
  }

  Future<void> _exit(BuildContext context, WidgetRef ref, Map<String, dynamic> v) async {
    await ref.read(securityGuardRepositoryProvider).exitVisitor({
      'visitorId': v['id'],
      'exitTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(securityGuardVisitorsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.secVisitorMarkedExited)));
    }
  }
}

class SecurityGuardStudentExitsPage extends ConsumerWidget {
  const SecurityGuardStudentExitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exitsAsync = ref.watch(securityGuardStudentExitsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.secStudentExitsTitle,
      subtitle: context.l10n.secStudentExitsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _recordExit(context, ref),
          icon: const Icon(Icons.exit_to_app, size: 18),
          label: Text(context.l10n.secRecordExit),
        ),
      ],
      child: exitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.secNoStudentExits,
              message: context.l10n.secNoStudentExitsMessage,
              icon: Icons.door_front_door_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final e = items[i];
              final returned = (e['returnTime'] as String?)?.isNotEmpty == true;
              return Card(
                child: ListTile(
                  title: Text(e['studentName'] as String? ?? context.l10n.studentLabel),
                  subtitle: Text('${e['reason'] ?? ''} · ${context.l10n.secOutLabel}: ${e['exitTime'] ?? context.l10n.secDash}'),
                  trailing: returned
                      ? Chip(label: Text(context.l10n.secStatusReturned))
                      : TextButton(onPressed: () => _recordReturn(context, ref, e), child: Text(context.l10n.secReturnedAction)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _recordExit(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.secStudentExitDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.secStudentName)),
            TextField(controller: reasonCtrl, decoration: InputDecoration(labelText: context.l10n.reasonLabel)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.secRecord)),
        ],
      ),
    );
    if (saved != true) return;
    await ref.read(securityGuardRepositoryProvider).recordStudentExit({
      'studentName': nameCtrl.text.trim(),
      'reason': reasonCtrl.text.trim(),
      'exitTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(securityGuardStudentExitsProvider);
  }

  Future<void> _recordReturn(BuildContext context, WidgetRef ref, Map<String, dynamic> e) async {
    await ref.read(securityGuardRepositoryProvider).recordStudentReturn({
      'exitId': e['id'],
      'returnTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(securityGuardStudentExitsProvider);
  }
}

class SecurityGuardDutyPage extends ConsumerWidget {
  const SecurityGuardDutyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.summaryPage(
        title: context.l10n.secDutyRosterTitle,
        subtitle: context.l10n.secDutyRosterSubtitle,
        dataAsync: ref.watch(securityGuardDutyProvider),
        onRetry: () => ref.invalidate(securityGuardDutyProvider),
        onRefresh: () => ref.invalidate(securityGuardDutyProvider),
        emptyIcon: Icons.schedule_outlined,
      );
}

class SecurityGuardVehiclesPage extends ConsumerWidget {
  const SecurityGuardVehiclesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secVehiclesTitle,
        subtitle: context.l10n.secVehiclesSubtitle,
        itemsAsync: ref.watch(securityGuardVehiclesProvider),
        onRetry: () => ref.invalidate(securityGuardVehiclesProvider),
        emptyIcon: Icons.directions_car_outlined,
        createLabel: context.l10n.secLogEntry,
        onCreate: () => _recordEntry(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['plateNumber', 'vehicleReg', 'registration']),
        itemSubtitle:
            (i) => '${RoleWorkflowKit.pick(i, ['driverName', 'driver'])} · ${context.l10n.secInLabel}: ${RoleWorkflowKit.pick(i, ['entryTime', 'checkInTime'])}',
        trailing: (i) => (i['exitTime'] as String?)?.isNotEmpty == true
            ? Chip(label: Text(context.l10n.secStatusExited))
            : TextButton(onPressed: () => _recordExit(context, ref, i), child: Text(context.l10n.secExitAction)),
      );

  Future<void> _recordEntry(BuildContext context, WidgetRef ref) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secVehicleEntry, fields: [
      ('plateNumber', context.l10n.secPlateNumber),
      ('driverName', context.l10n.secDriverName),
      ('purpose', context.l10n.secPurpose),
    ]);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).recordVehicleEntry({...form, 'entryTime': DateTime.now().toIso8601String()});
    ref.invalidate(securityGuardVehiclesProvider);
    RoleWorkflowKit.snack(context, context.l10n.secVehicleLoggedIn);
  }

  Future<void> _recordExit(BuildContext context, WidgetRef ref, Map<String, dynamic> vehicle) async {
    await ref.read(securityGuardRepositoryProvider).recordVehicleExit({
      'vehicleId': vehicle['id'],
      'exitTime': DateTime.now().toIso8601String(),
    });
    ref.invalidate(securityGuardVehiclesProvider);
    RoleWorkflowKit.snack(context, context.l10n.secVehicleMarkedExited);
  }
}

class SecurityGuardPatrolsPage extends ConsumerWidget {
  const SecurityGuardPatrolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secPatrolsTitle,
        subtitle: context.l10n.secPatrolsSubtitle,
        itemsAsync: ref.watch(securityGuardPatrolsProvider),
        onRetry: () => ref.invalidate(securityGuardPatrolsProvider),
        emptyIcon: Icons.route_outlined,
        createLabel: context.l10n.secRecordPatrol,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['route', 'checkpoint', 'area']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['guardName', 'officer'])} · ${RoleWorkflowKit.pick(i, ['completedAt', 'time'])}',
      );

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secPatrolRecord, fields: [
      ('route', context.l10n.secRouteOrArea),
      ('checkpoint', context.l10n.secCheckpoint),
      ('notes', context.l10n.notesLabel),
    ]);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).recordPatrol({...form, 'completedAt': DateTime.now().toIso8601String()});
    ref.invalidate(securityGuardPatrolsProvider);
    RoleWorkflowKit.snack(context, context.l10n.secPatrolRecorded);
  }
}

class SecurityGuardIncidentsPage extends ConsumerWidget {
  const SecurityGuardIncidentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secIncidentsTitle,
        subtitle: context.l10n.secIncidentsSubtitle,
        itemsAsync: ref.watch(securityGuardIncidentsProvider),
        onRetry: () => ref.invalidate(securityGuardIncidentsProvider),
        emptyIcon: Icons.report_problem_outlined,
        createLabel: context.l10n.secReportIncident,
        onCreate: () => _report(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'incidentType', 'type']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location', 'area'])} · ${RoleWorkflowKit.pick(i, ['reportedAt', 'time'])}',
        trailing:
            (i) => Chip(label: Text(_secStatusLabel(context, RoleWorkflowKit.pick(i, ['severity', 'status'], fallback: 'OPEN')))),
      );

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secIncidentReport, fields: [
      ('title', context.l10n.titleLabel),
      ('location', context.l10n.secLocation),
      ('description', context.l10n.secDescription),
      ('severity', context.l10n.secSeverityHint),
    ]);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).reportIncident({...form, 'reportedAt': DateTime.now().toIso8601String()});
    ref.invalidate(securityGuardIncidentsProvider);
    RoleWorkflowKit.snack(context, context.l10n.secIncidentReported);
  }
}

class SecurityGuardEmergenciesPage extends ConsumerWidget {
  const SecurityGuardEmergenciesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secEmergenciesTitle,
        subtitle: context.l10n.secEmergenciesSubtitle,
        itemsAsync: ref.watch(securityGuardEmergenciesProvider),
        onRetry: () => ref.invalidate(securityGuardEmergenciesProvider),
        emptyIcon: Icons.emergency_outlined,
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'type', 'alertType']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location', 'area'])} · ${RoleWorkflowKit.pick(i, ['status', 'triggeredAt'])}',
        trailing: (i) => (i['status'] as String? ?? '').toUpperCase() == 'RESOLVED'
            ? Chip(label: Text(context.l10n.secStatusResolved))
            : TextButton(onPressed: () => _respond(context, ref, i), child: Text(context.l10n.secRespond)),
      );

  Future<void> _respond(BuildContext context, WidgetRef ref, Map<String, dynamic> emergency) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secEmergencyResponse, fields: [
      ('response', context.l10n.secResponseAction),
      ('notes', context.l10n.notesLabel),
    ], submitLabel: context.l10n.secMarkResponded);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).respondEmergency({
      'emergencyId': emergency['id'],
      ...form,
      'status': 'RESPONDED',
    });
    ref.invalidate(securityGuardEmergenciesProvider);
    RoleWorkflowKit.snack(context, context.l10n.secResponseLogged);
  }
}

class SecurityGuardMissingStudentsPage extends ConsumerWidget {
  const SecurityGuardMissingStudentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secMissingStudentsTitle,
        subtitle: context.l10n.secMissingStudentsSubtitle,
        itemsAsync: ref.watch(securityGuardMissingStudentsProvider),
        onRetry: () => ref.invalidate(securityGuardMissingStudentsProvider),
        emptyIcon: Icons.person_search_outlined,
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
        itemSubtitle:
            (i) => '${RoleWorkflowKit.pick(i, ['className', 'class'])} · ${context.l10n.secLastSeenLabel}: ${RoleWorkflowKit.pick(i, ['lastSeen', 'lastSeenAt'])}',
        trailing: (i) => Chip(label: Text(_secStatusLabel(context, RoleWorkflowKit.pick(i, ['status'], fallback: 'MISSING')))),
      );
}

class SecurityGuardLostFoundPage extends ConsumerWidget {
  const SecurityGuardLostFoundPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secLostFoundTitle,
        subtitle: context.l10n.secLostFoundSubtitle,
        itemsAsync: ref.watch(securityGuardLostFoundProvider),
        onRetry: () => ref.invalidate(securityGuardLostFoundProvider),
        emptyIcon: Icons.inventory_2_outlined,
        createLabel: context.l10n.secLogItem,
        onCreate: () => _record(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['itemName', 'description', 'title']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location', 'type'])} · ${RoleWorkflowKit.pick(i, ['reportedAt', 'date'])}',
        trailing: (i) => (i['returned'] == true || (i['status'] as String? ?? '').toUpperCase() == 'RETURNED')
            ? Chip(label: Text(context.l10n.secStatusReturned))
            : TextButton(onPressed: () => _returnItem(context, ref, i), child: Text(context.l10n.secReturnedAction)),
      );

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secLostFoundItem, fields: [
      ('itemName', context.l10n.secItemDescription),
      ('location', context.l10n.secLocationFoundLost),
      ('type', context.l10n.secLostFoundTypeHint),
    ]);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).recordLostFound({...form, 'reportedAt': DateTime.now().toIso8601String()});
    ref.invalidate(securityGuardLostFoundProvider);
    RoleWorkflowKit.snack(context, context.l10n.secItemLogged);
  }

  Future<void> _returnItem(BuildContext context, WidgetRef ref, Map<String, dynamic> item) async {
    await ref.read(securityGuardRepositoryProvider).returnLostFound({'itemId': item['id'], 'returnedAt': DateTime.now().toIso8601String()});
    ref.invalidate(securityGuardLostFoundProvider);
    RoleWorkflowKit.snack(context, context.l10n.secItemMarkedReturned);
  }
}

class SecurityGuardEquipmentPage extends ConsumerWidget {
  const SecurityGuardEquipmentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secEquipmentTitle,
        subtitle: context.l10n.secEquipmentSubtitle,
        itemsAsync: ref.watch(securityGuardEquipmentProvider),
        onRetry: () => ref.invalidate(securityGuardEquipmentProvider),
        emptyIcon: Icons.build_outlined,
        createLabel: context.l10n.secReportIssue,
        onCreate: () => _report(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['name', 'equipmentName', 'title']),
        itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['location', 'area'])} · ${RoleWorkflowKit.pick(i, ['status', 'condition'])}',
        trailing: (i) => Chip(label: Text(_secStatusLabel(context, RoleWorkflowKit.pick(i, ['status', 'condition'], fallback: 'OK')))),
      );

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final form = await RoleWorkflowKit.formDialog(context, title: context.l10n.secEquipmentIssue, fields: [
      ('name', context.l10n.secEquipmentName),
      ('location', context.l10n.secLocation),
      ('issue', context.l10n.secIssueDescription),
    ]);
    if (form == null) return;
    await ref.read(securityGuardRepositoryProvider).reportEquipmentIssue(form);
    ref.invalidate(securityGuardEquipmentProvider);
    RoleWorkflowKit.snack(context, context.l10n.secIssueReported);
  }
}

class SecurityGuardCommunicationsPage extends ConsumerWidget {
  const SecurityGuardCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.listPage(
        title: context.l10n.secCommunicationsTitle,
        subtitle: context.l10n.secCommunicationsSubtitle,
        itemsAsync: ref.watch(securityGuardCommunicationsProvider),
        onRetry: () => ref.invalidate(securityGuardCommunicationsProvider),
        emptyIcon: Icons.radio_outlined,
        createLabel: context.l10n.secSendAlert,
        onCreate: () => _send(context, ref),
        itemTitle: (i) => RoleWorkflowKit.pick(i, ['subject', 'title', 'alertType']),
        itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['message', 'sentAt']),
      );

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final sent = await showCommunicationSendDialog(
      context,
      title: context.l10n.secSecurityAlert,
      showEveryoneOption: true,
      onSent: () => ref.invalidate(securityGuardCommunicationsProvider),
    );
    if (sent == true && context.mounted) RoleWorkflowKit.snack(context, context.l10n.secAlertSent);
  }
}

class SecurityGuardReportsPage extends ConsumerWidget {
  const SecurityGuardReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RoleWorkflowKit.summaryPage(
        title: context.l10n.secReportsTitle,
        subtitle: context.l10n.secReportsSubtitle,
        dataAsync: ref.watch(securityGuardReportsProvider),
        onRetry: () => ref.invalidate(securityGuardReportsProvider),
        onRefresh: () => ref.invalidate(securityGuardReportsProvider),
        emptyIcon: Icons.assessment_outlined,
      );
}
