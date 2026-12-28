import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/headmaster/data/headmaster_repository.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Headmaster home — Fedena / Schoolites style: KPI dashlets + pending tasks + quick links.
class HeadmasterDashboardPage extends ConsumerWidget {
  const HeadmasterDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(headmasterDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? context.l10n.hmHeadmasterDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: context.l10n.home, subtitle: context.l10n.loading, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.home,
        showBack: false,
        child: ErpEmptyState(
          title: context.l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(headmasterDashboardProvider), child: Text(context.l10n.retry)),
        ),
      ),
      data: (data) => _HeadmasterDashboardBody(firstName: firstName, data: data),
    );
  }
}

class _HeadmasterDashboardBody extends StatelessWidget {
  const _HeadmasterDashboardBody({required this.firstName, required this.data});

  final String firstName;
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final students = data['studentStatistics'] as Map<String, dynamic>? ?? {};
    final academics = data['academicStatistics'] as Map<String, dynamic>? ?? {};
    final staff = data['staffStatistics'] as Map<String, dynamic>? ?? {};
    final discipline = data['disciplineStatistics'] as Map<String, dynamic>? ?? {};
    final pendingApprovals = _asInt(data['pendingApprovals']);
    final pendingAdmissions = _asInt(data['pendingAdmissions']);
    final expulsionsPending = _asInt(discipline['expulsionsPendingApproval']);
    final academicApprovals = _asInt(academics['pendingAcademicApprovals']);
    final pendingTotal = pendingApprovals + pendingAdmissions + expulsionsPending + academicApprovals;

    final pendingItems = <({String label, int count, String route})>[
      if (pendingAdmissions > 0) (label: context.l10n.navAdmissions, count: pendingAdmissions, route: '/headmaster/admissions'),
      if (pendingApprovals > 0) (label: context.l10n.approvals, count: pendingApprovals, route: '/headmaster/approvals'),
      if (expulsionsPending > 0) (label: context.l10n.navDiscipline, count: expulsionsPending, route: '/headmaster/discipline'),
      if (academicApprovals > 0) (label: context.l10n.navAcademics, count: academicApprovals, route: '/headmaster/academics'),
    ];

    return ErpPageScaffold(
      title: context.l10n.home,
      subtitle: context.l10n.helloName(firstName),
      scrollBody: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 880;
          final kpis = _KpiDashlets(
            studentCount: '${students['totalStudents'] ?? '—'}',
            passRate: '${academics['passRate'] ?? '—'}%',
            studentAttendance: '${academics['studentAttendancePercent'] ?? '—'}%',
            staffPresent: '${staff['teachersPresentToday'] ?? '—'}',
            pendingTotal: pendingTotal,
          );
          final tasks = _PendingDashlet(items: pendingItems);
          const links = _QuickLinksDashlet();

          if (wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                kpis,
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: tasks),
                    const SizedBox(width: AppSpacing.lg),
                    const Expanded(flex: 2, child: links),
                  ],
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              kpis,
              const SizedBox(height: AppSpacing.lg),
              tasks,
              const SizedBox(height: AppSpacing.lg),
              links,
            ],
          );
        },
      ),
    );
  }
}

/// Fedena-style KPI row (typically 4–6 tiles for school owners).
class _KpiDashlets extends StatelessWidget {
  const _KpiDashlets({
    required this.studentCount,
    required this.passRate,
    required this.studentAttendance,
    required this.staffPresent,
    required this.pendingTotal,
  });

  final String studentCount;
  final String passRate;
  final String studentAttendance;
  final String staffPresent;
  final int pendingTotal;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      ErpStatCard(label: context.l10n.studentsLabel, value: studentCount, icon: Icons.school_outlined, accentColor: SisTheme.primary),
      ErpStatCard(label: context.l10n.passRateLabel, value: passRate, icon: Icons.grade_outlined, accentColor: AppColors.info),
      ErpStatCard(label: context.l10n.attendanceLabel, value: studentAttendance, icon: Icons.fact_check_outlined, accentColor: AppColors.success),
      ErpStatCard(label: context.l10n.staffTodayLabel, value: staffPresent, icon: Icons.groups_outlined, accentColor: AppColors.secondary),
      ErpStatCard(
        label: context.l10n.pendingLabel,
        value: '$pendingTotal',
        icon: Icons.pending_actions_outlined,
        accentColor: pendingTotal > 0 ? AppColors.warning : AppColors.success,
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }
}

/// Schoolites / PowerSchool pattern: one task list, capped at 3 items.
class _PendingDashlet extends StatelessWidget {
  const _PendingDashlet({required this.items});
  final List<({String label, int count, String route})> items;

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.pendingLabel,
      subtitle: context.l10n.pendingItemsDecision,
      trailing: items.isNotEmpty
          ? TextButton(onPressed: () => context.go('/headmaster/approvals'), child: Text(context.l10n.viewAll))
          : null,
      child: items.isEmpty
          ? Text(
              context.l10n.youAreUpToDate,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.sisTextSecondary),
            )
          : Column(
              children: [
                for (var i = 0; i < items.length && i < 3; i++) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(items[i].label),
                    trailing: Text('${items[i].count}', style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: () => context.go(items[i].route),
                  ),
                  if (i < items.length - 1 && i < 2) Divider(height: 1, color: context.sisBorder),
                ],
              ],
            ),
    );
  }
}

/// Fedena quick-link chips — common admin shortcuts only.
class _QuickLinksDashlet extends StatelessWidget {
  const _QuickLinksDashlet();

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.quickLinks,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(label: Text(context.l10n.statistics), onPressed: () => context.go('/headmaster/statistics')),
          ActionChip(label: Text(context.l10n.navAdmissions), onPressed: () => context.go('/headmaster/admissions')),
          ActionChip(label: Text(context.l10n.studentsLabel), onPressed: () => context.go('/headmaster/students')),
          ActionChip(label: Text(context.l10n.navReports), onPressed: () => context.go('/headmaster/reports')),
          ActionChip(label: Text(context.l10n.supportModulesLabel), onPressed: () => context.go('/headmaster/modules')),
          ActionChip(label: Text(context.l10n.navAllModules), onPressed: () => context.go('/headmaster')),
        ],
      ),
    );
  }
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

Future<void> exportHeadmasterReport(WidgetRef ref, BuildContext context, {required String reportType, required String format}) async {
  try {
    final result = await ref.read(headmasterRepositoryProvider).exportReport(reportType: reportType, format: format);
    final fileName = result['fileName'] as String? ?? 'report';
    final content = result['content'] as String?;
    if (content != null && content.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: content));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.copiedToClipboard(fileName))));
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.exportedFileFormat(fileName, '${result['format'] ?? format}'))),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.exportFailed('$e'))));
    }
  }
}
