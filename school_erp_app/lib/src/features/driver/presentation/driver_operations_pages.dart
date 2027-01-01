import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/driver_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/driver/data/driver_repository.dart';
import 'package:school_erp_app/src/features/driver/providers/driver_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class DriverVehiclePage extends ConsumerWidget {
  const DriverVehiclePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(driverVehicleProvider);
    return ErpPageScaffold(
      title: l10n.drvModVehicleTitle,
      subtitle: l10n.drvVehiclePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadVehicle, error: e, icon: Icons.directions_bus_outlined),
        data: (data) {
          final vehicle = data['vehicle'] as Map<String, dynamic>? ?? {};
          if (vehicle.isEmpty) return ErpEmptyState(title: l10n.drvNoVehicleAssigned, message: l10n.drvContactHeadDriver, icon: Icons.directions_bus_outlined);
          return ErpSectionCard(
            title: vehicle['plateNumber'] as String? ?? l10n.drvVehicleFallback,
            child: Column(
              children: [
                _InfoRow(l10n.drvFieldModel, vehicle['model'] as String? ?? '—'),
                _InfoRow(l10n.drvFieldType, vehicle['vehicleType'] as String? ?? '—'),
                _InfoRow(l10n.drvFieldCapacity, '${vehicle['capacity'] ?? '—'} ${l10n.drvSeatsSuffix}'),
                _InfoRow(l10n.drvFieldStatus, vehicle['status'] as String? ?? '—'),
                _InfoRow(l10n.drvMileageLabel, '${vehicle['mileage'] ?? '—'} km'),
                _InfoRow(l10n.drvFieldFuelLevel, '${vehicle['fuelLevelPercent'] ?? '—'}%'),
                _InfoRow(l10n.drvConditionLabel, vehicle['condition'] as String? ?? '—'),
                _InfoRow(l10n.drvLastServiceLabel, vehicle['lastServiceDate'] as String? ?? '—'),
                _InfoRow(l10n.drvFieldInsurance, vehicle['insuranceStatus'] as String? ?? '—'),
                _InfoRow(l10n.drvFieldRoadLicense, vehicle['roadLicenseStatus'] as String? ?? '—'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class DriverRoutePage extends ConsumerWidget {
  const DriverRoutePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(driverRouteProvider);
    return ErpPageScaffold(
      title: l10n.drvModRouteTitle,
      subtitle: l10n.drvRoutePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadRoute, error: e, icon: Icons.route_outlined),
        data: (data) {
          final route = data['route'] as Map<String, dynamic>? ?? {};
          if (route.isEmpty) return ErpEmptyState(title: l10n.drvNoRouteAssigned, message: l10n.drvContactHeadDriver, icon: Icons.route_outlined);
          final pickups = (route['pickupLocations'] as List<dynamic>? ?? []).cast<String>();
          final schedule = route['schedule'] as Map<String, dynamic>? ?? {};
          final students = (route['assignedStudents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: route['name'] as String? ?? l10n.drvRouteFallback,
                child: Column(
                  children: [
                    _InfoRow(l10n.drvFieldDistance, '${route['distanceKm'] ?? '—'} km'),
                    _InfoRow(l10n.drvFieldEstDuration, '${route['estimatedMinutes'] ?? '—'} min'),
                    _InfoRow(l10n.drvDropOffLabel, route['dropOffLocation'] as String? ?? '—'),
                    _InfoRow(l10n.drvFieldMorningPickup, schedule['morningPickup'] as String? ?? '—'),
                    _InfoRow(l10n.drvFieldMorningDropOff, schedule['morningDropOff'] as String? ?? '—'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvPickupPointsTitle,
                child: Column(children: pickups.map((p) => ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.place_outlined), title: Text(p))).toList()),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvAssignedStudents(students.length),
                child: Column(
                  children: students
                      .map((s) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(s['studentName'] as String? ?? ''),
                            subtitle: Text('${s['pickupPoint'] ?? ''} → ${s['dropOffPoint'] ?? ''}'),
                          ))
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class DriverPassengersPage extends ConsumerWidget {
  const DriverPassengersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(driverPassengersProvider);
    return ErpPageScaffold(
      title: l10n.drvModPassengersTitle,
      subtitle: l10n.drvPassengerPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadPassengers, error: e, icon: Icons.groups_outlined),
        data: (items) {
          if (items.isEmpty) return ErpEmptyState(title: l10n.drvNoPassengers, message: l10n.drvNoStudentsAssigned, icon: Icons.groups_outlined);
          return ErpSectionCard(
            title: l10n.drvStudentsCount(items.length),
            child: Column(
              children: items
                  .map((s) {
                    final onLeave = s['onApprovedLeave'] == true;
                    final leaveInfo = onLeave
                        ? '\nON APPROVED LEAVE: ${s['leaveDepartureDate'] ?? ''} → ${s['leaveReturnDate'] ?? ''} (${s['leaveReason'] ?? ''})'
                        : '';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Icon(
                          onLeave ? Icons.event_busy_outlined : Icons.person_outline,
                          size: 18,
                        ),
                      ),
                      title: Text('${s['studentName'] ?? ''}${onLeave ? ' · ON LEAVE' : ''}'),
                      subtitle: Text(
                        '${s['classLabel'] ?? ''} · ${s['pickupPoint'] ?? ''} → ${s['dropOffPoint'] ?? ''}\n'
                        '${l10n.drvEmergencyContact(s['emergencyContact'] as String? ?? '—')}$leaveInfo',
                      ),
                      isThreeLine: true,
                    );
                  })
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

class DriverInspectionPage extends ConsumerStatefulWidget {
  const DriverInspectionPage({super.key});

  @override
  ConsumerState<DriverInspectionPage> createState() => _DriverInspectionPageState();
}

class _DriverInspectionPageState extends ConsumerState<DriverInspectionPage> {
  final _status = <String, String>{for (final c in driverInspectionCheckIds) c: 'PASS'};
  final _notes = TextEditingController();
  var _submitting = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    setState(() => _submitting = true);
    try {
      await ref.read(driverRepositoryProvider).submitInspection({
        'checks': _status,
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      });
      ref.invalidate(driverInspectionsProvider);
      ref.invalidate(driverDashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.drvInspectionSubmitted)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.drvModInspectionTitle,
      subtitle: l10n.drvInspectionPageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.drvVehicleChecksTitle,
            child: Column(
              children: driverInspectionCheckIds
                  .map((checkId) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(localizedDriverInspectionCheck(l10n, checkId)),
                        trailing: SegmentedButton<String>(
                          segments: [
                            ButtonSegment(value: 'PASS', label: Text(l10n.drvCheckPass)),
                            ButtonSegment(value: 'FAIL', label: Text(l10n.drvCheckFail)),
                          ],
                          selected: {_status[checkId]!},
                          onSelectionChanged: (v) => setState(() => _status[checkId] = v.first),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(controller: _notes, decoration: InputDecoration(labelText: l10n.drvNotesOptional, border: const OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
            label: Text(l10n.drvSubmitInspection),
          ),
        ],
      ),
    );
  }
}

class DriverTripPage extends ConsumerStatefulWidget {
  const DriverTripPage({super.key});

  @override
  ConsumerState<DriverTripPage> createState() => _DriverTripPageState();
}

class _DriverTripPageState extends ConsumerState<DriverTripPage> {
  final _startMileage = TextEditingController(text: '45200');
  final _endMileage = TextEditingController();
  final _tripNotes = TextEditingController();
  var _condition = 'GOOD';
  var _busy = false;

  @override
  void dispose() {
    _startMileage.dispose();
    _endMileage.dispose();
    _tripNotes.dispose();
    super.dispose();
  }

  Future<void> _startTrip() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(driverRepositoryProvider).startTrip({
        'startingMileage': int.tryParse(_startMileage.text) ?? 0,
        'vehicleCondition': _condition,
      });
      ref.invalidate(driverActiveTripProvider);
      ref.invalidate(driverDashboardProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.drvTripStarted)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _endTrip() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(driverRepositoryProvider).endTrip({
        'endingMileage': int.tryParse(_endMileage.text),
        'tripNotes': _tripNotes.text.trim(),
      });
      ref.invalidate(driverActiveTripProvider);
      ref.invalidate(driverTripsProvider);
      ref.invalidate(driverDashboardProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.drvTripCompleted)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _mark(String studentId, String status) async {
    final l10n = context.l10n;
    try {
      await ref.read(driverRepositoryProvider).markAttendance({'studentId': studentId, 'status': status});
      ref.invalidate(driverActiveTripProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.drvMarkedStatus(status))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tripAsync = ref.watch(driverActiveTripProvider);
    return ErpPageScaffold(
      title: l10n.drvModTripTitle,
      subtitle: l10n.drvTripPageSubtitle,
      child: tripAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadTrip, error: e, icon: Icons.play_circle_outline),
        data: (trip) {
          if (trip == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErpSectionCard(
                  title: l10n.drvStartTripSection,
                  child: Column(
                    children: [
                      TextField(controller: _startMileage, decoration: InputDecoration(labelText: l10n.drvFieldStartingMileage, border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _condition,
                        decoration: InputDecoration(labelText: l10n.drvFieldVehicleCondition, border: const OutlineInputBorder()),
                        items: [
                          DropdownMenuItem(value: 'GOOD', child: Text(l10n.drvConditionGood)),
                          DropdownMenuItem(value: 'FAIR', child: Text(l10n.drvConditionFair)),
                          DropdownMenuItem(value: 'POOR', child: Text(l10n.drvConditionPoor)),
                        ],
                        onChanged: (v) => setState(() => _condition = v ?? 'GOOD'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(onPressed: _busy ? null : _startTrip, icon: const Icon(Icons.play_arrow), label: Text(l10n.drvStartTrip)),
              ],
            );
          }

          final log = (trip['passengerLog'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final distance = trip['distanceCovered'];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: l10n.drvActiveTripTitle(trip['routeName'] as String? ?? ''),
                child: Column(
                  children: [
                    _InfoRow(l10n.drvFieldDeparture, trip['departureTime'] as String? ?? '—'),
                    _InfoRow(l10n.drvFieldStartingMileage, '${trip['startingMileage'] ?? '—'} km'),
                    _InfoRow(l10n.drvFieldStatus, trip['status'] as String? ?? '—'),
                    if (distance != null) _InfoRow(l10n.drvFieldDistanceCovered, '$distance km'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvPassengerAttendanceTitle,
                child: Column(
                  children: log
                      .map((p) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(p['studentName'] as String? ?? ''),
                            subtitle: Text(p['status'] as String? ?? ''),
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                TextButton(onPressed: () => _mark(p['studentId'] as String, 'PICKED_UP'), child: Text(l10n.drvPickupAction)),
                                TextButton(onPressed: () => _mark(p['studentId'] as String, 'ABSENT'), child: Text(l10n.drvAbsentAction)),
                                TextButton(onPressed: () => _mark(p['studentId'] as String, 'DROPPED_OFF'), child: Text(l10n.drvDropOffAction)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvEndTripSection,
                child: Column(
                  children: [
                    TextField(controller: _endMileage, decoration: InputDecoration(labelText: l10n.drvFieldEndingMileage, border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: AppSpacing.md),
                    TextField(controller: _tripNotes, decoration: InputDecoration(labelText: l10n.drvFieldTripNotes, border: const OutlineInputBorder()), maxLines: 2),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(onPressed: _busy ? null : _endTrip, icon: const Icon(Icons.stop), label: Text(l10n.drvEndTrip)),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
