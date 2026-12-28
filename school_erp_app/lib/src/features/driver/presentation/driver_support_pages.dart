import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/driver/data/driver_repository.dart';
import 'package:school_erp_app/src/features/driver/providers/driver_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class DriverFuelPage extends ConsumerStatefulWidget {
  const DriverFuelPage({super.key});

  @override
  ConsumerState<DriverFuelPage> createState() => _DriverFuelPageState();
}

class _DriverFuelPageState extends ConsumerState<DriverFuelPage> {
  final _litres = TextEditingController();
  final _cost = TextEditingController();
  final _mileage = TextEditingController(text: '45200');
  var _busy = false;

  @override
  void dispose() {
    _litres.dispose();
    _cost.dispose();
    _mileage.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(driverRepositoryProvider).submitFuel({
        'litres': double.tryParse(_litres.text) ?? 0,
        'costTzs': double.tryParse(_cost.text) ?? 0,
        'mileage': int.tryParse(_mileage.text) ?? 0,
      });
      ref.invalidate(driverFuelProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.drvFuelSubmittedForApproval)));
        _litres.clear();
        _cost.clear();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(driverFuelProvider);
    return ErpPageScaffold(
      title: l10n.drvModFuelTitle,
      subtitle: l10n.drvFuelPageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.drvNewFuelEntry,
            child: Column(
              children: [
                TextField(controller: _litres, decoration: InputDecoration(labelText: l10n.drvFuelQuantityLitres, border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: _cost, decoration: InputDecoration(labelText: l10n.drvFuelCostTzs, border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: _mileage, decoration: InputDecoration(labelText: l10n.drvMileageAtRefueling, border: const OutlineInputBorder()), keyboardType: TextInputType.number),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(onPressed: _busy ? null : _submit, child: Text(l10n.drvSubmitForApproval)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.failedWithError('$e')),
            data: (items) => ErpSectionCard(
              title: l10n.drvFuelHistoryTitle,
              child: Column(
                children: items.isEmpty
                    ? [Text(l10n.drvNoFuelRecordsYet)]
                    : items
                        .map((f) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${f['litres']} L · TZS ${f['costTzs']}'),
                              subtitle: Text('${f['purchaseDate']} · ${f['mileage']} km · ${f['status']}'),
                            ))
                        .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverIncidentsPage extends ConsumerStatefulWidget {
  const DriverIncidentsPage({super.key});

  @override
  ConsumerState<DriverIncidentsPage> createState() => _DriverIncidentsPageState();
}

class _DriverIncidentsPageState extends ConsumerState<DriverIncidentsPage> {
  final _location = TextEditingController();
  final _description = TextEditingController();
  var _type = 'DELAY';
  var _busy = false;

  @override
  void dispose() {
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      await ref.read(driverRepositoryProvider).submitIncident({
        'incidentType': _type,
        'location': _location.text.trim(),
        'description': _description.text.trim(),
        'incidentDate': now.toIso8601String().split('T').first,
        'incidentTime': '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
      });
      ref.invalidate(driverIncidentsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.drvIncidentReported)));
        _location.clear();
        _description.clear();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(driverIncidentsProvider);
    return ErpPageScaffold(
      title: l10n.drvModIncidentsTitle,
      subtitle: l10n.drvIncidentPageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.drvNewReportTitle,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: InputDecoration(labelText: l10n.drvIncidentType, border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'ACCIDENT', child: Text(l10n.drvIncidentAccident)),
                    DropdownMenuItem(value: 'BREAKDOWN', child: Text(l10n.drvIncidentBreakdown)),
                    DropdownMenuItem(value: 'DELAY', child: Text(l10n.drvIncidentDelay)),
                    DropdownMenuItem(value: 'STUDENT_SAFETY', child: Text(l10n.drvIncidentStudentSafety)),
                  ],
                  onChanged: (v) => setState(() => _type = v ?? 'DELAY'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: _location, decoration: InputDecoration(labelText: l10n.drvLocationLabel, border: const OutlineInputBorder())),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: _description, decoration: InputDecoration(labelText: l10n.doDescription, border: const OutlineInputBorder()), maxLines: 3),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(onPressed: _busy ? null : _submit, child: Text(l10n.drvSubmitReport)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.failedWithError('$e')),
            data: (items) => ErpSectionCard(
              title: l10n.drvIncidentHistoryTitle,
              child: Column(
                children: items.isEmpty
                    ? [Text(l10n.drvNoIncidentsReported)]
                    : items
                        .map((i) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${i['incidentType']} · ${i['incidentDate']}'),
                              subtitle: Text('${i['location']}\n${i['description']}'),
                              isThreeLine: true,
                            ))
                        .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverMaintenancePage extends ConsumerStatefulWidget {
  const DriverMaintenancePage({super.key});

  @override
  ConsumerState<DriverMaintenancePage> createState() => _DriverMaintenancePageState();
}

class _DriverMaintenancePageState extends ConsumerState<DriverMaintenancePage> {
  final _description = TextEditingController();
  var _issueType = 'BRAKES';
  var _busy = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(driverRepositoryProvider).submitMaintenance({
        'issueType': _issueType,
        'description': _description.text.trim(),
      });
      ref.invalidate(driverMaintenanceProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.drvMaintenanceRequestCreated)));
        _description.clear();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyAsync = ref.watch(driverMaintenanceProvider);
    return ErpPageScaffold(
      title: l10n.drvModMaintenanceTitle,
      subtitle: l10n.drvMaintenancePageSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.drvNewRequestTitle,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _issueType,
                  decoration: InputDecoration(labelText: l10n.drvIssueType, border: const OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'BRAKES', child: Text(l10n.drvIssueBrakes)),
                    DropdownMenuItem(value: 'TIRES', child: Text(l10n.drvIssueTires)),
                    DropdownMenuItem(value: 'ENGINE', child: Text(l10n.drvIssueEngine)),
                    DropdownMenuItem(value: 'ELECTRICAL', child: Text(l10n.drvIssueElectrical)),
                  ],
                  onChanged: (v) => setState(() => _issueType = v ?? 'BRAKES'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(controller: _description, decoration: InputDecoration(labelText: l10n.doDescription, border: const OutlineInputBorder()), maxLines: 3),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(onPressed: _busy ? null : _submit, child: Text(l10n.drvCreateTicket)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.failedWithError('$e')),
            data: (items) => ErpSectionCard(
              title: l10n.drvRequestHistoryTitle,
              child: Column(
                children: items.isEmpty
                    ? [Text(l10n.drvNoMaintenanceRequests)]
                    : items
                        .map((m) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${m['issueType']} · ${m['plateNumber']}'),
                              subtitle: Text('${m['reportedDate']} · ${m['status']}\n${m['description']}'),
                              isThreeLine: true,
                            ))
                        .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverMessagesPage extends ConsumerWidget {
  const DriverMessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(driverNotificationsProvider);
    return ErpPageScaffold(
      title: l10n.parentModMessagesTitle,
      subtitle: l10n.drvMessagesSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadMessages, error: e, icon: Icons.mail_outline),
        data: (items) {
          if (items.isEmpty) return ErpEmptyState(title: l10n.drvNoMessages, message: l10n.drvCaughtUp, icon: Icons.mail_outline);
          return ErpSectionCard(
            title: l10n.drvNotificationsCount(items.length),
            child: Column(
              children: items
                  .map((n) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.mail_outline),
                        title: Text(n['title'] as String? ?? ''),
                        subtitle: Text('${n['category'] ?? ''} · ${n['message'] ?? ''}'),
                        isThreeLine: true,
                      ))
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

class DriverReportsPage extends ConsumerWidget {
  const DriverReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(driverReportsProvider);
    return ErpPageScaffold(
      title: l10n.drvModReportsTitle,
      subtitle: l10n.drvReportsSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.drvCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (data) {
          final trips = (data['tripHistory'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final fuel = (data['fuelHistory'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final incidents = (data['incidentHistory'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: l10n.drvTripHistory(trips.length),
                child: Column(children: trips.isEmpty ? [Text(l10n.drvNoTripsRecorded)] : trips.map((t) => ListTile(contentPadding: EdgeInsets.zero, title: Text('${t['routeName']} · ${t['tripDate']}'), subtitle: Text('${t['departureTime']} → ${t['arrivalTime'] ?? '—'} · ${t['distanceCovered'] ?? '—'} km'))).toList()),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvFuelHistory(fuel.length),
                child: Column(children: fuel.isEmpty ? [Text(l10n.drvNoFuelRecords)] : fuel.map((f) => ListTile(contentPadding: EdgeInsets.zero, title: Text('${f['litres']} L'), subtitle: Text('${f['purchaseDate']} · ${f['status']}'))).toList()),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.drvIncidentHistory(incidents.length),
                child: Column(children: incidents.isEmpty ? [Text(l10n.drvNoIncidents)] : incidents.map((i) => ListTile(contentPadding: EdgeInsets.zero, title: Text('${i['incidentType']}'), subtitle: Text('${i['incidentDate']} · ${i['description']}'))).toList()),
              ),
            ],
          );
        },
      ),
    );
  }
}
