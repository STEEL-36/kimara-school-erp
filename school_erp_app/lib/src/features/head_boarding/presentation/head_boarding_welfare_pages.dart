import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/head_boarding/data/head_boarding_repository.dart';
import 'package:school_erp_app/src/features/head_boarding/providers/head_boarding_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/roll_call_register_table.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadBoardingAttendancePage extends ConsumerStatefulWidget {
  const HeadBoardingAttendancePage({super.key});
  @override
  ConsumerState<HeadBoardingAttendancePage> createState() => _HeadBoardingAttendancePageState();
}

class _HeadBoardingAttendancePageState extends ConsumerState<HeadBoardingAttendancePage> {
  var _session = 'MORNING';
  final _marks = <String, String>{};
  bool _saving = false;

  List<RollCallStatusOption> _statusOptions(BuildContext context) {
    final l10n = context.l10n;
    return [
      RollCallStatusOption(code: 'PRESENT', label: l10n.brdPresent),
      RollCallStatusOption(code: 'ABSENT', label: l10n.brdAbsent),
      RollCallStatusOption(code: 'SICK', label: l10n.brdSick),
      RollCallStatusOption(code: 'AUTHORIZED_LEAVE', label: l10n.brdAuthorizedLeave),
      RollCallStatusOption(code: 'MISSING', label: l10n.brdMissing),
    ];
  }

  List<RollCallStudent> _toRollCallStudents(List<Map<String, dynamic>> raw) => [
        for (final s in raw)
          RollCallStudent(
            id: s['studentId'] as String? ?? '',
            fullName: s['fullName'] as String? ?? '',
            admissionNo: s['studentId'] as String? ?? '',
            gender: s['gender'] as String?,
          ),
      ];

  Future<void> _submit(List<RollCallStudent> students) async {
    if (students.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref.read(headBoardingRepositoryProvider).recordAttendanceBatch({
        'session': _session,
        'entries': [
          for (final s in students)
            {
              'studentId': s.id,
              'studentName': s.fullName,
              'status': _marks[s.id] ?? 'PRESENT',
            },
        ],
      });
      ref.invalidate(headBoardingAttendanceProvider);
      ref.invalidate(headBoardingDashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.rollCallSavedCount(students.length))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final studentsAsync = ref.watch(headBoardingStudentsProvider);

    return ErpPageScaffold(
      title: l10n.hbModAttendanceTitle,
      subtitle: l10n.hbAttendancePageSubtitle,
      scrollBody: false,
      actions: [
        FilledButton.icon(
          onPressed: _saving
              ? null
              : () => studentsAsync.whenData((students) => _submit(_toRollCallStudents(students))),
          icon: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.fact_check_outlined, size: 18),
          label: Text(l10n.rollCallSubmitRegister),
        ),
      ],
      child: studentsAsync.when(
        loading: () => const ErpTableSkeleton(rows: 12),
        error: (e, _) => ErpEmptyState(
          title: l10n.brdCouldNotLoadRecords,
          error: e,
          icon: Icons.groups_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(headBoardingStudentsProvider), child: Text(l10n.retry)),
        ),
        data: (rawStudents) {
          final students = _toRollCallStudents(rawStudents);
          if (students.isEmpty) {
            return ErpEmptyState(
              title: l10n.studentsLabel,
              message: l10n.rollCallNoStudentsAssigned,
              icon: Icons.hotel_outlined,
            );
          }
          for (final s in students) {
            _marks.putIfAbsent(s.id, () => 'PRESENT');
          }
          final statusOptions = _statusOptions(context);
          return RollCallRegisterTable(
            students: students,
            marks: _marks,
            statusOptions: statusOptions,
            onMarkChanged: (id, code) => setState(() => _marks[id] = code),
            toolbar: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _session,
                    decoration: InputDecoration(labelText: l10n.brdSession, border: const OutlineInputBorder(), isDense: true),
                    items: [
                      DropdownMenuItem(value: 'MORNING', child: Text(l10n.brdMorning)),
                      DropdownMenuItem(value: 'EVENING', child: Text(l10n.brdEvening)),
                      DropdownMenuItem(value: 'NIGHT', child: Text(l10n.brdNight)),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _session = v;
                        _marks.clear();
                      });
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: () => setState(() {
                    for (final s in students) {
                      _marks[s.id] = 'PRESENT';
                    }
                  }),
                  child: Text(l10n.rollCallMarkAllPresent),
                ),
              ],
            ),
            summaryBuilder: (ctx, visible) {
              int count(String code) => visible.where((s) => (_marks[s.id] ?? 'PRESENT') == code).length;
              return [
                RollCallSummaryChip(label: ctx.l10n.brdPresent, count: count('PRESENT'), color: Colors.green.shade600),
                RollCallSummaryChip(label: ctx.l10n.brdAbsent, count: count('ABSENT'), color: Colors.red.shade600),
                RollCallSummaryChip(label: ctx.l10n.brdMissing, count: count('MISSING'), color: Colors.orange.shade800),
              ];
            },
          );
        },
      ),
    );
  }
}

