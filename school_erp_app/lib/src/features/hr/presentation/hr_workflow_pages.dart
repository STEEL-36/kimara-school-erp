import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_export_helper.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

const _leaveTypes = ['ANNUAL', 'SICK', 'MATERNITY', 'PATERNITY', 'UNPAID', 'COMPASSIONATE', 'OTHER'];
const _attendanceStatuses = ['PRESENT', 'ABSENT', 'LATE', 'HALF_DAY'];

Map<String, dynamic> _jsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Map<String, dynamic>> _jsonMapList(dynamic value) {
  if (value is! List) return const [];
  return [for (final item in value) if (item is Map) Map<String, dynamic>.from(item)];
}

// ─── Reports ─────────────────────────────────────────────────────────────────

const _reportTypes = [
  ('headcount', Icons.groups_outlined),
  ('leave', Icons.beach_access_outlined),
  ('attendance', Icons.event_available_outlined),
  ('payroll', Icons.payments_outlined),
  ('departments', Icons.account_tree_outlined),
];

class HrReportsPage extends ConsumerStatefulWidget {
  const HrReportsPage({super.key});

  @override
  ConsumerState<HrReportsPage> createState() => _HrReportsPageState();
}

class _HrReportsPageState extends ConsumerState<HrReportsPage> {
  String _type = 'headcount';

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(hrReportProvider(_type));

    return ErpPageScaffold(
      title: context.l10n.hrReportsTitle,
      subtitle: context.l10n.hrReportsSubtitle,
      showBack: true,
      scrollBody: true,
      actions: [
        IconButton(
          tooltip: context.l10n.exportPdf,
          onPressed: () => showHrExportFormatMenu(
            context,
            title: context.l10n.hrExportReport,
            onSelected: (format) => exportHrReport(ref, context, reportType: _type, format: format),
          ),
          icon: const Icon(Icons.download_outlined),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _reportTypes.map((t) {
              final selected = _type == t.$1;
              return FilterChip(
                label: Text(switch (t.$1) {
                  'headcount' => context.l10n.hrwReportHeadcount,
                  'leave' => context.l10n.hrwReportLeave,
                  'attendance' => context.l10n.hrwReportAttendance,
                  'payroll' => context.l10n.hrwReportPayroll,
                  _ => context.l10n.hrwReportDepartments,
                }),
                avatar: Icon(t.$2, size: 18),
                selected: selected,
                onSelected: (_) => setState(() => _type = t.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          reportAsync.when(
            loading: () => const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator())),
            error: (e, _) => ErpEmptyState(
              title: context.l10n.hrCouldNotLoadReport,
              error: e,
              action: FilledButton(onPressed: () => ref.invalidate(hrReportProvider(_type)), child: Text(context.l10n.retry)),
            ),
            data: (report) => _HrReportBody(report: report),
          ),
        ],
      ),
    );
  }
}

class _HrReportBody extends StatelessWidget {
  const _HrReportBody({required this.report});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final items = (report['items'] as List<dynamic>? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final kpis = <({String label, String value, IconData icon, Color color})>[];

    for (final key in ['total', 'active', 'onLeave', 'terminated', 'suspended', 'pending', 'approved', 'present', 'absent', 'late', 'records', 'runs', 'departments', 'latestEmployees']) {
      if (report.containsKey(key) && report[key] != null && key != 'items') {
        kpis.add((
          label: key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[1]}').trim().toUpperCase(),
          value: '${report[key]}',
          icon: Icons.insights_outlined,
          color: AppColors.info,
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report['title'] != null)
          Text(
            report['title'] as String,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        if (report['date'] != null) ...[
          const SizedBox(height: 4),
          Text(context.l10n.hrDateLabel('${report['date']}'), style: Theme.of(context).textTheme.bodySmall),
        ],
        if (report['latestPeriod'] != null) ...[
          const SizedBox(height: 4),
          Text(
            context.l10n.hrLatestRun('${report['latestPeriod']}', '${report['latestStatus']}', '${report['latestNet']}'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (kpis.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: kpis
                .map((k) => SizedBox(
                      width: 160,
                      child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color),
                    ))
                .toList(),
          ),
        ],
        if (items.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          ErpSectionCard(
            title: context.l10n.hrRecordsCount(items.length),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final row = items[i];
                final title = row['employeeName'] ?? row['department'] ?? row['periodLabel'] ?? row['leaveType'] ?? row['id'] ?? context.l10n.hrRecord;
                final subtitle = row.entries
                    .where((e) => e.key != 'id' && e.value != title)
                    .take(4)
                    .map((e) => '${e.key}: ${e.value}')
                    .join(' · ');
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('$title'),
                  subtitle: subtitle.isEmpty ? null : Text(subtitle),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Leave ───────────────────────────────────────────────────────────────────

class HrLeavePage extends ConsumerWidget {
  const HrLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveAsync = ref.watch(hrLeaveProvider);

    return ErpPageScaffold(
      title: context.l10n.hrLeaveApplicationsTitle,
      subtitle: context.l10n.hrLeaveApplicationsSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: () => _applyLeave(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.hrApplyLeave),
        ),
      ],
      child: leaveAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrCouldNotLoadLeave,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrLeaveProvider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.hrNoLeaveApplications,
              message: context.l10n.hrLeaveRequestsWillAppear,
              icon: Icons.beach_access_outlined,
              action: FilledButton(onPressed: () => _applyLeave(context, ref), child: Text(context.l10n.hrApplyLeave)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) => _LeaveCard(item: items[i], onReview: (action) => _reviewLeave(context, ref, items[i], action)),
          );
        },
      ),
    );
  }

  Future<void> _applyLeave(BuildContext context, WidgetRef ref) async {
    final employees = await ref.read(hrEmployeesProvider.future);
    if (!context.mounted || employees.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hrAddEmployeesBeforeLeave)));
      }
      return;
    }

