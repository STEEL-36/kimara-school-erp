import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_alert_panel.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_comparison_list.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_kpi_trend_card.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_progress_ring.dart';
import 'package:school_erp_app/src/design_system/analytics/analytics_trend_chart.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Renders `commandCenter` payload from dashboard APIs for any operations role.
class OperationsCommandCenterView extends StatelessWidget {
  const OperationsCommandCenterView({
    super.key,
    required this.commandCenter,
    this.variant = OperationsCenterVariant.director,
  });

  final Map<String, dynamic>? commandCenter;
  final OperationsCenterVariant variant;

  @override
  Widget build(BuildContext context) {
    final cc = commandCenter;
    if (cc == null || cc.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Text(
          _titleFor(variant),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        ..._sectionsFor(context, cc, variant),
      ],
    );
  }

  String _titleFor(OperationsCenterVariant v) => switch (v) {
        OperationsCenterVariant.director => 'Executive command center',
        OperationsCenterVariant.academic => 'Academic operations center',
        OperationsCenterVariant.finance => 'Accounts operations center',
        OperationsCenterVariant.boarding => 'Boarding operations center',
        OperationsCenterVariant.security => 'Security command center',
        OperationsCenterVariant.health => 'Health operations center',
      };

  List<Widget> _sectionsFor(BuildContext context, Map<String, dynamic> cc, OperationsCenterVariant v) {
    return switch (v) {
      OperationsCenterVariant.director => _directorSections(context, cc),
      OperationsCenterVariant.academic => _academicSections(context, cc),
      OperationsCenterVariant.finance => _financeSections(context, cc),
      OperationsCenterVariant.boarding => _boardingSections(context, cc),
      OperationsCenterVariant.security => _securitySections(context, cc),
      OperationsCenterVariant.health => _healthSections(context, cc),
    };
  }