class HeadBoardingLeavePage extends ConsumerWidget {
  const HeadBoardingLeavePage({super.key});

  Future<void> _review(WidgetRef ref, String id, String status) async {
    await ref.read(headBoardingRepositoryProvider).reviewLeave({'id': id, 'status': status});
    ref.invalidate(headBoardingLeaveProvider);
    ref.invalidate(headBoardingDashboardProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingLeaveProvider);
    return ErpPageScaffold(
      title: l10n.hbModLeaveTitle,
      subtitle: l10n.hbLeavePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadLeave, error: e, icon: Icons.event_available_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountRequests(items.length),
          child: Column(
            children: items
                .map((l) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${l['studentName']} · ${l['leaveType']}'),
                      subtitle: Text(
                        l10n.brdLeaveDetail(
                          '${l['reason']}',
                          '${l['destination']}',
                          '${l['departureTime']}',
                          '${l['returnTime']}',
                          '${l['status']}',
                        ),
                      ),
                      isThreeLine: true,
                      trailing: l['status'] == 'PENDING'
                          ? Wrap(
                              children: [
                                TextButton(
                                  onPressed: () => _review(ref, l['id'] as String, 'APPROVED'),
                                  child: Text(l10n.hmApprove),
                                ),
                                TextButton(
                                  onPressed: () => _review(ref, l['id'] as String, 'REJECTED'),
                                  child: Text(l10n.hmReject),
                                ),
                              ],
                            )
                          : null,
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingWelfarePage extends ConsumerWidget {
  const HeadBoardingWelfarePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingWelfareProvider);
    return ErpPageScaffold(
      title: l10n.hbModWelfareTitle,
      subtitle: l10n.hbWelfarePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadWelfare, error: e, icon: Icons.favorite_outline),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountRecords(items.length),
          child: Column(
            children: items
                .map(
                  (w) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${w['studentName']} · ${w['recordType']}'),
                    subtitle: Text(
                      l10n.brdWelfareDetail(
                        '${w['description']}',
                        '${w['followUp']}',
                        '${w['status']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingHealthPage extends ConsumerWidget {
  const HeadBoardingHealthPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingSickBayProvider);
    return ErpPageScaffold(
      title: l10n.hbModHealthTitle,
      subtitle: l10n.hbHealthPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadSickBay, error: e, icon: Icons.local_hospital_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountRecords(items.length),
          child: Column(
            children: items
                .map(
                  (s) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${s['studentName']} · ${s['symptoms']}'),
                    subtitle: Text(
                      l10n.brdHealthDetail(
                        '${s['dateReported']}',
                        '${s['treatmentGiven']}',
                        '${s['referralStatus']}',
                        s['chronicCondition'] == true ? l10n.brdChronicSuffix : '',
                      ),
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

class HeadBoardingDisciplinePage extends ConsumerWidget {
  const HeadBoardingDisciplinePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingDisciplineProvider);
    return ErpPageScaffold(
      title: l10n.hbDisciplinePageTitle,
      subtitle: l10n.hbDisciplinePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadDiscipline, error: e, icon: Icons.gavel_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountCases(items.length),
          child: Column(
            children: items
                .map(
                  (d) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${d['studentName']} · ${d['incidentType']}'),
                    subtitle: Text(
                      l10n.brdDisciplineDetail(
                        '${d['incidentDate']}',
                        '${d['description']}',
                        '${d['actionTaken']}',
                        '${d['status']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingVisitorsPage extends ConsumerWidget {
  const HeadBoardingVisitorsPage({super.key});

  Future<void> _approve(WidgetRef ref, String id) async {
    await ref.read(headBoardingRepositoryProvider).approveVisitor({'id': id});
    ref.invalidate(headBoardingVisitorsProvider);
    ref.invalidate(headBoardingDashboardProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingVisitorsProvider);
    return ErpPageScaffold(
      title: l10n.hbModVisitorsTitle,
      subtitle: l10n.hbVisitorsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadVisitors, error: e, icon: Icons.people_outline),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountVisitors(items.length),
          child: Column(
            children: items
                .map((v) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${v['visitorName']} · ${v['relationship']}'),
                      subtitle: Text(
                        l10n.brdVisiting(
                          '${v['studentName']}',
                          '${v['visitDate']}',
                          '${v['status']}',
                        ),
                      ),
                      trailing: v['status'] == 'PENDING'
                          ? TextButton(
                              onPressed: () => _approve(ref, v['id'] as String),
                              child: Text(l10n.hmApprove),
                            )
                          : null,
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingMaintenancePage extends ConsumerWidget {
  const HeadBoardingMaintenancePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingMaintenanceProvider);
    return ErpPageScaffold(
      title: l10n.hbModMaintenanceTitle,
      subtitle: l10n.hbMaintenancePageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadMaintenance, error: e, icon: Icons.build_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountRequests(items.length),
          child: Column(
            children: items
                .map(
                  (m) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${m['hostelName']} · ${m['issueType']}'),
                    subtitle: Text(
                      l10n.brdMaintenanceDetail(
                        '${m['reportedDate']}',
                        '${m['status']}',
                        '${m['description']}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingLostFoundPage extends ConsumerWidget {
  const HeadBoardingLostFoundPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingLostFoundProvider);
    return ErpPageScaffold(
      title: l10n.hbModLostFoundTitle,
      subtitle: l10n.hbLostFoundPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadItems, error: e, icon: Icons.search_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.brdCountItems(items.length),
          child: Column(
            children: items
                .map(
                  (i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${i['itemName']} · ${i['itemType']}'),
                    subtitle: Text('${i['studentName']} · ${i['recordDate']} · ${i['status']}'),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}

class HeadBoardingCommunicationPage extends ConsumerWidget {
  const HeadBoardingCommunicationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hbModCommunicationTitle,
      subtitle: l10n.hbCommunicationPageSubtitle,
      child: ErpSectionCard(
        title: l10n.brdSendNotice,
        child: CommunicationSendCard(
          defaultChannel: 'SMS',
          onSent: () {},
        ),
      ),
    );
  }
}

class HeadBoardingReportsPage extends ConsumerWidget {
  const HeadBoardingReportsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headBoardingReportsProvider);
    return ErpPageScaffold(
      title: l10n.hbModReportsTitle,
      subtitle: l10n.hbReportsPageSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.brdCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (data) {
          final occupancy = (data['occupancyReport'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final attendance = data['attendanceReport'] as Map<String, dynamic>? ?? {};
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErpSectionCard(
                title: l10n.brdOccupancyReport,
                child: Column(
                  children: occupancy
                      .map(
                        (h) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(h['name'] as String? ?? ''),
                          subtitle: Text(
                            l10n.brdOccupancyDetail(
                              '${h['occupiedBeds']}',
                              '${h['capacity']}',
                              '${h['utilizationPercent']}',
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.brdAttendanceSummary,
                child: Column(children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.brdDailyRecords),
                    trailing: Text('${attendance['daily'] ?? 0}'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.brdMissingAlerts),
                    trailing: Text('${attendance['missing'] ?? 0}'),
                  ),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }
}
