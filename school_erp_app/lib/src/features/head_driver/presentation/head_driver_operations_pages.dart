import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_driver/data/head_driver_repository.dart';
import 'package:school_erp_app/src/features/head_driver/providers/head_driver_provider.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_driving_license.dart';
import 'package:school_erp_app/src/shared/widgets/erp_driving_license_display.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadDriverVehiclesPage extends ConsumerWidget {
  const HeadDriverVehiclesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverVehiclesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModVehiclesTitle,
      subtitle: l10n.hdVehiclesPageSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final v = items[i];
            final status = v['status'] as String? ?? '';
            return Card(
              child: ListTile(
                leading: const Icon(Icons.directions_bus_outlined),
                title: Text('${v['plateNumber']} — ${v['model']}'),
                subtitle: Text(
                  l10n.hdVehicleListSubtitle(
                    v['vehicleType'] as String? ?? '',
                    '${v['capacity']}',
                    '${v['year']}',
                    '${v['insuranceExpiry'] ?? '—'}',
                    '${v['licenseExpiry'] ?? '—'}',
                  ),
                ),
                isThreeLine: true,
                trailing: Chip(label: Text(status.replaceAll('_', ' ')), backgroundColor: _statusColor(status).withValues(alpha: 0.15)),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _statusColor(String s) => switch (s) {
        'ACTIVE' => AppColors.success,
        'UNDER_MAINTENANCE' => AppColors.warning,
        'OUT_OF_SERVICE' => AppColors.danger,
        'RESERVED' => AppColors.info,
        _ => AppColors.info,
      };
}

class HeadDriverMaintenancePage extends ConsumerWidget {
  const HeadDriverMaintenancePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverMaintenanceProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModMaintenanceTitle,
      subtitle: l10n.hdMaintenancePageSubtitle,
      showBack: true,
      actions: [FilledButton.icon(onPressed: () => _record(context, ref), icon: const Icon(Icons.add, size: 18), label: Text(l10n.hdRecordService))],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => items.isEmpty
            ? ErpEmptyState(title: l10n.hdNoMaintenanceRecords, message: l10n.hdNoMaintenanceMessage, icon: Icons.build_outlined)
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final m = items[i];
                  return Card(
                    child: ListTile(
                      title: Text('${m['plateNumber']} — ${m['serviceType']}'),
                      subtitle: Text(
                        l10n.hdMaintenanceListSubtitle(
                          '${m['serviceDate']}',
                          '${m['mileage']}',
                          '${m['repairDetails']}',
                          '${m['cost']}',
                          '${m['serviceProvider']}',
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
    final l10n = context.l10n;
    final plateCtrl = TextEditingController(text: 'T 123 ABC');
    final detailsCtrl = TextEditingController();
    var serviceType = 'PREVENTIVE';
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.hdRecordMaintenanceTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: plateCtrl, decoration: InputDecoration(labelText: l10n.hdVehiclePlateLabel)),
            DropdownButtonFormField<String>(
              initialValue: serviceType,
              decoration: InputDecoration(labelText: l10n.hdServiceTypeLabel),
              items: [
                DropdownMenuItem(value: 'PREVENTIVE', child: Text(l10n.hdServicePreventive)),
                DropdownMenuItem(value: 'BREAKDOWN', child: Text(l10n.hdServiceBreakdown)),
                DropdownMenuItem(value: 'INSPECTION', child: Text(l10n.hdServiceInspection)),
              ],
              onChanged: (v) => serviceType = v ?? serviceType,
            ),
            TextField(controller: detailsCtrl, decoration: InputDecoration(labelText: l10n.hdRepairDetailsLabel), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
        ],
      ),
    );
    if (saved != true) return;
    await ref.read(headDriverRepositoryProvider).createMaintenance({
      'vehicleId': 'veh-1',
      'plateNumber': plateCtrl.text.trim(),
      'serviceDate': DateTime.now().toIso8601String().split('T').first,
      'mileage': 99000,
      'serviceType': serviceType,
      'repairDetails': detailsCtrl.text.trim(),
      'cost': 500000,
      'serviceProvider': 'Dar Auto Works',
    });
    ref.invalidate(headDriverMaintenanceProvider);
    ref.invalidate(headDriverDashboardProvider);
  }
}

class HeadDriverDriversPage extends ConsumerWidget {
  const HeadDriverDriversPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverDriversProvider);
    final vehiclesAsync = ref.watch(headDriverVehiclesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModDriversTitle,
      subtitle: l10n.hdDriversPageSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
              child: Material(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.drivingLicenseFormatHint,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: items.length,
                itemBuilder: (_, i) {
            final d = items[i];
            final expiring = _isExpiringSoon(d['licenseExpiry'] as String? ?? '');
            final licenseNumber = d['licenseNumber'] as String? ?? '';
            final licenseValid = TanzanianDrivingLicense.isValid(licenseNumber);
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                onTap: () => _assign(context, ref, d, vehiclesAsync.value ?? []),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d['fullName'] as String? ?? '',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                Text(
                                  '${d['employeeNumber']}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (expiring)
                            const Icon(Icons.warning_amber, color: AppColors.warning),
                          if (!licenseValid && licenseNumber.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: AppSpacing.sm),
                              child: Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 20),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ErpDrivingLicenseDisplay(
                        licenseNumber: licenseNumber,
                        label: l10n.hdDriverLicenseLabel,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.hdDriverExpiresOn('${d['licenseExpiry'] ?? '—'}'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if ('${d['phone']}'.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text('${d['phone']}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
              ),
            );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isExpiringSoon(String date) {
    final exp = DateTime.tryParse(date);
    if (exp == null) return false;
    return exp.difference(DateTime.now()).inDays < 60;
  }

  Future<void> _assign(BuildContext context, WidgetRef ref, Map<String, dynamic> driver, List<Map<String, dynamic>> vehicles) async {
    if (vehicles.isEmpty) return;
    final l10n = context.l10n;
    final licenseNumber = driver['licenseNumber'] as String? ?? '';
    final licenseValid = TanzanianDrivingLicense.isValid(licenseNumber);
    var vehicleId = vehicles.first['id'] as String? ?? '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.hdAssignDriverTitle('${driver['fullName']}')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: Theme.of(ctx).colorScheme.primaryContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(l10n.drivingLicenseFormatHint, style: Theme.of(ctx).textTheme.bodySmall),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ErpDrivingLicenseDisplay(
              licenseNumber: licenseNumber,
              label: l10n.hdDriverLicenseLabel,
            ),
            if (!licenseValid) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.hdDriverLicenseUpdateHint,
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Theme.of(ctx).colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<String>(
              initialValue: vehicleId,
              decoration: InputDecoration(labelText: l10n.hdVehicleLabel),
              items: [for (final v in vehicles) DropdownMenuItem(value: v['id'] as String?, child: Text(v['plateNumber'] as String? ?? ''))],
              onChanged: (v) => vehicleId = v ?? vehicleId,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: licenseValid ? () => Navigator.pop(ctx, true) : null,
            child: Text(l10n.hdAssign),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(headDriverRepositoryProvider).assignDriver({'driverId': driver['id'], 'vehicleId': vehicleId});
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.hdDriverAssignedSnack)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    }
  }
}

class HeadDriverRoutesPage extends ConsumerWidget {
  const HeadDriverRoutesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverRoutesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModRoutesTitle,
      subtitle: l10n.hdRoutesPageSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final r = items[i];
            final pickups = (r['pickupLocations'] as List<dynamic>? ?? []).join(', ');
            return Card(
              child: ListTile(
                title: Text(r['name'] as String? ?? ''),
                subtitle: Text(
                  '${l10n.hdPickupsLabel(pickups)}\n${l10n.hdRouteDetail('${r['dropOffLocation']}', '${r['distanceKm']}', '${r['estimatedMinutes']}', '${r['occupancyRate']}')}',
                ),
                isThreeLine: true,
                trailing: TextButton(onPressed: () => context.go('/head-driver/students'), child: Text(l10n.hdPassengers)),
              ),
            );
          },
        ),
      ),
    );
  }
}

