import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/parent_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/parent/config/parent_modules.dart';
import 'package:school_erp_app/src/features/parent/providers/parent_provider.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_dashboard.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_dashboard_layout.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_timeline_card.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_shared_widgets.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Parent / Guardian home — read-only child monitoring portal.
class ParentDashboardPage extends ConsumerStatefulWidget {
  const ParentDashboardPage({super.key});

  @override
  ConsumerState<ParentDashboardPage> createState() => _ParentDashboardPageState();
}

class _ParentDashboardPageState extends ConsumerState<ParentDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedId = ref.watch(selectedParentStudentIdProvider);
    final dashAsync = ref.watch(parentDashboardProvider(selectedId));
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.parentDefaultName;

    return dashAsync.when(
      loading: () => ErpPageScaffold(title: l10n.parentPortalTitle, subtitle: l10n.parentPortalLoading, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.parentPortalTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.parentCouldNotLoadPortal,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(parentDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(
            title: l10n.parentPortalTitle,
            child: ErpEmptyState(title: l10n.parentNoLinkedStudents, message: '${data['error']}', icon: Icons.family_restroom_outlined),
          );
        }

        final children = (data['children'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final studentId = data['selectedStudentId'] as String? ?? children.first['id'] as String;
        final currentSelection = ref.read(selectedParentStudentIdProvider);
        if (currentSelection == null && studentId.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (ref.read(selectedParentStudentIdProvider) == null) {
              ref.read(selectedParentStudentIdProvider.notifier).state = studentId;
            }
          });
        }

        final overview = data['childOverview'] as Map<String, dynamic>? ?? {};
        final quick = data['quickSummary'] as Map<String, dynamic>? ?? {};
        final recentResults = (data['recentResults'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final attendance = data['attendanceSummary'] as Map<String, dynamic>? ?? {};
        final fees = data['feeSummary'] as Map<String, dynamic>? ?? {};
        final announcements = (data['announcements'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final messages = (data['messages'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final events = (data['upcomingEvents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final guardianType = data['guardianType'] as String? ?? 'GUARDIAN';

        return ErpPageScaffold(
          title: l10n.parentPortalTitle,
          subtitle: localizedParentGuardianLabel(l10n, guardianType),
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/parent'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: EnterpriseDashboardLayout(
            header: _WelcomeCard(
              firstName: firstName,
              overview: overview,
              children: children,
              studentId: studentId,
              onStudentChanged: (id) {
                ref.read(selectedParentStudentIdProvider.notifier).state = id;
                ref.invalidate(parentDashboardProvider);
              },
            ),
            kpis: AdaptiveDashboardGrid(
              children: [
                PremiumKpiCard(label: l10n.parentAverageKpi, value: '${quick['averageScore'] ?? '—'}%', icon: Icons.grade_outlined, accentColor: SisTheme.primary),
                PremiumKpiCard(label: l10n.hmAttendance, value: '${quick['attendancePercent'] ?? '—'}%', icon: Icons.fact_check_outlined, accentColor: AppColors.success),
                PremiumKpiCard(label: l10n.parentFeesDue, value: _tzs(quick['feeBalanceTzs']), icon: Icons.payments_outlined, accentColor: AppColors.warning),
                PremiumKpiCard(label: l10n.navDiscipline, value: '${quick['activeDisciplineCases'] ?? 0}', icon: Icons.gavel_outlined, accentColor: AppColors.info),
              ],
            ),
            recentActivity: ErpSectionCard(
              title: l10n.parentRecentResults,
              trailing: TextButton(onPressed: () => context.go('/parent/academics'), child: Text(l10n.parentViewReportCard)),
              child: recentResults.isEmpty
                  ? Text(l10n.parentNoRecentResults)
                  : ErpBreakpoints.isMobile(context)
                      ? Column(
                          children: [
                            for (final r in recentResults)
                              EnterpriseTimelineCard(
                                title: '${r['exam'] ?? l10n.parentExamColumn}',
                                subtitle: l10n.parentResultTimeline('${r['average'] ?? '—'}', '${r['position'] ?? '—'}'),
                                leading: const Icon(Icons.school_outlined),
                                onTap: () => context.go('/parent/academics'),
                              ),
                          ],
                        )
                      : Table(
                          columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
                          children: [
                            TableRow(
                              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.sisBorder))),
                              children: [
                                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.parentExamColumn, style: TextStyle(fontWeight: FontWeight.w600, color: context.sisTextSecondary))),
                                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.parentAverageColumn, style: TextStyle(fontWeight: FontWeight.w600, color: context.sisTextSecondary))),
                                Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.parentPositionColumn, style: TextStyle(fontWeight: FontWeight.w600, color: context.sisTextSecondary))),
                              ],
                            ),
                            for (final r in recentResults)
                              TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${r['exam'] ?? ''}')),
                                  Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${r['average'] ?? ''}')),
                                  Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${r['position'] ?? ''}')),
                                ],
                              ),
                          ],
                        ),
            ),
            analytics: ErpSectionCard(
              title: l10n.parentAttendanceAndFees,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _MiniStat(l10n.hmPresent, '${attendance['presentDays'] ?? '—'}', AppColors.success)),
                      Expanded(child: _MiniStat(l10n.hmAbsent, '${attendance['absentDays'] ?? '—'}', AppColors.danger)),
                      Expanded(child: _MiniStat(l10n.parentLate, '${attendance['lateArrivals'] ?? '—'}', AppColors.warning)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _FeeRow(l10n.parentBalance, _tzs(fees['balanceTzs']), bold: true),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton(onPressed: () => context.go('/parent/fees'), child: Text(l10n.parentViewFeeStatement)),
                ],
              ),
            ),
            pendingActions: Consumer(
              builder: (context, ref, _) {
                final leaves = ref.watch(parentLeaveListProvider);
                return ErpSectionCard(
                  title: l10n.parentModLeaveTitle,
                  trailing: TextButton(onPressed: () => context.go('/parent/leave'), child: Text(l10n.parentManage)),
                  child: leaves.when(
                    loading: () => Text(l10n.parentLoadingLeaveStatus),
                    error: (_, __) => Text(l10n.parentCouldNotLoadLeaveRequests),
                    data: (items) => items.isEmpty
                        ? Text(l10n.parentNoActiveLeaveRequests, style: TextStyle(color: context.sisTextSecondary))
                        : Column(
                            children: [
                              for (final l in items.take(3))
                                EnterpriseTimelineCard(
                                  title: '${l['studentName']}',
                                  subtitle: '${l['departureDate']} → ${l['returnDate']}',
                                  status: '${l['status'] ?? l['currentStage']}',
                                  leading: Icon(Icons.event_busy_outlined, color: context.sisPrimary),
                                  onTap: () => context.go('/parent/leave'),
                                ),
                            ],
                          ),
                  ),
                );
              },
            ),
            notifications: ErpSectionCard(
              title: l10n.parentAnnouncementsMessages,
              child: Column(
                children: [
                  for (final a in announcements.take(2))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_announcementIcon(a['category'] as String?), color: context.sisPrimary),
                      title: Text(a['title'] as String? ?? ''),
                      subtitle: Text('${a['category'] ?? ''} · ${a['date'] ?? ''}'),
                    ),
                  for (final m in messages.take(2))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(m['isRead'] == true ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined, color: AppColors.info),
                      title: Text(m['subject'] as String? ?? ''),
                      subtitle: Text('${m['from'] ?? ''} · ${m['preview'] ?? ''}'),
                    ),
                  if (announcements.isEmpty && messages.isEmpty) Text(l10n.parentNoNewNotifications),
                ],
              ),
            ),
            quickActions: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ErpSectionCard(
                  title: l10n.parentUpcomingEvents,
                  trailing: TextButton(onPressed: () => context.go('/parent/events'), child: Text(l10n.navCalendar)),
                  child: Column(
                    children: [
                      for (final e in events.take(3))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.event_outlined),
                          title: Text(e['title'] as String? ?? ''),
                          trailing: Text('${e['date'] ?? ''}'),
                        ),
                      if (events.isEmpty) Text(l10n.parentNoUpcomingEvents),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FedenaModuleGrid(
                  showTitle: true,
                  title: l10n.parentModulesTitle,
                  useListLayout: ErpBreakpoints.isMobile(context),
                  modules: ParentModules.all
                      .map((m) => (
                            label: localizedParentModuleTitle(l10n, m.id),
                            icon: m.icon,
                            route: m.route,
                            subtitle: localizedParentModuleSubtitle(l10n, m.id),
                          ))
                      .toList(),
                  onModuleTap: (route) => context.go(route),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static IconData _announcementIcon(String? cat) => switch (cat) {
        'EXAM' => Icons.quiz_outlined,
        'EMERGENCY' => Icons.emergency_outlined,
        'MEETING' => Icons.groups_outlined,
        _ => Icons.campaign_outlined,
      };

  static String _tzs(dynamic v) {
    if (v == null) return '—';
    final n = v is num ? v.toInt() : int.tryParse('$v');
    if (n == null) return '$v';
    if (n == 0) return 'TZS 0';
    if (n >= 1000000) return 'TZS ${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return 'TZS ${(n / 1000).toStringAsFixed(0)}K';
    return 'TZS $n';
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.firstName,
    required this.overview,
    required this.children,
    required this.studentId,
    required this.onStudentChanged,
  });

  final String firstName;
  final Map<String, dynamic> overview;
  final List<Map<String, dynamic>> children;
  final String studentId;
  final ValueChanged<String> onStudentChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.financeWelcome(firstName), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: SisTheme.primary.withValues(alpha: 0.12),
                  child: const Icon(Icons.person, size: 36, color: SisTheme.primary),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (children.length > 1) ...[
                        ParentChildSelector(children: children, selectedId: studentId, onChanged: onStudentChanged),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Text(
                        overview['fullName'] as String? ?? overview['studentName'] as String? ?? '—',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(l10n.parentAdmissionNumber('${overview['admissionNumber'] ?? '—'}'), style: TextStyle(color: context.sisTextSecondary)),
                      Text('${overview['classLabel'] ?? overview['className'] ?? '—'} · ${overview['hostelStatus'] ?? '—'}', style: TextStyle(color: context.sisTextSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.color);
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(color: context.sisTextSecondary)),
        ],
      );
}

class _FeeRow extends StatelessWidget {
  const _FeeRow(this.label, this.value, {this.bold = false});
  final String label, value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      );
}
