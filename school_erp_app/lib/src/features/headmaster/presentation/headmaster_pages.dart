import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_send_card.dart';
import 'package:school_erp_app/src/features/headmaster/data/headmaster_repository.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_dashboard_page.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

void _refreshDashboard(WidgetRef ref) => invalidateHeadmasterProviders(ref);

class HeadmasterAdmissionsPage extends ConsumerWidget {
  const HeadmasterAdmissionsPage({super.key});

  Future<void> _review(BuildContext context, WidgetRef ref, String id, String decision) async {
    await ref.read(headmasterRepositoryProvider).reviewAdmission({'id': id, 'decision': decision});
    ref.invalidate(headmasterAdmissionsProvider);
    _refreshDashboard(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.hmApplicationDecision(decision.toLowerCase()))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterAdmissionsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmAdmissionsTitle,
      subtitle: l10n.hmAdmissionsSubtitle,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go('/students/admit'),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: Text(l10n.admitStudentAction),
        ),
        FilledButton.tonalIcon(
          onPressed: () => context.go('/students/batch'),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(l10n.batchRegistration),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.admitStudentTitle,
            subtitle: l10n.admitStudentSubtitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.hmFullAdmissionFormHint,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => context.go('/students/admit'),
                  icon: const Icon(Icons.how_to_reg_outlined),
                  label: Text(l10n.admitStudentAction),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadAdmissions, error: e, icon: Icons.how_to_reg_outlined),
            data: (items) {
              final pending = items.where((a) => a['status'] == 'PENDING_REVIEW' || a['status'] == 'PENDING').toList();
              return ErpSectionCard(
                title: l10n.hmPendingApplications,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final a in pending)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${a['applicantName'] ?? ''} — ${a['classApplied'] ?? ''}'),
                        subtitle: Text(l10n.hmApplicationMeta(
                          '${a['submittedDate'] ?? ''}',
                          '${a['documentsStatus'] ?? ''}',
                          '${a['status'] ?? ''}',
                        )),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () => _review(context, ref, a['id'] as String, 'REJECTED'),
                              child: Text(l10n.hmReject),
                            ),
                            FilledButton(
                              onPressed: () => _review(context, ref, a['id'] as String, 'APPROVED'),
                              child: Text(l10n.hmApprove),
                            ),
                          ],
                        ),
                      ),
                    if (pending.isEmpty) Text(l10n.hmNoPendingApplications),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class HeadmasterStudentsPage extends ConsumerStatefulWidget {
  const HeadmasterStudentsPage({super.key});
  @override
  ConsumerState<HeadmasterStudentsPage> createState() => _HeadmasterStudentsPageState();
}

class _HeadmasterStudentsPageState extends ConsumerState<HeadmasterStudentsPage> {
  String? _classFilter;
  String? _streamFilter;
  String? _statusFilter;

  void _applyFilters() {
    ref.read(headmasterStudentFiltersProvider.notifier).state = (
      className: _classFilter,
      stream: _streamFilter,
      status: _statusFilter,
    );
  }

