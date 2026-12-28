import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/head_driver/data/head_driver_repository.dart';
import 'package:school_erp_app/src/features/head_driver/providers/head_driver_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadDriverFuelPage extends ConsumerWidget {
  const HeadDriverFuelPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverFuelProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModFuelTitle,
      subtitle: l10n.hdFuelPageSubtitle,
      showBack: true,
      actions: [FilledButton(onPressed: () => _record(context, ref), child: Text(l10n.hdRecordPurchase))],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final f = items[i];
            return Card(
              child: ListTile(
                title: Text('${f['vehiclePlate']} — ${f['purchaseDate']}'),
                subtitle: Text(l10n.hdFuelRecordDetail('${f['litres']}', '${f['costTzs']}', '${f['mileage']}')),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await ref.read(headDriverRepositoryProvider).recordFuel({
      'vehiclePlate': 'T 123 ABC',
      'purchaseDate': DateTime.now().toIso8601String().split('T').first,
      'litres': 75,
      'costTzs': 225000,
      'mileage': 98500,
    });
    ref.invalidate(headDriverFuelProvider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.hdFuelRecordSaved)));
  }
}

class HeadDriverIncidentsPage extends ConsumerWidget {
  const HeadDriverIncidentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverIncidentsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModIncidentsTitle,
      subtitle: l10n.hdIncidentsPageSubtitle,
      showBack: true,
      actions: [FilledButton(onPressed: () => _record(context, ref), child: Text(l10n.hdRecordIncident))],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final inc = items[i];
            return Card(
              child: ListTile(
                title: Text('${inc['incidentType']} — ${inc['vehiclePlate']}'),
                subtitle: Text(
                  l10n.hdIncidentDetail(
                    '${inc['incidentDate']}',
                    '${inc['incidentTime']}',
                    '${inc['driverName']}',
                    '${inc['description']}',
                    '${inc['correctiveAction']}',
                  ),
                ),
                isThreeLine: true,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    await ref.read(headDriverRepositoryProvider).recordIncident({
      'incidentDate': DateTime.now().toIso8601String().split('T').first,
      'incidentTime': '08:00',
      'vehiclePlate': 'T 456 DEF',
      'driverName': 'Peter Komba',
      'incidentType': 'BREAKDOWN',
      'description': 'Minor engine fault — replaced fuse',
      'correctiveAction': 'Vehicle cleared after repair',
    });
    ref.invalidate(headDriverIncidentsProvider);
  }
}

class HeadDriverCompliancePage extends ConsumerWidget {
  const HeadDriverCompliancePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverComplianceProvider);
    return ErpPageScaffold(
      title: l10n.hdModComplianceTitle,
      subtitle: l10n.hdCompliancePageSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (data) => ErpSectionCard(
          title: l10n.hdComplianceStatus,
          child: Column(children: [
            _Row(l10n.hdInspectionsDue, '${data['vehicleInspectionsDue'] ?? 0}'),
            _Row(l10n.hdInsuranceExpiring, '${data['insuranceExpiring'] ?? 0}'),
            _Row(l10n.hdRoadLicenseExpiring, '${data['licenseExpiring'] ?? 0}'),
            _Row(l10n.hdDriverLicenseExpiring, '${data['driverLicenseExpiring'] ?? 0}'),
          ]),
        ),
      ),
    );
  }
}

class HeadDriverReportsPage extends ConsumerWidget {
  const HeadDriverReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverReportsProvider);
    return ErpPageScaffold(
      title: l10n.hdModReportsTitle,
      subtitle: l10n.hdReportsPageSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (data) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ErpSectionCard(title: l10n.hdVehicleReports, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Row(
              l10n.hdUtilization,
              l10n.hdUtilizationValue(
                '${(data['vehicleUtilization'] as Map?)?['active'] ?? '—'}',
                '${(data['vehicleUtilization'] as Map?)?['total'] ?? '—'}',
              ),
            ),
            _Row(l10n.hdMaintenanceRecords, '${(data['maintenanceReport'] as Map?)?['records'] ?? '—'}'),
            _Row(l10n.hdFuelCostTzs, '${(data['fuelConsumption'] as Map?)?['totalCostTzs'] ?? '—'}'),
          ])),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(title: l10n.hdDriverReports, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Row(l10n.hdActiveDrivers, '${(data['driverAssignmentReport'] as Map?)?['activeDrivers'] ?? '—'}'),
            for (final d in (data['driverLicenseExpiry'] as List<dynamic>? ?? []).take(3))
              Text(l10n.hdLicenseExpiry('${(d as Map)['name']}', '${d['expiry']}')),
          ])),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(title: l10n.hdRouteReports, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final r in (data['routeUsage'] as List<dynamic>? ?? []))
              _Row('${(r as Map)['name']}', l10n.hdOccupancyRate('${r['occupancyRate']}')),
          ])),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.hdStudentTransportSection,
            child: Text(
              l10n.hdTransportEnrollment(
                '${(data['transportEnrollment'] as Map?)?['activeStudents'] ?? '—'}',
                '${(data['studentRouteList'] as List?)?.length ?? 0}',
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class HeadDriverCommunicationPage extends ConsumerWidget {
  const HeadDriverCommunicationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hdModCommunicationTitle,
      subtitle: l10n.hdCommunicationPageSubtitle,
      showBack: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ErpSectionCard(
          title: l10n.hmSendMessage,
          child: CommunicationSendCard(defaultChannel: 'SMS'),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: l10n.hdModCommunicationTitle,
          child: Column(children: [
        ListTile(
          leading: const Icon(Icons.sms_outlined),
          title: Text(l10n.hdRouteDelayAlert),
          subtitle: Text(l10n.hdRouteDelayAlertSubtitle),
          onTap: () => _send(context, ref, audienceType: 'PARENT', subject: 'Route delay', message: 'Ubungo Route running 15 minutes late.', channel: 'SMS'),
        ),
        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: Text(l10n.hdBreakdownNotice),
          subtitle: Text(l10n.hdBreakdownNoticeSubtitle),
          onTap: () => _send(context, ref, audienceType: 'STAFF', targetScope: 'ROLE', targetRoles: const ['administration'], subject: 'Breakdown', message: 'T 789 GHI under maintenance.', channel: 'EMAIL'),
        ),
        ListTile(
          leading: const Icon(Icons.phone_android_outlined),
          title: Text(l10n.hdDriverAssignmentNotice),
          subtitle: Text(l10n.hdDriverAssignmentNoticeSubtitle),
          onTap: () => _send(context, ref, audienceType: 'STAFF', targetScope: 'ROLE', targetRoles: const ['driver', 'headDriver'], subject: 'Assignment', message: 'Report for morning routes by 6:00 AM.', channel: 'APP'),
        ),
          ]),
        ),
      ]),
    );
  }

  Future<void> _send(
    BuildContext context,
    WidgetRef ref, {
    required String audienceType,
    String targetScope = 'ALL',
    List<String> targetRoles = const [],
    required String subject,
    required String message,
    required String channel,
  }) async {
    final l10n = context.l10n;
    try {
      await ref.read(communicationCenterRepositoryProvider).sendMessage({
        'subject': subject,
        'message': message,
        'channel': channel,
        'audienceType': audienceType,
        'targetScope': targetScope,
        if (targetRoles.isNotEmpty) 'targetRoles': targetRoles,
      });
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.hdNoticeSentVia(channel))));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    }
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.w600))]));
}
