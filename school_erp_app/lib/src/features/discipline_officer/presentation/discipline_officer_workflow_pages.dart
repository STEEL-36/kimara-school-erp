import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/discipline_officer/data/discipline_officer_repository.dart';
import 'package:school_erp_app/src/features/discipline_officer/providers/discipline_officer_provider.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class DisciplineOfficerCasesPage extends ConsumerWidget {
  const DisciplineOfficerCasesPage({super.key});

  static const _statuses = ['OPEN', 'INVESTIGATING', 'RESOLVED', 'CLOSED'];
  static const _severities = ['LOW', 'MEDIUM', 'HIGH'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final casesAsync = ref.watch(disciplineOfficerCasesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hmDisciplineCases,
      subtitle: l10n.doCasesPageSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _createCase(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.doNewCase),
        ),
      ],
      child: casesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.doNoCases,
              message: l10n.doNoCasesMessage,
              icon: Icons.folder_open_outlined,
              action: FilledButton(onPressed: () => _createCase(context, ref), child: Text(l10n.doNewCase)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final c = items[i];
              final status = c['status'] as String? ?? 'OPEN';
              final severity = c['severity'] as String? ?? 'MEDIUM';
              return Card(
                child: ListTile(
                  title: Text(c['studentName'] as String? ?? l10n.studentLabel),
                  subtitle: Text('${c['className'] ?? ''} · ${c['description'] ?? ''}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Chip(label: Text(severity), backgroundColor: AppColors.warning.withValues(alpha: 0.15)),
                      Text(status, style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                  onTap: () => _caseActions(context, ref, c),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createCase(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController();
    String? className;
    final descCtrl = TextEditingController();
    var severity = _severities[1];
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setState) => AlertDialog(
              title: Text(l10n.doNewDisciplineCase),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: InputDecoration(labelText: l10n.attendanceStudentName)),
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => setState(() => className = v),
                  ),
                  TextField(controller: descCtrl, decoration: InputDecoration(labelText: l10n.doDescription), maxLines: 3),
                  DropdownButtonFormField<String>(
                    initialValue: severity,
                    items: [for (final s in _severities) DropdownMenuItem(value: s, child: Text(s))],
                    onChanged: (v) => setState(() => severity = v ?? severity),
                    decoration: InputDecoration(labelText: l10n.doSeverity),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.createLabel)),
              ],
            ),
          );
        },
      ),
    );
    if (saved != true) return;
    await ref.read(disciplineOfficerRepositoryProvider).createCase({
      'studentName': nameCtrl.text.trim(),
      'className': className ?? '',
      'description': descCtrl.text.trim(),
      'severity': severity,
      'status': 'OPEN',
    });
    ref.invalidate(disciplineOfficerCasesProvider);
  }

  Future<void> _caseActions(BuildContext context, WidgetRef ref, Map<String, dynamic> c) async {
    final l10n = context.l10n;
    final caseId = c['id'] as String? ?? '';
    if (caseId.isEmpty) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(c['studentName'] as String? ?? l10n.doCaseLabel), subtitle: Text(caseId)),
            for (final s in _statuses)
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l10n.doSetStatus(s)),
                onTap: () => Navigator.pop(ctx, 'status:$s'),
              ),
            ListTile(
              leading: const Icon(Icons.note_add_outlined),
              title: Text(l10n.doAddInvestigationNote),
              onTap: () => Navigator.pop(ctx, 'note'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    final repo = ref.read(disciplineOfficerRepositoryProvider);
    if (action.startsWith('status:')) {
      await repo.updateCaseStatus({'caseId': caseId, 'status': action.split(':').last});
    } else if (action == 'note') {
      final noteCtrl = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.doInvestigationNote),
          content: TextField(controller: noteCtrl, maxLines: 4, decoration: InputDecoration(labelText: l10n.notesLabel)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.save)),
          ],
        ),
      );
      if (ok == true) {
        await repo.addInvestigationNote({'caseId': caseId, 'note': noteCtrl.text.trim()});
      }
    }
    ref.invalidate(disciplineOfficerCasesProvider);
  }
}

class DisciplineOfficerWarningsPage extends ConsumerWidget {
  const DisciplineOfficerWarningsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final warningsAsync = ref.watch(disciplineOfficerWarningsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.doModWarningsTitle,
      subtitle: l10n.doWarningsPageSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _issue(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.doIssueWarning),
        ),
      ],
      child: warningsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.doNoWarnings,
              message: l10n.doNoWarningsMessage,
              icon: Icons.warning_amber_outlined,
              action: FilledButton(onPressed: () => _issue(context, ref), child: Text(l10n.doIssueWarning)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final w = items[i];
              return Card(
                child: ListTile(
                  title: Text(w['studentName'] as String? ?? l10n.studentLabel),
                  subtitle: Text('${w['reason'] ?? ''}\n${w['issuedDate'] ?? ''}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _issue(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.doIssueWarning),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: l10n.attendanceStudentName)),
            TextField(controller: reasonCtrl, decoration: InputDecoration(labelText: l10n.reasonLabel), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.doIssue)),
        ],
      ),
    );
    if (saved != true) return;
    await ref.read(disciplineOfficerRepositoryProvider).issueWarning({
      'studentName': nameCtrl.text.trim(),
      'reason': reasonCtrl.text.trim(),
      'issuedDate': DateTime.now().toIso8601String().split('T').first,
    });
    ref.invalidate(disciplineOfficerWarningsProvider);
  }
}