  Future<void> _action(String id, String action, {String? newClass, String? newStream}) async {
    if (action == 'VIEW') {
      final registry = ref.read(studentsProvider).value ?? [];
      final match = registry.where((s) => s.id == id).firstOrNull;
      if (match != null && mounted) {
        context.go('/students/${match.id}');
      }
      return;
    }
    await ref.read(headmasterRepositoryProvider).studentAction({
      'id': id,
      'action': action,
      if (newClass != null) 'newClass': newClass,
      if (newStream != null) 'newStream': newStream,
    });
    ref.invalidate(headmasterStudentsProvider);
    _refreshDashboard(ref);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hmActionApplied(action))));
  }

  void _openProfile(Map<String, dynamic> row) {
    final registry = ref.read(studentsProvider).value ?? [];
    final admissionNo = row['admissionNo'] as String? ?? '';
    final match = registry.where((s) => s.admissionNo == admissionNo).firstOrNull ??
        registry.where((s) => s.id == row['id']).firstOrNull;
    if (match != null) {
      context.go('/students/${match.id}');
      return;
    }
    final id = row['id'] as String?;
    if (id != null && id.startsWith('std-')) {
      context.go('/students/$id');
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hmFullProfileFromRegistry)));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(headmasterStudentsProvider);
    final registryAsync = ref.watch(studentsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmStudentsTitle,
      subtitle: l10n.hmStudentsSubtitle,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go('/students/batch'),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(l10n.batchRegistration),
        ),
        FilledButton.tonalIcon(
          onPressed: () => context.go('/students/admit'),
          icon: const Icon(Icons.person_add_alt_1, size: 18),
          label: Text(l10n.addStudent),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
        ErpSectionCard(title: l10n.hmFilters, child: Column(children: [
          AcademicClassDropdown(
            allowNull: true,
            nullLabel: l10n.hmAllClasses,
            value: _classFilter,
            decoration: InputDecoration(labelText: l10n.hmClass, border: const OutlineInputBorder()),
            onChanged: (v) => setState(() => _classFilter = v),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _streamFilter,
            decoration: InputDecoration(labelText: l10n.hmStream, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.hmAllStreams)),
              DropdownMenuItem(value: 'A', child: Text(l10n.streamWithCode('A'))),
              DropdownMenuItem(value: 'B', child: Text(l10n.streamWithCode('B'))),
              DropdownMenuItem(value: 'C', child: Text(l10n.streamWithCode('C'))),
            ],
            onChanged: (v) => setState(() => _streamFilter = v),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _statusFilter,
            decoration: InputDecoration(labelText: l10n.hmStatus, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: null, child: Text(l10n.hmAllStatuses)),
              DropdownMenuItem(value: 'ACTIVE', child: Text(l10n.hmActive)),
              DropdownMenuItem(value: 'SUSPENDED', child: Text(l10n.hmSuspended)),
              DropdownMenuItem(value: 'PENDING_ACTIVATION', child: Text(l10n.hmPendingActivation)),
              DropdownMenuItem(value: 'WITHDRAWN', child: Text(l10n.hmWithdrawn)),
            ],
            onChanged: (v) => setState(() => _statusFilter = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _applyFilters, child: Text(l10n.hmApplyFilters)),
        ])),
        const SizedBox(height: AppSpacing.lg),
        async.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadStudents, error: e, icon: Icons.school_outlined),
          data: (items) {
            final registry = registryAsync.value ?? [];
            final display = registry.isNotEmpty
                ? registry
                    .map(
                      (s) => {
                        'id': s.id,
                        'fullName': s.fullName,
                        'className': s.className,
                        'streamName': s.streamName,
                        'admissionNo': s.admissionNo,
                        'status': s.studentStatus,
                        'boardingStatus': s.studentType,
                      },
                    )
                    .toList()
                : items;
            return ErpSectionCard(
              title: l10n.hmStudentDirectory,
              subtitle: registry.isNotEmpty ? l10n.hmTapStudentProfile : null,
              child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
                for (final s in display)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${s['fullName'] ?? ''} (${s['className'] ?? ''} ${s['streamName'] ?? ''})'),
                    subtitle: Text(l10n.hmStudentDirectoryEntry(
                      '${s['admissionNo'] ?? ''}',
                      '${s['status'] ?? ''}',
                      '${s['boardingStatus'] ?? ''}',
                    )),
                    onTap: () => _openProfile(s),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) => _action(s['id'] as String, action),
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'VIEW', child: Text(l10n.hmViewProfile)),
                        PopupMenuItem(value: 'ACTIVATE', child: Text(l10n.hmActivate)),
                        PopupMenuItem(value: 'SUSPEND', child: Text(l10n.hmSuspend)),
                        PopupMenuItem(value: 'PROMOTE', child: Text(l10n.hmPromote)),
                        PopupMenuItem(value: 'WITHDRAW', child: Text(l10n.hmWithdraw)),
                        PopupMenuItem(value: 'RE_ADMIT', child: Text(l10n.hmReadmit)),
                      ],
                    ),
                  ),
                if (display.isEmpty) Text(l10n.hmNoStudentsMatchFilters),
              ]),
            );
          },
        ),
      ]),
    );
  }
}