class HeadDriverStudentsPage extends ConsumerWidget {
  const HeadDriverStudentsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverStudentsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModStudentsTitle,
      subtitle: l10n.hdStudentsPageSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonal(onPressed: () => _showPassengerList(context, ref), child: Text(l10n.hdPassengerList)),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final s = items[i];
            return Card(
              child: ListTile(
                title: Text(s['studentName'] as String? ?? ''),
                subtitle: Text('${s['routeName']}\n${l10n.hdStudentRouteDetail('${s['pickupPoint']}', '${s['dropOffPoint']}')}'),
                isThreeLine: true,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showPassengerList(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final items = await ref.read(headDriverStudentsProvider.future);
    final byRoute = <String, List<Map<String, dynamic>>>{};
    for (final s in items) {
      final route = s['routeName'] as String? ?? l10n.hdUnknownRoute;
      byRoute.putIfAbsent(route, () => []).add(s);
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.hdRoutePassengerLists),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in byRoute.entries) ...[
                  Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                  for (final s in e.value) Text(l10n.hdPassengerListItem('${s['studentName']}', '${s['pickupPoint']}')),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.hdClose))],
      ),
    );
  }
}

class HeadDriverTripsPage extends ConsumerWidget {
  const HeadDriverTripsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headDriverTripsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hdModTripsTitle,
      subtitle: l10n.hdTripsPageSubtitle,
      showBack: true,
      actions: [FilledButton(onPressed: () => _recordDelay(context, ref), child: Text(l10n.hdRecordDelay))],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) {
            final t = items[i];
            final delay = t['delayMinutes'] != null ? l10n.hdTripDelaySuffix('${t['delayMinutes']}') : '';
            return Card(
              child: ListTile(
                leading: Icon(t['status'] == 'COMPLETED' ? Icons.check_circle_outline : Icons.schedule, color: t['status'] == 'COMPLETED' ? AppColors.success : AppColors.warning),
                title: Text('${t['routeName']} — ${t['status']}'),
                subtitle: Text(
                  l10n.hdTripSubtitle(
                    '${t['vehiclePlate']}',
                    '${t['driverName']}',
                    '${t['departureTime']}',
                    '${t['arrivalTime']}',
                    delay,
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

  Future<void> _recordDelay(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await ref.read(headDriverRepositoryProvider).saveTrip({
      'routeName': 'Ubungo Route',
      'vehiclePlate': 'T 456 DEF',
      'driverName': 'Peter Komba',
      'departureTime': '06:45',
      'arrivalTime': '—',
      'status': 'DELAYED',
      'delayMinutes': 15,
      'incident': 'Traffic congestion',
    });
    ref.invalidate(headDriverTripsProvider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.hdTripDelayRecorded)));
  }
}