class DisciplineOfficerReportsPage extends ConsumerWidget {
  const DisciplineOfficerReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reportsAsync = ref.watch(disciplineOfficerReportsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.hmDisciplineReports,
      subtitle: l10n.doReportsPageSubtitle,
      showBack: true,
      child: reportsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.error, error: e, icon: Icons.error_outline),
        data: (data) {
          final kpis = [
            (l10n.doKpiOpenCases, data['openCases']),
            (l10n.doKpiWarningsTerm, data['warningsThisTerm']),
            (l10n.doKpiSuspensions, data['activeSuspensions']),
            (l10n.doKpiReferrals, data['pendingReferrals']),
          ];
          return ListView(
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final (label, value) in kpis)
                    SizedBox(
                      width: 220,
                      child: ErpStatCard(label: label, value: '${value ?? 0}', icon: Icons.analytics_outlined),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              if ((data['summary'] as String?)?.isNotEmpty == true)
                Card(child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(data['summary'] as String))),
            ],
          );
        },
      ),
    );
  }
}

class DisciplineOfficerInvestigationsPage extends ConsumerWidget {
  const DisciplineOfficerInvestigationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doModInvestigationsTitle,
      subtitle: l10n.doInvestigationsPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerCasesProvider),
      onRetry: () => ref.invalidate(disciplineOfficerCasesProvider),
      emptyIcon: Icons.manage_search_outlined,
      filter: (items) => items.where((c) => (c['status'] as String? ?? '').toUpperCase() == 'INVESTIGATING').toList(),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['className', 'class'])} · ${RoleWorkflowKit.pick(i, ['description', 'notes'])}',
      trailing: (i) => Chip(label: Text(RoleWorkflowKit.pick(i, ['severity'], fallback: 'MEDIUM'))),
    );
  }
}

class DisciplineOfficerBehaviorPage extends ConsumerWidget {
  const DisciplineOfficerBehaviorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doBehaviorPageTitle,
      subtitle: l10n.doBehaviorPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerReferralsProvider),
      onRetry: () => ref.invalidate(disciplineOfficerReferralsProvider),
      emptyIcon: Icons.psychology_outlined,
      createLabel: l10n.doNewReferral,
      onCreate: () => _createReferral(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['reason', 'incident'])} · ${RoleWorkflowKit.pick(i, ['status', 'referredAt'])}',
    );
  }

  Future<void> _createReferral(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doBehaviorReferral,
      fields: [
        ('studentName', l10n.attendanceStudentName),
        ('reason', l10n.reasonLabel),
        ('className', l10n.hmClass),
      ],
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).createReferral(form);
    ref.invalidate(disciplineOfficerReferralsProvider);
    RoleWorkflowKit.snack(context, l10n.doReferralRecorded);
  }
}

class DisciplineOfficerSuspensionsPage extends ConsumerWidget {
  const DisciplineOfficerSuspensionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doModSuspensionsTitle,
      subtitle: l10n.doSuspensionsPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerSuspensionsProvider),
      onRetry: () => ref.invalidate(disciplineOfficerSuspensionsProvider),
      emptyIcon: Icons.pause_circle_outline,
      createLabel: l10n.doCreateSuspension,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['reason', 'notes'])} · ${RoleWorkflowKit.pick(i, ['startDate', 'endDate'])}',
      trailing: (i) => Chip(label: Text(RoleWorkflowKit.pick(i, ['status'], fallback: 'ACTIVE'))),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doSuspensionTitle,
      fields: [
        ('studentName', l10n.attendanceStudentName),
        ('reason', l10n.reasonLabel),
        ('startDate', l10n.examinationsStartDate),
        ('endDate', l10n.examinationsEndDate),
      ],
      submitLabel: l10n.save,
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).createSuspension(form);
    ref.invalidate(disciplineOfficerSuspensionsProvider);
    RoleWorkflowKit.snack(context, l10n.doSuspensionRecorded);
  }
}

class DisciplineOfficerExpulsionsPage extends ConsumerWidget {
  const DisciplineOfficerExpulsionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doExpulsionsPageTitle,
      subtitle: l10n.doExpulsionsPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerExpulsionsProvider),
      onRetry: () => ref.invalidate(disciplineOfficerExpulsionsProvider),
      emptyIcon: Icons.block_outlined,
      createLabel: l10n.doRecommendExpulsion,
      onCreate: () => _recommend(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['reason', 'notes'])} · ${RoleWorkflowKit.pick(i, ['status', 'recommendedAt'])}',
    );
  }

  Future<void> _recommend(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doExpulsionRecommendation,
      fields: [
        ('studentName', l10n.attendanceStudentName),
        ('reason', l10n.reasonLabel),
        ('notes', l10n.doSupportingNotes),
      ],
      submitLabel: l10n.save,
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).recommendExpulsion(form);
    ref.invalidate(disciplineOfficerExpulsionsProvider);
    RoleWorkflowKit.snack(context, l10n.doExpulsionRecommended);
  }
}