class HeadmasterAcademicsPage extends ConsumerWidget {
  const HeadmasterAcademicsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterAcademicsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmAcademicsTitle,
      subtitle: l10n.hmAcademicsSubtitle,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadAcademics, error: e, icon: Icons.menu_book_outlined),
        data: (data) {
          final classResults = (data['classResults'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final subjectResults = (data['subjectResults'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final performance = data['schoolPerformance'] as Map<String, dynamic>? ?? {};
          final pending = _headmasterPendingApprovalLabels(l10n, data['pendingApprovals']);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            ErpSectionCard(title: l10n.hmSchoolPerformance, child: Column(children: [
              _InfoRow(l10n.hmSchoolAverage, '${performance['average'] ?? '—'}%'),
              _InfoRow(l10n.passRateLabel, '${performance['passRate'] ?? '—'}%'),
              _InfoRow(l10n.hmRanking, performance['ranking'] as String? ?? '—'),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmClassResults, child: Column(children: [
              for (final c in classResults)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(c['className'] as String? ?? ''),
                  subtitle: Text(l10n.hmClassResultSummary('${c['average'] ?? '—'}', '${c['passRate'] ?? '—'}')),
                ),
              if (classResults.isEmpty) Text(l10n.hmNoClassResults),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmSubjectResults, child: Column(children: [
              for (final s in subjectResults)
                _InfoRow(s['subject'] as String? ?? '', '${s['average'] ?? '—'}%'),
              if (subjectResults.isEmpty) Text(l10n.hmNoSubjectResults),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmPendingAcademicApprovals, child: Column(children: [
              for (final p in pending)
                ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.pending_actions_outlined, color: AppColors.warning), title: Text(p)),
              if (pending.isEmpty) Text(l10n.hmNoPendingApprovals),
            ])),
          ]);
        },
      ),
    );
  }
}

class HeadmasterStaffPage extends ConsumerStatefulWidget {
  const HeadmasterStaffPage({super.key});
  @override
  ConsumerState<HeadmasterStaffPage> createState() => _HeadmasterStaffPageState();
}

class _HeadmasterStaffPageState extends ConsumerState<HeadmasterStaffPage> {
  final _approvedLeave = <String>{};

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(headmasterStaffProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmStaffTitle,
      subtitle: l10n.hmStaffSubtitle,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadStaff, error: e, icon: Icons.groups_outlined),
        data: (data) {
          final teachers = (data['teachers'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final nonTeaching = (data['nonTeachingStaff'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final leaveRequests = (data['leaveRequests'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final attendance = data['attendanceToday'] as Map<String, dynamic>? ?? {};

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            ErpSectionCard(title: l10n.hmAttendanceToday, child: Column(children: [
              _InfoRow(l10n.hmPresent, '${attendance['present'] ?? '—'}'),
              _InfoRow(l10n.hmAbsent, '${attendance['absent'] ?? '—'}'),
              _InfoRow(l10n.hmOnLeave, '${attendance['onLeave'] ?? '—'}'),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmTeachingStaff, child: Column(children: [
              for (final t in teachers)
                ListTile(contentPadding: EdgeInsets.zero, title: Text(t['name'] as String? ?? ''), subtitle: Text('${t['department'] ?? ''} · ${t['status'] ?? ''}')),
              if (teachers.isEmpty) Text(l10n.hmNoTeachersListed),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmNonTeachingStaff, child: Column(children: [
              for (final t in nonTeaching)
                ListTile(contentPadding: EdgeInsets.zero, title: Text(t['name'] as String? ?? ''), subtitle: Text('${t['role'] ?? ''} · ${t['status'] ?? ''}')),
              if (nonTeaching.isEmpty) Text(l10n.hmNoNonTeachingStaffListed),
            ])),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmLeaveRequests, child: Column(children: [
              for (final l in leaveRequests)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l['staffName'] as String? ?? ''),
                  subtitle: Text(l10n.hmDaysReasonStatus(
                    '${l['days'] ?? ''}',
                    '${l['reason'] ?? ''}',
                    _approvedLeave.contains(l['staffName']) ? l10n.approvedLabel : '${l['status'] ?? ''}',
                  )),
                  trailing: l['status'] == 'PENDING' && !_approvedLeave.contains(l['staffName'])
                      ? FilledButton(onPressed: () {
                          setState(() => _approvedLeave.add(l['staffName'] as String));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.hmLeaveApprovedFor('${l['staffName']}'))));
                        }, child: Text(l10n.hmApprove))
                      : null,
                ),
              if (leaveRequests.isEmpty) Text(l10n.hmNoLeaveRequests),
            ])),
          ]);
        },
      ),
    );
  }
}