  List<Widget> _directorSections(BuildContext context, Map<String, dynamic> cc) {
    final enrollment = cc['enrollment'] as Map<String, dynamic>? ?? {};
    final academic = cc['academic'] as Map<String, dynamic>? ?? {};
    final attendance = cc['attendance'] as Map<String, dynamic>? ?? {};
    final finance = cc['finance'] as Map<String, dynamic>? ?? {};
    final boarding = cc['boarding'] as Map<String, dynamic>? ?? {};
    final alerts = (cc['executiveAlerts'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return [
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Total students', value: '${enrollment['total'] ?? '—'}', icon: Icons.school_outlined, trendPercent: (enrollment['growthPercent'] as num?)?.toDouble()),
        AnalyticsKpiTrendCard(label: 'Pass rate', value: '${academic['passRate'] ?? '—'}%', icon: Icons.grade_outlined, accentColor: AppColors.success),
        AnalyticsKpiTrendCard(label: 'Attendance', value: '${attendance['overall'] ?? '—'}%', icon: Icons.event_available_outlined),
        AnalyticsKpiTrendCard(label: 'Collected', value: '${finance['collectedTzs'] ?? '—'}', icon: Icons.payments_outlined, accentColor: AppColors.info),
        AnalyticsKpiTrendCard(label: 'Hostel occupancy', value: '${boarding['dormOccupancyPercent'] ?? boarding['bedOccupancyPercent'] ?? '—'}%', icon: Icons.night_shelter_outlined),
      ]),
      const SizedBox(height: AppSpacing.lg),
      LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 900;
        final charts = [
          ErpSectionCard(
            title: 'Enrollment trend',
            child: AnalyticsTrendChart(
              title: '',
              points: AnalyticsTrendChart.fromJsonList(enrollment['trend'] as List?),
              onDrillDown: () => context.go('/students'),
            ),
          ),
          ErpSectionCard(
            title: 'Pass rate trend',
            child: AnalyticsTrendChart(
              title: '',
              lineChart: true,
              points: AnalyticsTrendChart.fromJsonList(academic['passRateTrend'] as List?),
              accentColor: AppColors.success,
              onDrillDown: () => context.go('/academics/analytics'),
            ),
          ),
        ];
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: charts[0]), const SizedBox(width: AppSpacing.md), Expanded(child: charts[1])],
          );
        }
        return Column(children: [charts[0], const SizedBox(height: AppSpacing.md), charts[1]]);
      }),
      const SizedBox(height: AppSpacing.lg),
      LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 800;
        final left = ErpSectionCard(
          title: 'Top performing classes',
          child: AnalyticsComparisonList(
            title: '',
            items: (academic['topClasses'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>(),
            onItemTap: (_) => context.go('/academics'),
          ),
        );
        final right = ErpSectionCard(
          title: 'Needs attention',
          child: AnalyticsComparisonList(
            title: '',
            items: (academic['bottomClasses'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>(),
            onItemTap: (_) => context.go('/academics'),
          ),
        );
        if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: AppSpacing.md), Expanded(child: right)]);
        return Column(children: [left, const SizedBox(height: AppSpacing.md), right]);
      }),
      const SizedBox(height: AppSpacing.lg),
      AnalyticsAlertPanel(alerts: alerts),
    ];
  }

  List<Widget> _academicSections(BuildContext context, Map<String, dynamic> cc) {
    final perf = cc['performance'] as Map<String, dynamic>? ?? {};
    final teachers = cc['teachers'] as Map<String, dynamic>? ?? {};
    final curriculum = cc['curriculum'] as Map<String, dynamic>? ?? {};
    final attendance = cc['attendance'] as Map<String, dynamic>? ?? {};
    final exams = cc['examinations'] as Map<String, dynamic>? ?? {};

    return [
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Pass rate', value: '${perf['passRate'] ?? '—'}%', icon: Icons.grade_outlined, accentColor: AppColors.success, onTap: () => context.go('/academics/analytics')),
        AnalyticsKpiTrendCard(label: 'Syllabus coverage', value: '${curriculum['syllabusCompletionPercent'] ?? '—'}%', icon: Icons.menu_book_outlined, onTap: () => context.go('/academics/curriculum')),
        AnalyticsKpiTrendCard(label: 'Marking completion', value: '${teachers['markingCompletion'] ?? '—'}%', icon: Icons.edit_note_outlined),
        AnalyticsKpiTrendCard(label: 'Teaching load', value: '${teachers['teachingLoad'] ?? '—'}', icon: Icons.co_present_outlined),
      ]),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Attendance trend',
        child: AnalyticsTrendChart(title: '', lineChart: true, points: AnalyticsTrendChart.fromJsonList(attendance['trend'] as List?), onDrillDown: () => context.go('/academics/attendance')),
      ),
      const SizedBox(height: AppSpacing.lg),
      LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 800;
        final classCmp = ErpSectionCard(title: 'Class performance', child: AnalyticsComparisonList(title: '', items: (perf['classComparison'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()));
        final subjCmp = ErpSectionCard(title: 'Subject performance', child: AnalyticsComparisonList(title: '', items: (perf['subjectComparison'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()));
        if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: classCmp), const SizedBox(width: AppSpacing.md), Expanded(child: subjCmp)]);
        return Column(children: [classCmp, const SizedBox(height: AppSpacing.md), subjCmp]);
      }),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Grade distribution',
        child: AnalyticsTrendChart(
          title: '',
          points: [
            for (final g in (exams['gradeDistribution'] as List<dynamic>? ?? []))
              (label: (g as Map)['grade']?.toString() ?? '', value: g['count'] as num? ?? 0),
          ],
          onDrillDown: () => context.go('/academics/examinations'),
        ),
      ),
    ];
  }

  List<Widget> _financeSections(BuildContext context, Map<String, dynamic> cc) {
    final revenue = cc['revenue'] as Map<String, dynamic>? ?? {};
    final aging = cc['aging'] as Map<String, dynamic>? ?? {};
    final forecast = cc['forecasting'] as Map<String, dynamic>? ?? {};
    final alerts = (cc['executiveAlerts'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return [
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Collected', value: '${revenue['collectedTzs'] ?? '—'}', icon: Icons.payments_outlined, accentColor: AppColors.success, onTap: () => context.go('/finance/payments')),
        AnalyticsKpiTrendCard(label: 'Outstanding', value: '${revenue['outstandingTzs'] ?? '—'}', icon: Icons.account_balance_wallet_outlined, accentColor: AppColors.warning, onTap: () => context.go('/finance/invoices')),
        AnalyticsKpiTrendCard(label: 'Projected', value: '${revenue['projectedTzs'] ?? forecast['expectedCollectionsTzs'] ?? '—'}', icon: Icons.trending_up_outlined),
        AnalyticsKpiTrendCard(label: 'Risk accounts', value: '${forecast['riskAccounts'] ?? '—'}', icon: Icons.gpp_maybe_outlined, accentColor: AppColors.danger),
      ]),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Collection trend',
        child: AnalyticsTrendChart(title: '', lineChart: true, points: AnalyticsTrendChart.fromJsonList(revenue['collectionTrend'] as List?), accentColor: AppColors.success),
      ),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Aging report',
        child: AnalyticsTrendChart(
          title: '',
          points: [
            (label: '30d', value: aging['days30'] as num? ?? 0),
            (label: '60d', value: aging['days60'] as num? ?? 0),
            (label: '90d', value: aging['days90'] as num? ?? 0),
            (label: '120+', value: aging['days120Plus'] as num? ?? 0),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      AnalyticsAlertPanel(alerts: alerts, title: 'Finance alerts'),
    ];
  }

  List<Widget> _boardingSections(BuildContext context, Map<String, dynamic> cc) {
    final occ = cc['occupancy'] as Map<String, dynamic>? ?? {};
    final movement = cc['movement'] as Map<String, dynamic>? ?? {};
    final alerts = (cc['alerts'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return [
      Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.md,
        alignment: WrapAlignment.spaceAround,
        children: [
          AnalyticsProgressRing(label: 'Dorm occupancy', percent: (occ['dormOccupancyPercent'] as num?)?.toDouble() ?? 0, color: AppColors.info),
          AnalyticsProgressRing(label: 'Bed occupancy', percent: (occ['bedOccupancyPercent'] as num?)?.toDouble() ?? 0, color: AppColors.secondary),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Leave requests', value: '${movement['leaveRequests'] ?? '—'}', icon: Icons.event_available_outlined, onTap: () => context.go('/student-leave')),
        AnalyticsKpiTrendCard(label: 'Exits', value: '${movement['exits'] ?? '—'}', icon: Icons.exit_to_app_outlined),
        AnalyticsKpiTrendCard(label: 'Returns', value: '${movement['returns'] ?? '—'}', icon: Icons.login_outlined, accentColor: AppColors.success),
      ]),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Movement trend',
        child: AnalyticsTrendChart(title: '', points: AnalyticsTrendChart.fromJsonList(movement['movementTrend'] as List?)),
      ),
      const SizedBox(height: AppSpacing.lg),
      AnalyticsAlertPanel(alerts: alerts, title: 'Boarding alerts'),
    ];
  }

  List<Widget> _securitySections(BuildContext context, Map<String, dynamic> cc) {
    final gate = cc['gateActivity'] as Map<String, dynamic>? ?? {};
    final visitors = cc['visitors'] as Map<String, dynamic>? ?? {};
    final clearances = cc['clearances'] as Map<String, dynamic>? ?? {};
    final alerts = (cc['alerts'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return [
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Entries', value: '${gate['entries'] ?? '—'}', icon: Icons.login_outlined, accentColor: AppColors.success),
        AnalyticsKpiTrendCard(label: 'Exits', value: '${gate['exits'] ?? '—'}', icon: Icons.logout_outlined),
        AnalyticsKpiTrendCard(label: 'Outside campus', value: '${gate['activeOutside'] ?? '—'}', icon: Icons.directions_walk_outlined, accentColor: AppColors.warning),
        AnalyticsKpiTrendCard(label: 'Visitors', value: '${visitors['trafficToday'] ?? '—'}', icon: Icons.badge_outlined),
        AnalyticsKpiTrendCard(label: 'Pending clearance', value: '${clearances['pending'] ?? '—'}', icon: Icons.pending_actions_outlined, accentColor: AppColors.danger, onTap: () => context.go('/head-security')),
      ]),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Gate activity trend',
        child: AnalyticsTrendChart(title: '', lineChart: true, points: AnalyticsTrendChart.fromJsonList(gate['trend'] as List?), accentColor: AppColors.secondary),
      ),
      const SizedBox(height: AppSpacing.lg),
      AnalyticsAlertPanel(alerts: alerts, title: 'Security alerts'),
    ];
  }

  List<Widget> _healthSections(BuildContext context, Map<String, dynamic> cc) {
    final clinic = cc['clinic'] as Map<String, dynamic>? ?? {};
    final meds = cc['medication'] as Map<String, dynamic>? ?? {};
    final risk = cc['riskIndicators'] as Map<String, dynamic>? ?? {};
    final alerts = (cc['alerts'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    return [
      _kpiWrap([
        AnalyticsKpiTrendCard(label: 'Visits today', value: '${clinic['dailyVisits'] ?? '—'}', icon: Icons.local_hospital_outlined, onTap: () => context.go('/health')),
        AnalyticsKpiTrendCard(label: 'Monthly visits', value: '${clinic['monthlyVisits'] ?? '—'}', icon: Icons.calendar_month_outlined),
        AnalyticsKpiTrendCard(label: 'Med approvals', value: '${meds['pendingApprovals'] ?? '—'}', icon: Icons.medication_outlined, accentColor: AppColors.warning),
        AnalyticsKpiTrendCard(label: 'Medical alerts', value: '${risk['medicalAlerts'] ?? '—'}', icon: Icons.warning_amber_outlined, accentColor: AppColors.danger),
      ]),
      const SizedBox(height: AppSpacing.lg),
      ErpSectionCard(
        title: 'Clinic utilization',
        child: AnalyticsTrendChart(title: '', points: AnalyticsTrendChart.fromJsonList(clinic['utilizationTrend'] as List?), accentColor: AppColors.info),
      ),
      const SizedBox(height: AppSpacing.lg),
      AnalyticsAlertPanel(alerts: alerts, title: 'Health alerts'),
    ];
  }

  Widget _kpiWrap(List<Widget> cards) {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth > 1100 ? 4 : (c.maxWidth > 700 ? 3 : 2);
      final w = (c.maxWidth - AppSpacing.md * (cols - 1)) / cols;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: cards.map((card) => SizedBox(width: w, child: card)).toList(),
      );
    });
  }
}

enum OperationsCenterVariant { director, academic, finance, boarding, security, health }
