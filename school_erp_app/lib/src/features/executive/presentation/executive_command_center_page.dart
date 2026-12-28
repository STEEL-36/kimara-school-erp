import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/school_director_provider.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Premium executive view — reuses existing dashboard analytics (no new engine).
class ExecutiveCommandCenterPage extends ConsumerWidget {
  const ExecutiveCommandCenterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final roles = session?.roles ?? const <UserRole>[];

    if (roles.contains(UserRole.schoolDirector)) {
      return _DirectorView();
    }
    if (roles.contains(UserRole.headmaster)) {
      return _HeadmasterView();
    }
    if (roles.contains(UserRole.administration) || roles.contains(UserRole.superAdmin)) {
      return _AdministrationView();
    }

    return ErpPageScaffold(
      title: l10n.execTitle,
      child: ErpEmptyState(
        title: l10n.execAccessRequired,
        message: l10n.execAccessRequiredBody,
        icon: Icons.lock_outline,
        action: FilledButton(onPressed: () => context.go('/dashboard'), child: Text(l10n.execGoToDashboard)),
      ),
    );
  }
}

class _DirectorView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDirectorDashboardProvider);
    return async.when(
      loading: () => ErpPageScaffold(title: l10n.execTitle, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.execTitle,
        child: ErpEmptyState(
          title: l10n.execCouldNotLoad,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(schoolDirectorDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) => ErpPageScaffold(
        title: l10n.execTitle,
        subtitle: l10n.execDirectorSubtitle,
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => context.go('/school-director/analytics'),
            icon: const Icon(Icons.insights_outlined, size: 18),
            label: Text(l10n.execAnalytics),
          ),
        ],
        child: OperationsCommandCenterView(
          commandCenter: data['commandCenter'] as Map<String, dynamic>?,
          variant: OperationsCenterVariant.director,
        ),
      ),
    );
  }
}

class _HeadmasterView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(headmasterDashboardProvider);
    return async.when(
      loading: () => ErpPageScaffold(title: l10n.execTitle, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.execTitle,
        child: ErpEmptyState(
          title: l10n.execCouldNotLoad,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(headmasterDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) => ErpPageScaffold(
        title: l10n.execTitle,
        subtitle: l10n.execHeadmasterSubtitle,
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => context.go('/headmaster'),
            icon: const Icon(Icons.dashboard_outlined, size: 18),
            label: Text(l10n.execHeadmasterHome),
          ),
        ],
        child: OperationsCommandCenterView(
          commandCenter: _commandCenterFromHeadmaster(data),
          variant: OperationsCenterVariant.director,
        ),
      ),
    );
  }
}

class _AdministrationView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(adminDashboardProvider);
    return async.when(
      loading: () => ErpPageScaffold(title: l10n.execTitle, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.execTitle,
        child: ErpEmptyState(
          title: l10n.execCouldNotLoad,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(adminDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) => ErpPageScaffold(
        title: l10n.execTitle,
        subtitle: l10n.execAdminSubtitle,
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => context.go('/school-admin'),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: Text(l10n.execAdminConsole),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OperationsCommandCenterView(
              commandCenter: _commandCenterFromAdmin(data),
              variant: OperationsCenterVariant.director,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

Map<String, dynamic> _commandCenterFromHeadmaster(Map<String, dynamic> data) {
  final students = data['studentStatistics'] as Map<String, dynamic>? ?? {};
  final academics = data['academicStatistics'] as Map<String, dynamic>? ?? {};
  final finance = data['financeSummary'] as Map<String, dynamic>? ?? {};
  final discipline = data['disciplineStatistics'] as Map<String, dynamic>? ?? {};
  final ops = data['operationsStatistics'] as Map<String, dynamic>? ?? {};

  return {
    'enrollment': {
      'total': students['totalStudents'] ?? 0,
      'boarding': students['boardingStudents'] ?? 0,
      'day': students['dayScholars'] ?? 0,
    },
    'academic': {'passRate': academics['passRate'] ?? 0},
    'attendance': {'overall': academics['studentAttendancePercent'] ?? 0},
    'finance': {
      'collectedTzs': finance['totalFeesCollectedTzs'] ?? 0,
      'outstandingTzs': finance['outstandingFeesTzs'] ?? 0,
    },
    'boarding': {'dormOccupancyPercent': ops['boardingOccupancy'] ?? 0},
    'executiveAlerts': [
      if ((discipline['expulsionsPendingApproval'] as num? ?? 0) > 0)
        {'title': '${discipline['expulsionsPendingApproval']} discipline case(s) pending', 'severity': 'HIGH', 'route': '/headmaster/discipline'},
      if ((data['pendingApprovals'] as num? ?? 0) > 0)
        {'title': '${data['pendingApprovals']} approval(s) awaiting action', 'severity': 'MEDIUM', 'route': '/headmaster/approvals'},
    ],
  };
}

Map<String, dynamic> _commandCenterFromAdmin(Map<String, dynamic> data) {
  return {
    'enrollment': {'total': data['totalStudents'] ?? 0},
    'attendance': {'overall': data['attendanceRate'] ?? 0},
    'finance': {
      'collectedTzs': 0,
      'outstandingTzs': data['feeBalanceTzs'] ?? 0,
      'defaulters': data['feeDefaulters'] ?? 0,
    },
    'boarding': {'dormOccupancyPercent': data['boardingOccupancy'] ?? 0},
    'executiveAlerts': [
      if ((data['pendingWorkflows'] as num? ?? 0) > 0)
        {'title': '${data['pendingWorkflows']} workflow(s) open', 'severity': 'HIGH', 'route': '/workflow'},
      if ((data['medicalAlerts'] as num? ?? 0) > 0)
        {'title': '${data['medicalAlerts']} health alert(s)', 'severity': 'MEDIUM', 'route': '/school-nurse'},
      if ((data['gateClearanceAlerts'] as num? ?? 0) > 0)
        {'title': '${data['gateClearanceAlerts']} gate clearance pending', 'severity': 'MEDIUM', 'route': '/head-security'},
    ],
  };
}