    var employeeId = employees.first['id']?.toString() ?? '';
    var leaveType = 'ANNUAL';
    final start = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final end = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final days = TextEditingController(text: '1');
    final reason = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.hrApplyForLeave),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: employeeId,
                  decoration: InputDecoration(labelText: context.l10n.hrEmployee),
                  items: employees
                      .map((e) => DropdownMenuItem(value: e['id']?.toString(), child: Text(e['fullName']?.toString() ?? context.l10n.hrEmployee)))
                      .toList(),
                  onChanged: (v) => setLocal(() => employeeId = v ?? employeeId),
                ),
                DropdownButtonFormField<String>(
                  initialValue: leaveType,
                  decoration: InputDecoration(labelText: context.l10n.hrLeaveType),
                  items: _leaveTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setLocal(() => leaveType = v ?? leaveType),
                ),
                TextField(controller: start, decoration: InputDecoration(labelText: context.l10n.academicYearStartDateHint)),
                TextField(controller: end, decoration: InputDecoration(labelText: context.l10n.academicYearEndDateHint)),
                TextField(controller: days, decoration: InputDecoration(labelText: context.l10n.hrDays), keyboardType: TextInputType.number),
                TextField(controller: reason, decoration: InputDecoration(labelText: context.l10n.hrReason), maxLines: 2),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.submit)),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;
    try {
      await ref.read(hrRepositoryProvider).createLeave({
        'employeeId': employeeId,
        'leaveType': leaveType,
        'startDate': start.text.trim(),
        'endDate': end.text.trim(),
        'days': int.tryParse(days.text) ?? 1,
        'reason': reason.text.trim(),
      });
      ref.invalidate(hrLeaveProvider);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hrLeaveApplicationSubmitted)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }

  Future<void> _reviewLeave(BuildContext context, WidgetRef ref, Map<String, dynamic> item, String action) async {
    final id = item['id']?.toString() ?? '';
    if (id.isEmpty) return;
    try {
      await ref.read(hrRepositoryProvider).reviewLeave(id, {'action': action});
      ref.invalidate(hrLeaveProvider);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hrLeaveAction(action))));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.item, required this.onReview});
  final Map<String, dynamic> item;
  final void Function(String action) onReview;

  @override
  Widget build(BuildContext context) {
    final status = item['status']?.toString() ?? 'PENDING';
    final pending = status == 'PENDING';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item['employeeName']?.toString() ?? context.l10n.hrEmployee,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Chip(label: Text(status), visualDensity: VisualDensity.compact),
              ],
            ),
            const SizedBox(height: 4),
            Text('${item['leaveType']} · ${item['startDate']} → ${item['endDate']} (${item['days']} days)'),
            if ((item['reason'] as String?)?.isNotEmpty == true) Text(item['reason'] as String),
            if (item['currentStage'] != null) Text(context.l10n.hrStage('${item['currentStage']}'), style: Theme.of(context).textTheme.bodySmall),
            if (pending) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.tonal(onPressed: () => onReview('APPROVE'), child: Text(context.l10n.hmApprove)),
                  OutlinedButton(onPressed: () => onReview('FORWARD'), child: Text(context.l10n.hrForward)),
                  TextButton(onPressed: () => onReview('REJECT'), child: Text(context.l10n.hmReject)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Attendance ──────────────────────────────────────────────────────────────

class HrAttendancePage extends ConsumerWidget {
  const HrAttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrAttendanceProvider);

    return ErpPageScaffold(
      title: context.l10n.hrStaffAttendance,
      subtitle: context.l10n.hrDailyPresenceRegister,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: () => _recordAttendance(context, ref),
          icon: const Icon(Icons.fact_check_outlined, size: 18),
          label: Text(context.l10n.hrMarkAttendance),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrCouldNotLoadAttendance,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrAttendanceProvider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.student360NoAttendanceRecords,
              message: context.l10n.hrMarkStaffAttendanceToday,
              icon: Icons.event_available_outlined,
              action: FilledButton(onPressed: () => _recordAttendance(context, ref), child: Text(context.l10n.hrMarkAttendance)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final r = items[i];
              final status = r['status']?.toString() ?? '';
              final color = switch (status) {
                'PRESENT' => AppColors.success,
                'ABSENT' => AppColors.danger,
                'LATE' => AppColors.warning,
                _ => AppColors.info,
              };
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.15), child: Icon(Icons.person_outline, color: color, size: 20)),
                  title: Text(r['employeeName']?.toString() ?? r['employeeId']?.toString() ?? context.l10n.navStaff),
                  subtitle: Text('${r['date']} · $status'),
                  trailing: Text(r['checkIn']?.toString() ?? ''),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _recordAttendance(BuildContext context, WidgetRef ref) async {
    final employees = await ref.read(hrEmployeesProvider.future);
    if (!context.mounted || employees.isEmpty) return;

    var employeeId = employees.first['id']?.toString() ?? '';
    var status = 'PRESENT';
    final date = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
    final checkIn = TextEditingController(text: '08:00');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(context.l10n.hrMarkAttendance),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: employeeId,
                decoration: InputDecoration(labelText: context.l10n.hrEmployee),
                items: employees
                    .map((e) => DropdownMenuItem(value: e['id']?.toString(), child: Text(e['fullName']?.toString() ?? context.l10n.hrEmployee)))
                    .toList(),
                onChanged: (v) => setLocal(() => employeeId = v ?? employeeId),
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: InputDecoration(labelText: context.l10n.hmStatus),
                items: _attendanceStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setLocal(() => status = v ?? status),
              ),
              TextField(controller: date, decoration: InputDecoration(labelText: context.l10n.hrDate)),
              TextField(controller: checkIn, decoration: InputDecoration(labelText: context.l10n.hrCheckInTime)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
          ],
        ),
      ),
    );

    if (ok != true || !context.mounted) return;
    try {
      await ref.read(hrRepositoryProvider).recordAttendance({
        'employeeId': employeeId,
        'date': date.text.trim(),
        'status': status,
        'checkIn': checkIn.text.trim(),
        'source': 'MANUAL',
      });
      ref.invalidate(hrAttendanceProvider);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hrAttendanceRecorded)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }
}