class HeadmasterDisciplinePage extends ConsumerWidget {
  const HeadmasterDisciplinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterDisciplineProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navDiscipline,
      subtitle: l10n.hmDisciplineSubtitle,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadDisciplineData, error: e, icon: Icons.gavel_outlined),
        data: (data) {
          final cases = (data['cases'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final expulsions = (data['expulsions'] as List<dynamic>? ?? [])
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            ErpSectionCard(title: l10n.hmSummary, child: Column(children: [
              _InfoRow(l10n.hmWarnings, '${data['warnings'] ?? '—'}'),
              _InfoRow(l10n.hmSuspensionsPending, '${data['suspensionsPending'] ?? '—'}'),
              _InfoRow(l10n.hmExpulsionsPending, '${data['expulsionsPending'] ?? '—'}'),
              _InfoRow(l10n.hmInvestigationReports, '${data['investigationReports'] ?? '—'}'),
            ])),
            if (expulsions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: 'Expulsion Recommendations (${expulsions.length})',
                child: Column(
                  children: [
                    for (final ex in expulsions)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.report_outlined,
                          color: ex['status'] == 'PENDING' ? AppColors.danger : AppColors.success,
                        ),
                        title: Text('${ex['studentName'] ?? ''} · ${ex['status'] ?? 'PENDING'}'),
                        subtitle: Text('${ex['summary'] ?? ex['reason'] ?? ''} (${ex['recommendationDate'] ?? ''})'),
                        trailing: ex['status'] == 'PENDING'
                            ? Wrap(
                                spacing: 6,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      await ref.read(headmasterRepositoryProvider).decideExpulsion(
                                            '${ex['id']}',
                                            approve: true,
                                          );
                                      ref.invalidate(headmasterDisciplineProvider);
                                      _refreshDashboard(ref);
                                    },
                                    child: const Text('Approve'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      await ref.read(headmasterRepositoryProvider).decideExpulsion(
                                            '${ex['id']}',
                                            approve: false,
                                          );
                                      ref.invalidate(headmasterDisciplineProvider);
                                      _refreshDashboard(ref);
                                    },
                                    child: const Text('Reject'),
                                  ),
                                ],
                              )
                            : Chip(label: Text('${ex['status']}')),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(title: l10n.hmDisciplineCases, child: Column(children: [
              for (final c in cases)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.gavel_outlined, color: c['status'] == 'EXPULSION_PENDING' ? AppColors.danger : AppColors.warning),
                  title: Text(c['studentName'] as String? ?? ''),
                  subtitle: Text('${c['offence'] ?? ''} · ${c['status'] ?? ''}'),
                ),
              if (cases.isEmpty) Text(l10n.hmNoActiveCases),
            ])),
          ]);
        },
      ),
    );
  }
}

class HeadmasterCommunicationsPage extends ConsumerWidget {
  const HeadmasterCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navCommunication,
      subtitle: l10n.communicationCenterDirectCommunication,
      child: ErpSectionCard(
        title: l10n.hmSendMessage,
        child: const CommunicationSendCard(),
      ),
    );
  }
}

class HeadmasterHostelPage extends ConsumerWidget {
  const HeadmasterHostelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterHostelProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmHostelTitle,
      subtitle: l10n.hmHostelOversight,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadHostelData, error: e, icon: Icons.night_shelter_outlined),
        data: (data) {
          final allocation = data['roomAllocation'] as Map<String, dynamic>? ?? {};
          return ErpSectionCard(title: l10n.hmHostelOverview, child: Column(children: [
            _InfoRow(l10n.hmReportFrom, data['reportFrom'] as String? ?? '—'),
            _InfoRow(l10n.hmOccupancy, '${data['occupancyPercent'] ?? '—'}%'),
            _InfoRow(l10n.hmTotalBeds, '${data['totalBeds'] ?? '—'}'),
            _InfoRow(l10n.hmOccupiedBeds, '${data['occupiedBeds'] ?? '—'}'),
            _InfoRow(l10n.hmAllocatedRooms, '${allocation['allocated'] ?? '—'}'),
            _InfoRow(l10n.hmAvailableRooms, '${allocation['available'] ?? '—'}'),
            _InfoRow(l10n.hmWelfareReports, '${data['welfareReports'] ?? '—'}'),
            _InfoRow(l10n.hmDisciplineReports, '${data['disciplineReports'] ?? '—'}'),
          ]));
        },
      ),
    );
  }
}

