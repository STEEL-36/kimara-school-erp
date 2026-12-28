import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/class_teacher_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/class_teacher/config/class_teacher_modules.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/widgets/class_teacher_view_toggle.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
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

class ClassTeacherDashboardPage extends ConsumerWidget {
  const ClassTeacherDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewAsync = ref.watch(classTeacherDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? context.l10n.classTeacherTitle;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.classTeacherTitle,
        subtitle: context.l10n.classTeacherLoadingOverview,
        actions: const [ClassTeacherViewToggle()],
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.classTeacherTitle,
        showBack: false,
        actions: const [ClassTeacherViewToggle()],
        child: ErpEmptyState(
          title: context.l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(classTeacherDashboardProvider),
            child: Text(context.l10n.retry),
          ),
        ),
      ),
      data: (data) {
        if (data['needsAssignment'] == true || data['error'] != null) {
          return ErpPageScaffold(
            title: context.l10n.classTeacherTitle,
            actions: const [ClassTeacherViewToggle()],
            child: ErpEmptyState(
              title: context.l10n.classTeacherNoClassAssignment,
              message: data['error'] as String? ??
                  context.l10n.classTeacherNoClassAssignmentMessage,
              icon: Icons.class_outlined,
            ),
          );
        }

        final assignment = data['assignment'] as Map<String, dynamic>? ?? {};
        final classSummary = data['classSummary'] as Map<String, dynamic>? ?? {};
        final attendance = data['attendanceSummary'] as Map<String, dynamic>? ?? {};
        final academic = data['academicSummary'] as Map<String, dynamic>? ?? {};
        final classLabel = assignment['classLabel'] as String? ?? context.l10n.classTeacherYourClass;

        return ErpPageScaffold(
          title: context.l10n.classTeacherTitle,
          subtitle: classLabel,
          scrollBody: true,
          actions: const [ClassTeacherViewToggle()],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: context.l10n.classTeacherWelcome(firstName),
                message: context.l10n.classTeacherWelcomeMessage(classLabel),
              ),
              const SizedBox(height: AppSpacing.xl),
              _SectionTitle(title: context.l10n.classTeacherClassSummary),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(
                items: [
                  _Kpi(context.l10n.classTeacherTotalStudents, '${classSummary['totalStudents'] ?? '—'}', Icons.groups_outlined, AppColors.info),
                  _Kpi(context.l10n.hmMale, '${classSummary['maleStudents'] ?? '—'}', Icons.male_outlined, AppColors.secondary),
                  _Kpi(context.l10n.hmFemale, '${classSummary['femaleStudents'] ?? '—'}', Icons.female_outlined, AppColors.accent),
                  _Kpi(context.l10n.hmActive, '${classSummary['activeStudents'] ?? '—'}', Icons.verified_user_outlined, AppColors.success),
                  _Kpi(context.l10n.classTeacherNewAdmissions, '${classSummary['newAdmissions'] ?? '—'}', Icons.person_add_alt_1_outlined, AppColors.warning),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 900;
                  final left = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionTitle(title: context.l10n.classTeacherAttendanceSummary),
                      const SizedBox(height: AppSpacing.md),
                      _KpiGrid(
                        compact: true,
                        items: [
                          _Kpi(context.l10n.classTeacherPresentToday, '${attendance['presentToday'] ?? '—'}', Icons.check_circle_outline, AppColors.success),
                          _Kpi(context.l10n.classTeacherAbsentToday, '${attendance['absentToday'] ?? '—'}', Icons.cancel_outlined, AppColors.danger),
                          _Kpi(context.l10n.classTeacherLateArrivals, '${attendance['lateToday'] ?? '—'}', Icons.schedule_outlined, AppColors.warning),
                          _Kpi(context.l10n.classTeacherAttendancePercent, '${attendance['attendancePercent'] ?? '—'}%', Icons.percent_outlined, SisTheme.primary),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionTitle(title: context.l10n.hmAcademicsSubtitle),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: context.l10n.classTeacherClassPerformance,
                        child: Column(
                          children: [
                            _MetricRow(label: context.l10n.classTeacherClassAverage, value: '${academic['classAverage'] ?? '—'}%'),
                            _MetricRow(
                              label: context.l10n.classTeacherTopPerformers,
                              value: ((academic['topPerformingStudents'] as List<dynamic>? ?? []).take(2).join(', ')),
                            ),
                            _MetricRow(
                              label: context.l10n.subjectTeacherStudentsAtRisk,
                              value: ((academic['studentsAtRisk'] as List<dynamic>? ?? []).join(', ')),
                            ),
                            _MetricRow(label: context.l10n.subjectTeacherMissingMarks, value: '${academic['missingMarks'] ?? 0}'),
                          ],
                        ),
                      ),
                    ],
                  );
                  final right = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => context.go('/communication-center'),
                          icon: const Icon(Icons.notifications_outlined),
                          label: Text(context.l10n.classTeacherViewAllAlertsMessages),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ErpSectionCard(
                        title: context.l10n.quickActionsTitle,
                        child: Column(
                          children: [
                            _QuickLink(icon: Icons.event_available_outlined, label: context.l10n.classTeacherTakeAttendance, route: '/class-teacher/attendance'),
                            _QuickLink(icon: Icons.rate_review_outlined, label: context.l10n.classTeacherReportCardRemarks, route: '/class-teacher/remarks'),
                            _QuickLink(icon: Icons.family_restroom_outlined, label: context.l10n.classTeacherNotifyParents, route: '/class-teacher/parents'),
                          ],
                        ),
                      ),
                    ],
                  );
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: left),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: right),
                      ],
                    );
                  }
                  return Column(children: [left, const SizedBox(height: AppSpacing.xl), right]);
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              _SectionTitle(title: context.l10n.classTeacherModules),
              const SizedBox(height: AppSpacing.md),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: ClassTeacherModules.all
                    .map(
                      (m) => (
                        label: localizedClassTeacherModuleTitle(context.l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedClassTeacherModuleSubtitle(context.l10n, m.id),
                      ),
                    )
                    .toList(),
                onModuleTap: (route) => context.go(route),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: context.sisTextPrimary,
          ),
    );
  }
}

class _Kpi {
  const _Kpi(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.items, this.compact = false});
  final List<_Kpi> items;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = compact
            ? (constraints.maxWidth > 720 ? 4 : 2)
            : (constraints.maxWidth > 960 ? 3 : (constraints.maxWidth > 560 ? 2 : 1));
        final w = cols == 1
            ? double.infinity
            : (constraints.maxWidth - AppSpacing.md * (cols - 1)) / cols;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: items
              .map(
                (k) => SizedBox(
                  width: w,
                  child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.sisTextSecondary)),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: context.sisTextPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.sisPrimary),
      title: Text(label),
      trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
      onTap: () => context.go(route),
    );
  }
}