// ─── Self service ────────────────────────────────────────────────────────────

class HrSelfServicePage extends ConsumerWidget {
  const HrSelfServicePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrSelfServiceProvider);

    return ErpPageScaffold(
      title: context.l10n.hrwSelfServiceTitle,
      subtitle: context.l10n.hrwSelfServiceSubtitle,
      showBack: true,
      scrollBody: true,
      child: async.when(
        loading: () => const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator())),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrwCouldNotLoadPortal,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrSelfServiceProvider), child: Text(context.l10n.retry)),
        ),
        data: (data) {
          if (data['linked'] != true) {
            return ErpEmptyState(
              title: context.l10n.hrwNoEmployeeProfileLinked,
              message: data['message']?.toString() ?? context.l10n.hrwAskHrLinkAccount,
              icon: Icons.link_off_outlined,
              action: OutlinedButton(onPressed: () => context.go('/hr/employees'), child: Text(context.l10n.hrwViewEmployees)),
            );
          }

          final employee = _jsonMap(data['employee']);
          final payslips = _jsonMapList(data['recentPayslips']);
          final leave = _jsonMapList(data['leaveRequests']);
          final balances = _jsonMapList(employee['leaveBalances']);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: employee['fullName']?.toString() ?? context.l10n.hrwMyProfile,
                subtitle: '${employee['employeeNumber'] ?? ''} · ${employee['jobTitle'] ?? employee['departmentName'] ?? ''}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (balances.isNotEmpty)
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: balances
                            .map(
                              (b) => Chip(
                                label: Text(
                                  context.l10n.hrwLeaveBalanceLine('${b['leaveType'] ?? context.l10n.hrwReportLeave}', '${b['remaining'] ?? '—'}', '${b['entitled'] ?? '—'}'),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrwRecentPayslips,
                trailing: TextButton(onPressed: () => context.go('/hr/payroll'), child: Text(context.l10n.hrwAllPayroll)),
                child: payslips.isEmpty
                    ? Text(context.l10n.hrwNoPayslipsYet)
                    : Column(
                        children: payslips
                            .map(
                              (p) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(p['periodLabel']?.toString() ?? context.l10n.hrwPayslip),
                                subtitle: Text(context.l10n.hrwNetLine('${p['netSalary'] ?? p['netPay'] ?? '—'}')),
                                trailing: IconButton(
                                  icon: const Icon(Icons.download_outlined),
                                  onPressed: p['id'] == null ? null : () => downloadHrPayslip(ref, context, p['id'].toString()),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrwMyLeaveRequests,
                trailing: TextButton(onPressed: () => context.go('/hr/leave'), child: Text(context.l10n.hrApplyLeave)),
                child: leave.isEmpty
                    ? Text(context.l10n.hmNoLeaveRequests)
                    : Column(
                        children: leave
                            .map(
                              (l) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${l['leaveType']} · ${l['startDate']}'),
                                subtitle: Text('${l['status']} · ${l['days']} days'),
                              ),
                            )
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

// ─── Performance / Disciplinary / Training (create + list) ───────────────────

class HrPerformancePage extends ConsumerWidget {
  const HrPerformancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _HrRecordPage(
        title: context.l10n.hrwPerformanceReviewsTitle,
        subtitle: context.l10n.hrwPerformanceReviewsSubtitle,
        provider: hrReviewsProvider,
        emptyIcon: Icons.star_outline,
        onCreate: (ctx, r) => _createHrRecord(ctx, r, 'review', hrReviewsProvider),
        itemBuilder: (item) => ListTile(
          title: Text(item['employeeName']?.toString() ?? context.l10n.hrwReview),
          subtitle: Text(context.l10n.hrwReviewSubtitle('${item['period'] ?? item['reviewDate'] ?? ''}', '${item['rating'] ?? '—'}')),
        ),
      );
}

class HrDisciplinaryPage extends ConsumerWidget {
  const HrDisciplinaryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _HrRecordPage(
        title: context.l10n.hrwDisciplinaryRecordsTitle,
        subtitle: context.l10n.hrwDisciplinaryRecordsSubtitle,
        provider: hrDisciplinaryProvider,
        emptyIcon: Icons.gavel_outlined,
        onCreate: (ctx, r) => _createHrRecord(ctx, r, 'disciplinary', hrDisciplinaryProvider),
        itemBuilder: (item) => ListTile(
          title: Text(item['employeeName']?.toString() ?? context.l10n.hrwCase),
          subtitle: Text('${item['incidentDate'] ?? ''} · ${item['severity'] ?? item['status'] ?? ''}'),
        ),
      );
}

class HrTrainingPage extends ConsumerWidget {
  const HrTrainingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _HrRecordPage(
        title: context.l10n.hrwTrainingTitle,
        subtitle: context.l10n.hrwTrainingSubtitle,
        provider: hrTrainingProvider,
        emptyIcon: Icons.school_outlined,
        onCreate: (ctx, r) => _createHrRecord(ctx, r, 'training', hrTrainingProvider),
        itemBuilder: (item) => ListTile(
          title: Text(item['courseName']?.toString() ?? item['title']?.toString() ?? context.l10n.hrwTraining),
          subtitle: Text('${item['employeeName'] ?? ''} · ${item['status'] ?? item['completedDate'] ?? ''}'),
        ),
      );
}

class _HrRecordPage extends ConsumerWidget {
  const _HrRecordPage({
    required this.title,
    required this.subtitle,
    required this.provider,
    required this.emptyIcon,
    required this.onCreate,
    required this.itemBuilder,
  });

  final String title;
  final String subtitle;
  final AutoDisposeFutureProvider<List<Map<String, dynamic>>> provider;
  final IconData emptyIcon;
  final Future<void> Function(BuildContext, WidgetRef) onCreate;
  final Widget Function(Map<String, dynamic> item) itemBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    return ErpPageScaffold(
      title: title,
      subtitle: subtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: () => onCreate(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.hrwAddRecord),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrwCouldNotLoadRecords,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(provider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.hrwNoRecordsYet,
              icon: emptyIcon,
              action: FilledButton(onPressed: () => onCreate(context, ref), child: Text(context.l10n.hrwAddRecord)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) => Card(child: itemBuilder(items[i])),
          );
        },
      ),
    );
  }
}

Future<void> _createHrRecord(
  BuildContext context,
  WidgetRef ref,
  String kind,
  AutoDisposeFutureProvider<List<Map<String, dynamic>>> provider,
) async {
  final employees = await ref.read(hrEmployeesProvider.future);
  if (!context.mounted || employees.isEmpty) return;

  var employeeId = employees.first['id']?.toString() ?? '';
  final title = TextEditingController();
  final date = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
  final notes = TextEditingController();
  final rating = TextEditingController(text: '4');

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(switch (kind) {
          'review' => context.l10n.hrwAddReviewTitle,
          'disciplinary' => context.l10n.hrwAddDisciplinaryCaseTitle,
          _ => context.l10n.hrwAddTrainingTitle,
        }),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: employeeId,
                decoration: InputDecoration(labelText: context.l10n.hrEmployee),
                items: employees
                    .map((e) => DropdownMenuItem(value: e['id']?.toString(), child: Text(e['fullName']?.toString() ?? context.l10n.hrEmployee)))
                    .toList(),
                onChanged: (v) => setLocal(() => employeeId = v ?? employeeId),
              ),
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: switch (kind) {
                    'review' => context.l10n.hrwReviewPeriod,
                    'disciplinary' => context.l10n.hrwIncidentSummary,
                    _ => context.l10n.hrwCourseName,
                  },
                ),
              ),
              TextField(controller: date, decoration: InputDecoration(labelText: context.l10n.hrDate)),
              if (kind == 'review') TextField(controller: rating, decoration: InputDecoration(labelText: context.l10n.hrwRating15)),
              TextField(controller: notes, decoration: InputDecoration(labelText: context.l10n.notesLabel), maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
        ],
      ),
    ),
  );

  if (ok != true || !context.mounted) return;
  final repo = ref.read(hrRepositoryProvider);
  final body = {
    'employeeId': employeeId,
    if (kind == 'review') ...{
      'period': title.text.trim(),
      'reviewDate': date.text.trim(),
      'rating': int.tryParse(rating.text) ?? 4,
      'comments': notes.text.trim(),
    },
    if (kind == 'disciplinary') ...{
      'incidentDate': date.text.trim(),
      'summary': title.text.trim(),
      'description': notes.text.trim(),
      'severity': 'MODERATE',
      'status': 'OPEN',
    },
    if (kind == 'training') ...{
      'courseName': title.text.trim(),
      'startDate': date.text.trim(),
      'status': 'COMPLETED',
      'notes': notes.text.trim(),
    },
  };

  try {
    switch (kind) {
      case 'review':
        await repo.createReview(body);
      case 'disciplinary':
        await repo.createDisciplinary(body);
      case 'training':
        await repo.createTraining(body);
    }
    ref.invalidate(provider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.recordCreated)));
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
  }
}