class HeadmasterSecurityPage extends ConsumerWidget {
  const HeadmasterSecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterSecurityProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navSecurity,
      subtitle: l10n.hmSecurityOversight,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadSecurityData, error: e, icon: Icons.security_outlined),
        data: (data) => ErpSectionCard(title: l10n.hmSecurityOverview, child: Column(children: [
          _InfoRow(l10n.hmReportFrom, data['reportFrom'] as String? ?? '—'),
          _InfoRow(l10n.hmVisitorLogsToday, '${data['visitorLogsToday'] ?? '—'}'),
          _InfoRow(l10n.hmSecurityIncidents, '${data['securityIncidents'] ?? '—'}'),
          _InfoRow(l10n.hmInvestigationReports, '${data['investigationReports'] ?? '—'}'),
          _InfoRow(l10n.hmEmergencyReports, '${data['emergencyReports'] ?? '—'}'),
        ])),
      ),
    );
  }
}

class HeadmasterHealthPage extends ConsumerWidget {
  const HeadmasterHealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterHealthProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navHealth,
      subtitle: l10n.hmSchoolHealthOversight,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadHealthData, error: e, icon: Icons.local_hospital_outlined),
        data: (data) => ErpSectionCard(title: l10n.hmHealthOverview, child: Column(children: [
          _InfoRow(l10n.hmReportFrom, data['reportFrom'] as String? ?? '—'),
          _InfoRow(l10n.hmClinicVisitsToday, '${data['clinicVisitsToday'] ?? '—'}'),
          _InfoRow(l10n.hmMedicalEmergencies, '${data['medicalEmergencies'] ?? '—'}'),
          _InfoRow(l10n.hmHospitalReferrals, '${data['hospitalReferrals'] ?? '—'}'),
          _InfoRow(l10n.hmHealthAlerts, '${data['healthAlerts'] ?? '—'}'),
        ])),
      ),
    );
  }
}

class HeadmasterTransportPage extends ConsumerWidget {
  const HeadmasterTransportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterTransportProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navTransport,
      subtitle: l10n.hmTransportOversight,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadTransportData, error: e, icon: Icons.directions_bus_outlined),
        data: (data) {
          final transport = data['studentTransportReports'] as Map<String, dynamic>? ?? {};
          return ErpSectionCard(title: l10n.hmTransportOverview, child: Column(children: [
            _InfoRow(l10n.hmReportFrom, data['reportFrom'] as String? ?? '—'),
            _InfoRow(l10n.hmActiveVehicles, '${data['activeVehicles'] ?? '—'}'),
            _InfoRow(l10n.hmRoutesOnSchedule, '${data['routesOnSchedule'] ?? '—'}'),
            _InfoRow(l10n.hmDriverReports, '${data['driverReports'] ?? '—'}'),
            _InfoRow(l10n.hmBoardersOnTransport, '${transport['boarders'] ?? '—'}'),
            _InfoRow(l10n.hmDayScholarsOnBus, '${transport['dayScholarsOnBus'] ?? '—'}'),
          ]));
        },
      ),
    );
  }
}

class HeadmasterKitchenPage extends ConsumerWidget {
  const HeadmasterKitchenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterKitchenProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navKitchen,
      subtitle: l10n.hmKitchenOversight,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadKitchenData, error: e, icon: Icons.restaurant_outlined),
        data: (data) => ErpSectionCard(title: l10n.hmKitchenOverview, child: Column(children: [
          _InfoRow(l10n.hmReportFrom, data['reportFrom'] as String? ?? '—'),
          _InfoRow(l10n.hmMealPlansToday, '${data['mealPlansToday'] ?? '—'}'),
          _InfoRow(l10n.hmFoodConsumptionKg, '${data['foodConsumptionKg'] ?? '—'}'),
          _InfoRow(l10n.hmInventoryStatus, data['inventoryStatus'] as String? ?? '—'),
        ])),
      ),
    );
  }
}

class HeadmasterReportCardsPage extends ConsumerWidget {
  const HeadmasterReportCardsPage({super.key});

