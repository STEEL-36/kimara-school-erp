import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/subject_teacher_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/config/subject_teacher_modules.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/widgets/subject_teacher_view_toggle.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class SubjectTeacherDashboardPage extends ConsumerWidget {
  const SubjectTeacherDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(subjectTeacherDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? context.l10n.subjectTeacherTitle;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.subjectTeacherTitle,
        subtitle: context.l10n.subjectTeacherLoadingOverview,
        actions: const [SubjectTeacherViewToggle()],
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.subjectTeacherTitle,
        showBack: false,
        actions: const [SubjectTeacherViewToggle()],
        child: ErpEmptyState(
          title: context.l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () {
              final msg = e.toString().toLowerCase();
              if (msg.contains('unauthorized') || msg.contains('session expired')) {
                ref.read(authSessionProvider.notifier).state = null;
                context.go('/login');
                return;
              }
              ref.invalidate(subjectTeacherDashboardProvider);
            },
            child: Text(
              e.toString().toLowerCase().contains('unauthorized') ? context.l10n.subjectTeacherSignInAgain : context.l10n.retry,
            ),
          ),
        ),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(
            title: context.l10n.subjectTeacherTitle,
            actions: const [SubjectTeacherViewToggle()],
            child: ErpEmptyState(title: context.l10n.subjectTeacherNoAssignments, message: '${data['error']}', icon: Icons.subject_outlined),
          );
        }
        final teaching = data['teachingSummary'] as Map<String, dynamic>? ?? {};
        final academic = data['academicSummary'] as Map<String, dynamic>? ?? {};
        final notifications = data['notifications'] as List<dynamic>? ?? [];
        final subject = data['teacherSubject'] as String? ?? context.l10n.subjectTeacherYourSubject;

        return ErpPageScaffold(
          title: context.l10n.subjectTeacherTitle,
          subtitle: subject,
          scrollBody: true,
          actions: const [SubjectTeacherViewToggle()],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: context.l10n.subjectTeacherWelcome(firstName),
                message: context.l10n.subjectTeacherWelcomeMessage(subject),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(context.l10n.subjectTeacherTeachingSummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(context.l10n.subjectTeacherSubjects, '${teaching['assignedSubjects'] ?? '—'}', Icons.subject_outlined, AppColors.info),
                _Kpi(context.l10n.hmClass, '${teaching['assignedClasses'] ?? '—'}', Icons.class_outlined, SisTheme.primary),
                _Kpi(context.l10n.subjectTeacherWeeklyLoad, '${teaching['weeklyTeachingLoad'] ?? '—'}', Icons.schedule_outlined, AppColors.secondary),
                _Kpi(context.l10n.studentsLabel, '${teaching['totalStudents'] ?? '—'}', Icons.groups_outlined, AppColors.success),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth > 900;
                final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(context.l10n.hmAcademicsSubtitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                  const SizedBox(height: AppSpacing.md),
                  _KpiGrid(compact: true, items: [
                    _Kpi(context.l10n.subjectTeacherPendingMarks, '${academic['pendingMarksEntry'] ?? '—'}', Icons.edit_note_outlined, AppColors.danger),
                    _Kpi(context.l10n.subjectTeacherUpcomingTests, '${academic['upcomingAssessments'] ?? '—'}', Icons.quiz_outlined, AppColors.warning),
                    _Kpi(context.l10n.subjectTeacherSyllabusCoverage, '${academic['syllabusCoveragePercent'] ?? '—'}%', Icons.checklist_outlined, AppColors.success),
                    _Kpi(context.l10n.subjectTeacherMissingMarks, '${academic['missingMarks'] ?? '—'}', Icons.warning_amber_outlined, AppColors.danger),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  ErpSectionCard(
                    title: context.l10n.subjectTeacherStudentsAtRisk,
                    child: Column(
                      children: [
                        for (final n in (academic['studentsAtRisk'] as List<dynamic>? ?? []))
                          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.person_outline, color: AppColors.warning), title: Text('$n')),
                      ],
                    ),
                  ),
                ]);
                final right = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ErpSectionCard(
                      title: context.l10n.subjectTeacherAlertsTasks,
                      child: Column(
                        children: [
                          if (notifications.isEmpty)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(context.l10n.subjectTeacherNoUrgentAlerts),
                            )
                          else
                            for (final n in notifications)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  n['priority'] == 'HIGH' ? Icons.priority_high : Icons.info_outline,
                                  color: n['priority'] == 'HIGH' ? AppColors.danger : AppColors.info,
                                ),
                                title: Text('${n['title']}'),
                              ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ErpSectionCard(
                      title: context.l10n.quickActionsTitle,
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final action in [
                            (context.l10n.subjectTeacherMarkAttendance, Icons.event_available_outlined, '/subject-teacher/attendance'),
                            (context.l10n.subjectTeacherEnterMarks, Icons.edit_note_outlined, '/subject-teacher/marks'),
                            (context.l10n.subjectTeacherMyTimetable, Icons.calendar_view_week_outlined, '/subject-teacher/timetable'),
                            (context.l10n.subjectTeacherLogLesson, Icons.today_outlined, '/subject-teacher/diary'),
                            (context.l10n.subjectTeacherMessageParents, Icons.family_restroom_outlined, '/subject-teacher/parents'),
                          ])
                            ActionChip(
                              avatar: Icon(action.$2, size: 18),
                              label: Text(action.$1),
                              onPressed: () => context.go(action.$3),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
                if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: left), const SizedBox(width: AppSpacing.lg), Expanded(flex: 2, child: right)]);
                return Column(children: [left, const SizedBox(height: AppSpacing.xl), right]);
              }),
              const SizedBox(height: AppSpacing.xxl),
              Text(context.l10n.subjectTeacherModules, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SubjectTeacherModules.all
                    .map(
                      (m) => (
                        label: localizedSubjectTeacherModuleTitle(context.l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSubjectTeacherModuleSubtitle(context.l10n, m.id),
                      ),
                    )
                    .toList(),
                onModuleTap: (route) => context.push(route),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Kpi {
  const _Kpi(this.label, this.value, this.icon, this.color);
  final String label, value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.items, this.compact = false});
  final List<_Kpi> items;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = compact ? (c.maxWidth > 720 ? 4 : 2) : (c.maxWidth > 960 ? 4 : 2);
      final w = (c.maxWidth - AppSpacing.md * (cols - 1)) / cols;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: items.map((k) => SizedBox(width: w, child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color))).toList(),
      );
    });
  }
}