class DisciplineOfficerReferralsPage extends ConsumerWidget {
  const DisciplineOfficerReferralsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doModReferralsTitle,
      subtitle: l10n.doReferralsPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerReferralsProvider),
      onRetry: () => ref.invalidate(disciplineOfficerReferralsProvider),
      emptyIcon: Icons.forward_outlined,
      createLabel: l10n.doLogReferral,
      onCreate: () => _create(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['reason', 'source'])} · ${RoleWorkflowKit.pick(i, ['status', 'referredAt'])}',
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doReferralTitle,
      fields: [
        ('studentName', l10n.attendanceStudentName),
        ('reason', l10n.reasonLabel),
        ('source', l10n.doReferredBy),
      ],
      submitLabel: l10n.save,
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).createReferral(form);
    ref.invalidate(disciplineOfficerReferralsProvider);
    RoleWorkflowKit.snack(context, l10n.doReferralLogged);
  }
}

class DisciplineOfficerCommunicationsPage extends ConsumerWidget {
  const DisciplineOfficerCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doCommunicationsPageTitle,
      subtitle: l10n.doCommunicationsPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerCommunicationsProvider),
      onRetry: () => ref.invalidate(disciplineOfficerCommunicationsProvider),
      emptyIcon: Icons.campaign_outlined,
      createLabel: l10n.doSendNotice,
      onCreate: () => _send(context, ref),
      itemTitle: (i) => '${RoleWorkflowKit.pick(i, ['subject', 'title'])} · ${RoleWorkflowKit.pick(i, ['studentName', 'recipient'])}',
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['message', 'sentAt'])} (${i['deliveryStatus'] ?? 'LOGGED'})',
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doDisciplineNotice,
      fields: [
        ('studentId', 'Student ID (for guardian auto-lookup)'),
        ('studentName', l10n.attendanceStudentName),
        ('recipient', 'Parent Phone or Email (optional if Student ID given)'),
        ('subject', 'Subject'),
        ('message', 'Message'),
      ],
      submitLabel: l10n.doSendNotice,
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).sendCommunication({
      'studentId': form['studentId'] ?? '',
      'studentName': form['studentName'] ?? '',
      'recipient': form['recipient'] ?? '',
      'channel': (form['recipient'] ?? '').contains('@') ? 'EMAIL' : 'SMS',
      'subject': form['subject']?.isNotEmpty == true ? form['subject'] : 'Discipline Notice',
      'message': form['message'] ?? '',
    });
    ref.invalidate(disciplineOfficerCommunicationsProvider);
    if (context.mounted) RoleWorkflowKit.snack(context, l10n.doNoticeSent);
  }
}

class DisciplineOfficerPositiveConductPage extends ConsumerWidget {
  const DisciplineOfficerPositiveConductPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doPositivePageTitle,
      subtitle: l10n.doPositivePageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerPositiveConductProvider),
      onRetry: () => ref.invalidate(disciplineOfficerPositiveConductProvider),
      emptyIcon: Icons.emoji_events_outlined,
      createLabel: l10n.doRecordMerit,
      onCreate: () => _record(context, ref),
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['studentName', 'name']),
      itemSubtitle: (i) => '${RoleWorkflowKit.pick(i, ['reason', 'achievement'])} · ${RoleWorkflowKit.pick(i, ['recordedAt', 'date'])}',
    );
  }

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final form = await RoleWorkflowKit.formDialog(
      context,
      title: l10n.doPositivePageTitle,
      fields: [
        ('studentName', l10n.attendanceStudentName),
        ('reason', l10n.doReasonAchievement),
      ],
      submitLabel: l10n.save,
    );
    if (form == null) return;
    await ref.read(disciplineOfficerRepositoryProvider).recordPositiveConduct({...form, 'recordedAt': DateTime.now().toIso8601String().split('T').first});
    ref.invalidate(disciplineOfficerPositiveConductProvider);
    RoleWorkflowKit.snack(context, l10n.doMeritRecorded);
  }
}

class DisciplineOfficerRulesPage extends ConsumerWidget {
  const DisciplineOfficerRulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RoleWorkflowKit.listPage(
      title: l10n.doRulesPageTitle,
      subtitle: l10n.doRulesPageSubtitle,
      itemsAsync: ref.watch(disciplineOfficerRulesProvider),
      onRetry: () => ref.invalidate(disciplineOfficerRulesProvider),
      emptyIcon: Icons.menu_book_outlined,
      itemTitle: (i) => RoleWorkflowKit.pick(i, ['title', 'rule', 'name']),
      itemSubtitle: (i) => RoleWorkflowKit.pick(i, ['description', 'category', 'section']),
    );
  }
}