  Future<void> _approveAll(BuildContext context, WidgetRef ref) async {
    try {
      final items = await ref.read(headmasterRepositoryProvider).approveAllReportCards();
      ref.invalidate(headmasterPendingReportCardsProvider);
      ref.invalidate(headmasterApprovalsProvider);
      invalidateHeadmasterProviders(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hmReportCardsReleasedCount(items.length))),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }

  Future<void> _approveOne(BuildContext context, WidgetRef ref, Map<String, dynamic> card) async {
    final id = card['id'] as String? ?? '';
    if (id.isEmpty) return;
    try {
      await ref.read(headmasterRepositoryProvider).decideApproval({
        'id': 'hm-rc-$id',
        'decision': 'APPROVED',
      });
      ref.invalidate(headmasterPendingReportCardsProvider);
      ref.invalidate(headmasterApprovalsProvider);
      invalidateHeadmasterProviders(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hmStudentReportCardReleased('${card['studentName']}'))),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterPendingReportCardsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmReportCardApprovalsTitle,
      subtitle: l10n.hmReportCardApprovalsSubtitle,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadReportCards, error: e, icon: Icons.description_outlined),
        data: (items) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: FilledButton.icon(
                  onPressed: () => _approveAll(context, ref),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.hmReleaseAllToParents(items.length)),
                ),
              ),
            ErpSectionCard(
              title: l10n.hmAwaitingYourApproval,
              child: Column(
                children: [
                  for (final card in items)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(card['studentName'] as String? ?? ''),
                      subtitle: Text(l10n.hmReportCardSummary(
                        '${card['className'] ?? ''}',
                        '${card['term'] ?? ''}',
                        '${card['average'] ?? '—'}',
                        '${card['grade'] ?? ''}',
                      )),
                      trailing: FilledButton.tonal(
                        onPressed: () => _approveOne(context, ref, card),
                        child: Text(l10n.hmRelease),
                      ),
                    ),
                  if (items.isEmpty)
                    ErpEmptyState(
                      title: l10n.hmNoReportCardsPending,
                      message: l10n.hmReportCardsPendingMessage,
                      icon: Icons.description_outlined,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeadmasterApprovalsPage extends ConsumerStatefulWidget {
  const HeadmasterApprovalsPage({super.key});
  @override
  ConsumerState<HeadmasterApprovalsPage> createState() => _HeadmasterApprovalsPageState();
}

class _HeadmasterApprovalsPageState extends ConsumerState<HeadmasterApprovalsPage> {
  final _comment = TextEditingController();
  String? _selectedId;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _decide(String id, String decision) async {
    await ref.read(headmasterRepositoryProvider).decideApproval({
      'id': id,
      'decision': decision,
      'comment': _comment.text.trim(),
    });
    ref.invalidate(headmasterApprovalsProvider);
    _refreshDashboard(ref);
    setState(() {
      _selectedId = null;
      _comment.clear();
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.hmRequestDecision(decision.toLowerCase()))));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(headmasterApprovalsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmApprovalCenter,
      subtitle: l10n.hmUnifiedApprovalCenter,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadApprovals, error: e, icon: Icons.fact_check_outlined),
        data: (items) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          if (_selectedId != null)
            ErpSectionCard(title: l10n.hmDecisionComment, child: Column(children: [
              TextField(controller: _comment, decoration: InputDecoration(labelText: l10n.hmCommentOptional, border: const OutlineInputBorder()), maxLines: 2),
              const SizedBox(height: AppSpacing.lg),
              Row(children: [
                TextButton(onPressed: () => setState(() => _selectedId = null), child: Text(l10n.cancel)),
                const SizedBox(width: AppSpacing.md),
                TextButton(onPressed: () => _decide(_selectedId!, 'REJECTED'), child: Text(l10n.hmReject)),
                const SizedBox(width: AppSpacing.md),
                FilledButton(onPressed: () => _decide(_selectedId!, 'APPROVED'), child: Text(l10n.hmApprove)),
              ]),
            ])),
          if (_selectedId != null) const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.hmPendingRecentApprovals,
            child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
              for (final a in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    a['status'] == 'PENDING' ? Icons.pending_actions_outlined : Icons.check_circle_outline,
                    color: a['status'] == 'PENDING' ? AppColors.warning : AppColors.info,
                  ),
                  title: Text(a['title'] as String? ?? ''),
                  subtitle: Text(l10n.hmApprovalRequestMeta(
                    '${a['category'] ?? ''}',
                    '${a['requestedBy'] ?? ''}',
                    '${a['requestDate'] ?? ''}',
                    '${a['priority'] ?? ''}',
                    '${a['status'] ?? ''}',
                  )),
                  isThreeLine: true,
                  trailing: a['status'] == 'PENDING'
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          TextButton(onPressed: () => setState(() => _selectedId = a['id'] as String), child: Text(l10n.hmDecide)),
                        ])
                      : null,
                ),
              if (items.isEmpty) Text(l10n.hmNoApprovalRequests),
            ]),
          ),
        ]),
      ),
    );
  }
}

