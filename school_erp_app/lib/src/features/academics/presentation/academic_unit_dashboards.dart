import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_dashboard.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_dashboard_layout.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/shared/widgets/academic_unit_badge.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Lower School academic operations dashboard (Pre + Primary).
class LowerAcademicDashboardPage extends ConsumerWidget {
  const LowerAcademicDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final schoolName = ref.watch(selectedSchoolNameProvider);

    return ErpPageScaffold(
      title: l10n.amLowerSchoolTitle,
      subtitle: l10n.amLowerSchoolSubtitle,
      actions: const [AcademicUnitBadge()],
      child: EnterpriseDashboardLayout(
        header: ErpSectionCard(
          title: schoolName,
          child: Text(l10n.amLowerSchoolDescription),
        ),
        kpis: AdaptiveDashboardGrid(
          children: [
            PremiumKpiCard(label: l10n.amKpiClasses, value: '—', icon: Icons.class_outlined, accentColor: SisTheme.primary),
            PremiumKpiCard(label: l10n.amKpiTotalTeachers, value: '—', icon: Icons.person_outline, accentColor: AppColors.info),
            PremiumKpiCard(label: l10n.amKpiPendingMarks, value: '—', icon: Icons.fact_check_outlined, accentColor: AppColors.warning),
            PremiumKpiCard(label: l10n.attendanceLabel, value: '—', icon: Icons.event_available_outlined, accentColor: AppColors.success),
          ],
        ),
        recentActivity: ErpSectionCard(
          title: l10n.quickLinks,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(onPressed: () => context.go('/academics/teacher-allocation'), child: Text(l10n.amTeacherAllocation)),
              FilledButton.tonal(onPressed: () => context.go('/academics/marks'), child: Text(l10n.marksApprovalTitle)),
              FilledButton.tonal(onPressed: () => context.go('/academics/report-cards'), child: Text(l10n.reportCardsTitle)),
              FilledButton.tonal(onPressed: () => context.go('/academics/attendance/register'), child: Text(l10n.attendanceLabel)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Secondary School independent academic operations dashboard.
class SecondaryAcademicDashboardPage extends ConsumerWidget {
  const SecondaryAcademicDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final schoolName = ref.watch(selectedSchoolNameProvider);

    return ErpPageScaffold(
      title: l10n.secondarySchool,
      subtitle: l10n.amSecondarySchoolSubtitle,
      actions: const [AcademicUnitBadge()],
      child: EnterpriseDashboardLayout(
        header: ErpSectionCard(
          title: schoolName,
          child: Text(l10n.amSecondarySchoolDescription),
        ),
        kpis: AdaptiveDashboardGrid(
          children: [
            PremiumKpiCard(label: l10n.amKpiForms, value: '—', icon: Icons.school_outlined, accentColor: SisTheme.primary),
            PremiumKpiCard(label: l10n.amKpiStreams, value: '—', icon: Icons.account_tree_outlined, accentColor: AppColors.info),
            PremiumKpiCard(label: l10n.amKpiExamQueue, value: '—', icon: Icons.assignment_outlined, accentColor: AppColors.warning),
            PremiumKpiCard(label: l10n.amKpiResults, value: '—', icon: Icons.emoji_events_outlined, accentColor: AppColors.success),
          ],
        ),
        recentActivity: ErpSectionCard(
          title: l10n.quickLinks,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(onPressed: () => context.go('/academics/teacher-allocation'), child: Text(l10n.amTeacherAllocation)),
              FilledButton.tonal(onPressed: () => context.go('/academics/examinations'), child: Text(l10n.examinationsManagementTitle)),
              FilledButton.tonal(onPressed: () => context.go('/academics/results'), child: Text(l10n.amKpiResults)),
              FilledButton.tonal(onPressed: () => context.go('/academics/promotions'), child: Text(l10n.promotionsTitle)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lower School headmaster dashboard.
class LowerHeadmasterDashboardPage extends ConsumerWidget {
  const LowerHeadmasterDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return ErpPageScaffold(
      title: l10n.amLowerHeadmasterTitle,
      subtitle: l10n.amLowerHeadmasterSubtitle,
      actions: const [AcademicUnitBadge()],
      child: EnterpriseDashboardLayout(
        header: ErpSectionCard(
          title: l10n.amLowerHeadmasterLeadership,
          child: Text(l10n.amLowerHeadmasterDescription),
        ),
        kpis: AdaptiveDashboardGrid(
          children: [
            PremiumKpiCard(label: l10n.amKpiDiscipline, value: '—', icon: Icons.gavel_outlined, accentColor: AppColors.warning),
            PremiumKpiCard(label: l10n.amKpiStaff, value: '—', icon: Icons.groups_outlined, accentColor: AppColors.info),
            PremiumKpiCard(label: l10n.amKpiApprovals, value: '—', icon: Icons.pending_actions, accentColor: SisTheme.primary),
            PremiumKpiCard(label: l10n.attendanceLabel, value: '—', icon: Icons.fact_check_outlined, accentColor: AppColors.success),
          ],
        ),
        recentActivity: ErpSectionCard(
          title: l10n.actionsTitle,
          child: FilledButton(onPressed: () => context.go('/headmaster'), child: Text(l10n.amOpenHeadmasterWorkspace)),
        ),
      ),
    );
  }
}

/// Secondary School headmaster dashboard.
class SecondaryHeadmasterDashboardPage extends ConsumerWidget {
  const SecondaryHeadmasterDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return ErpPageScaffold(
      title: l10n.amSecondaryHeadmasterTitle,
      subtitle: l10n.amSecondaryHeadmasterSubtitle,
      actions: const [AcademicUnitBadge()],
      child: EnterpriseDashboardLayout(
        header: ErpSectionCard(
          title: l10n.amSecondaryLeadership,
          child: Text(l10n.amSecondaryLeadershipDescription),
        ),
        kpis: AdaptiveDashboardGrid(
          children: [
            PremiumKpiCard(label: l10n.amKpiExamReadiness, value: '—', icon: Icons.quiz_outlined, accentColor: SisTheme.primary),
            PremiumKpiCard(label: l10n.amKpiResults, value: '—', icon: Icons.leaderboard_outlined, accentColor: AppColors.success),
            PremiumKpiCard(label: l10n.amKpiTotalTeachers, value: '—', icon: Icons.person_outline, accentColor: AppColors.info),
            PremiumKpiCard(label: l10n.amKpiApprovals, value: '—', icon: Icons.pending_actions, accentColor: AppColors.warning),
          ],
        ),
        recentActivity: ErpSectionCard(
          title: l10n.actionsTitle,
          child: FilledButton(onPressed: () => context.go('/headmaster'), child: Text(l10n.amOpenHeadmasterWorkspace)),
        ),
      ),
    );
  }
}