class HeadmasterReportsPage extends ConsumerWidget {
  const HeadmasterReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterReportsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.navReports,
      subtitle: l10n.hmReportsModule,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadReports, error: e, icon: Icons.assessment_outlined),
        data: (data) {
          final categories = <String, List<dynamic>>{
            l10n.hmStudentReports: data['studentReports'] as List<dynamic>? ?? [],
            l10n.hmAcademicReports: data['academicReports'] as List<dynamic>? ?? [],
            l10n.hmStaffReports: data['staffReports'] as List<dynamic>? ?? [],
            l10n.hmDisciplineReports: data['disciplineReports'] as List<dynamic>? ?? [],
            l10n.hmOperationalReports: data['operationalReports'] as List<dynamic>? ?? [],
          };
          final exportFormats = (data['exportFormats'] as List<dynamic>? ?? ['PDF', 'Excel', 'CSV']).cast<String>();

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            for (final entry in categories.entries) ...[
              ErpSectionCard(
                title: entry.key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final report in entry.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('• $report'),
                      ),
                    if (entry.value.isEmpty) Text(l10n.hmNoReportsInCategory),
                    if (entry.value.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final report in entry.value)
                            for (final format in exportFormats)
                              OutlinedButton.icon(
                                onPressed: () => exportHeadmasterReport(
                                  ref,
                                  context,
                                  reportType: report.toString().toLowerCase().replaceAll(' ', '-'),
                                  format: format,
                                ),
                                icon: Icon(
                                  format == 'PDF' ? Icons.picture_as_pdf_outlined : format == 'Excel' ? Icons.table_chart_outlined : Icons.description_outlined,
                                  size: 16,
                                ),
                                label: Text(l10n.hmReportExportButton(report.toString().split(' ').first, format)),
                              ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ]);
        },
      ),
    );
  }
}

class HeadmasterAuditPage extends ConsumerWidget {
  const HeadmasterAuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(headmasterAuditLogsProvider);
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmAuditLogs,
      subtitle: l10n.hmAuditLogs,
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => ErpEmptyState(title: l10n.hmCouldNotLoadAuditLogs, error: e, icon: Icons.history_outlined),
        data: (items) => ErpSectionCard(
          title: l10n.hmRecentActivity,
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            for (final e in items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history, color: AppColors.info),
                title: Text(e['action'] as String? ?? ''),
                subtitle: Text(l10n.hmAuditEntryMeta(
                  '${e['userName'] ?? ''}',
                  '${e['module'] ?? ''}',
                  '${e['timestamp'] ?? ''}',
                  '${e['previousValue'] ?? ''}',
                  '${e['newValue'] ?? ''}',
                )),
                isThreeLine: true,
              ),
            if (items.isEmpty) Text(l10n.hmNoAuditEntries),
          ]),
        ),
      ),
    );
  }
}

List<String> _headmasterPendingApprovalLabels(dynamic l10n, dynamic raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
  }
  if (raw is Map) {
    final pending = raw.cast<String, dynamic>();
    final lines = <String>[];
    void add(String key, String label) {
      final value = pending[key];
      final count = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
      if (count > 0) lines.add(l10n.hmCountWithLabel(count, label));
    }

    add('pendingAdmissions', l10n.hmPendingAdmissionsLabel);
    add('timetableApprovals', l10n.hmPendingTimetableApprovalsLabel);
    add('marksApprovals', l10n.hmPendingMarksApprovalsLabel);
    add('promotionApprovals', l10n.hmPendingPromotionApprovalsLabel);
    add('reportCardApprovals', l10n.hmPendingReportCardReleasesLabel);
    return lines;
  }
  return const [];
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          SizedBox(width: 180, child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
