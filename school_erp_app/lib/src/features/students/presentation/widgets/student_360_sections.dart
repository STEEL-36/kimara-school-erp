import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_dashboard.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/features/students/data/student_360_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_admission_assignments_panel.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_documents_section.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_workflow_history_panel.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Shared loading / error wrapper for Student 360 tabs.
class Student360TabBody extends StatelessWidget {
  const Student360TabBody({
    super.key,
    required this.asyncSnapshot,
    required this.builder,
    this.onRetry,
  });

  final AsyncValue<Student360Snapshot> asyncSnapshot;
  final Widget Function(Student360Snapshot data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return asyncSnapshot.when(
      loading: () => ListView(
        children: const [
          ErpChartSkeleton(height: 120),
          SizedBox(height: AppSpacing.lg),
          ErpListSkeleton(itemCount: 4),
        ],
      ),
      error: (e, _) => ErpEmptyState(
        title: context.l10n.student360DataLoadFailed,
        error: e,
        icon: Icons.cloud_off_outlined,
        action: onRetry == null
            ? null
            : FilledButton(onPressed: onRetry, child: Text(context.l10n.retry)),
      ),
      data: builder,
    );
  }
}

class Student360OverviewTab extends StatelessWidget {
  const Student360OverviewTab({
    super.key,
    required this.detail,
    required this.snapshot,
  });

  final StudentDetail detail;
  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final balance = snapshot.invoices.fold<double>(
      0,
      (sum, inv) => sum + ((inv['amountDue'] as num? ?? 0) - (inv['amountPaid'] as num? ?? 0)).toDouble(),
    );
    final presentDays = _attendanceCount(snapshot.attendanceRecords, present: true);
    final absentDays = _attendanceCount(snapshot.attendanceRecords, present: false);
    final pendingWorkflows = [
      ...snapshot.workflowRequests,
      ...snapshot.leaveRequests,
    ].where((r) {
      final s = (r['status'] ?? '').toString().toUpperCase();
      return s == 'PENDING' || s == 'IN_REVIEW' || s == 'SUBMITTED';
    }).length;

    return ListView(
      children: [
        StudentAdmissionAssignmentsPanel(detail: detail),
        const SizedBox(height: AppSpacing.xl),
        AdaptiveDashboardGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 4,
          children: [
            PremiumKpiCard(
              label: context.l10n.student360AttendanceTerm,
              value: presentDays + absentDays == 0 ? '—' : context.l10n.student360PresentCount(presentDays),
              icon: Icons.calendar_month_outlined,
              accentColor: AppColors.info,
            ),
            PremiumKpiCard(
              label: context.l10n.student360FeeBalance,
              value: balance <= 0 ? context.l10n.student360Clear : balance.toStringAsFixed(0),
              icon: Icons.payments_outlined,
              accentColor: balance > 0 ? AppColors.warning : AppColors.success,
            ),
            PremiumKpiCard(
              label: context.l10n.navDiscipline,
              value: context.l10n.student360CasesCount(snapshot.disciplineCases.length),
              icon: Icons.gavel_outlined,
              accentColor: snapshot.disciplineCases.isEmpty ? AppColors.success : AppColors.danger,
            ),
            PremiumKpiCard(
              label: context.l10n.student360ClinicVisits,
              value: '${snapshot.healthVisits.length}',
              icon: Icons.local_hospital_outlined,
              accentColor: AppColors.secondary,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        StudentWorkflowSummaryStrip(
          workflowCount: snapshot.workflowRequests.length,
          leaveCount: snapshot.leaveRequests.length,
          pendingCount: pendingWorkflows,
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.student360Identity,
          child: Column(
            children: [
              _InfoRow(label: context.l10n.admissionNoShort, value: detail.admissionNo),
              _InfoRow(label: context.l10n.admissionClassStream, value: '${detail.className} · ${detail.streamName}'),
              _InfoRow(label: context.l10n.student360BoardingDay, value: detail.boardingDayLabel),
              if (detail.gender != null) _InfoRow(label: context.l10n.admitGender, value: detail.gender!),
              if (detail.dateOfBirth != null) _InfoRow(label: context.l10n.admitDateOfBirth, value: detail.dateOfBirth!),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        StudentDocumentsSection(
          studentId: detail.id,
          documents: detail.documents,
          canEdit: false,
        ),
      ],
    );
  }

  int _attendanceCount(List<Map<String, dynamic>> records, {required bool present}) {
    return records.where((r) {
      final status = (r['status'] ?? r['attendance'] ?? '').toString().toUpperCase();
      if (present) return status == 'PRESENT' || status == 'LATE';
      return status == 'ABSENT' || status == 'EXCUSED';
    }).length;
  }
}

class Student360AcademicsTab extends StatelessWidget {
  const Student360AcademicsTab({super.key, required this.snapshot});

  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final records = snapshot.attendanceRecords;
    if (records.isEmpty) {
      return ErpEmptyState(
        title: context.l10n.student360NoAttendanceRecords,
        message: context.l10n.student360AttendanceWillAppear,
        icon: Icons.event_busy_outlined,
        action: FilledButton(onPressed: () => context.go('/academics'), child: Text(context.l10n.student360OpenAcademics)),
      );
    }

    final present = records.where((r) => _isPresent(r)).length;
    final absent = records.length - present;
    final rate = records.isEmpty ? 0.0 : (present / records.length * 100);

    return ListView(
      children: [
        if (snapshot.subjectTeachers.isNotEmpty) ...[
          ErpSectionCard(
            title: context.l10n.student360SubjectTeachers,
            subtitle: context.l10n.student360FromAcademicAllocations,
            child: Column(
              children: snapshot.subjectTeachers
                  .map((t) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(t['subject']?.toString() ?? ''),
                        trailing: Text(t['teacher']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.attendanceLabel,
                value: '${rate.toStringAsFixed(0)}%',
                icon: Icons.trending_up,
                accentColor: rate >= 85 ? AppColors.success : AppColors.warning,
              ),
            ),
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.attendancePresent,
                value: '$present',
                icon: Icons.check_circle_outline,
                accentColor: AppColors.success,
              ),
            ),
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.student360AbsentExcused,
                value: '$absent',
                icon: Icons.cancel_outlined,
                accentColor: AppColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        ErpSectionCard(
          title: context.l10n.student360AttendanceTrend,
          subtitle: context.l10n.student360RecentRollCallEntries,
          child: Column(
            children: [
              for (final r in records.take(20))
                _RecordTile(
                  title: r['date']?.toString() ?? r['sessionDate']?.toString() ?? context.l10n.student360Session,
                  subtitle: r['subject']?.toString() ?? r['className']?.toString() ?? '',
                  trailing: ErpStatusChip(status: (r['status'] ?? r['attendance'] ?? '—').toString()),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (snapshot.academicHistory.isNotEmpty) ...[
          ErpSectionCard(
            title: context.l10n.student360AcademicHistory,
            subtitle: context.l10n.student360TermResultsPreserved,
            child: Column(
              children: [
                for (final h in snapshot.academicHistory.take(12))
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text('${h['term'] ?? '—'} · ${h['academicYear'] ?? ''}'),
                    subtitle: Text(
                      context.l10n.student360AcademicHistoryRow('${h['className'] ?? ''} ${h['streamName'] ?? ''}', '${h['average'] ?? '—'}', '${h['grade'] ?? '—'}', '${h['position'] ?? '—'}'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        ErpSectionCard(
          title: context.l10n.student360SubjectPerformance,
          subtitle: snapshot.academicHistory.isEmpty
              ? context.l10n.student360ResultsAppearAfterPipeline
              : context.l10n.student360FromApprovedSnapshots,
          child: snapshot.academicHistory.isEmpty
              ? Text(
                  context.l10n.student360CompleteMarksPipeline,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final h in snapshot.academicHistory.take(1))
                      for (final s in (h['subjects'] as List<dynamic>? ?? []))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(s['subject']?.toString() ?? ''),
                          trailing: Text('${s['score'] ?? '—'} (${s['grade'] ?? '—'})'),
                        ),
                  ],
                ),
        ),
      ],
    );
  }

  bool _isPresent(Map<String, dynamic> r) {
    final status = (r['status'] ?? r['attendance'] ?? '').toString().toUpperCase();
    return status == 'PRESENT' || status == 'LATE';
  }
}

class Student360FinanceTab extends StatelessWidget {
  const Student360FinanceTab({super.key, required this.snapshot});

  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final invoices = snapshot.invoices;
    if (invoices.isEmpty) {
      return ErpEmptyState(
        title: context.l10n.student360NoInvoices,
        message: context.l10n.student360InvoicesAppearAfterCharges,
        icon: Icons.receipt_long_outlined,
        action: FilledButton(onPressed: () => context.go('/finance'), child: Text(context.l10n.student360OpenFinance)),
      );
    }

    final totalDue = invoices.fold<double>(0, (s, i) => s + (i['amountDue'] as num? ?? 0).toDouble());
    final totalPaid = invoices.fold<double>(0, (s, i) => s + (i['amountPaid'] as num? ?? 0).toDouble());
    final balance = totalDue - totalPaid;
    final ctrlNo = invoices
        .map((i) => i['bankControlNumber']?.toString() ?? '')
        .firstWhere((c) => c.isNotEmpty, orElse: () => '');

    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            if (ctrlNo.isNotEmpty)
              SizedBox(
                width: 240,
                child: PremiumKpiCard(
                  label: 'Bank Control No.',
                  value: ctrlNo,
                  icon: Icons.confirmation_number_outlined,
                  accentColor: AppColors.seed,
                ),
              ),
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.student360TotalBilled,
                value: totalDue.toStringAsFixed(0),
                icon: Icons.request_quote_outlined,
                accentColor: AppColors.info,
              ),
            ),
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.student360Paid,
                value: totalPaid.toStringAsFixed(0),
                icon: Icons.payments_outlined,
                accentColor: AppColors.success,
              ),
            ),
            SizedBox(
              width: 200,
              child: PremiumKpiCard(
                label: context.l10n.student360Balance,
                value: balance.toStringAsFixed(0),
                icon: Icons.account_balance_wallet_outlined,
                accentColor: balance > 0 ? AppColors.warning : AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        ErpSectionCard(
          title: context.l10n.student360Invoices,
          child: Column(
            children: [
              for (final inv in invoices)
                _RecordTile(
                  title: inv['invoiceNo']?.toString() ?? inv['id']?.toString() ?? context.l10n.student360Invoice,
                  subtitle: context.l10n.student360DuePaid('${inv['amountDue']}', '${inv['amountPaid']}'),
                  trailing: ErpStatusChip(status: (inv['status'] ?? '—').toString()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class Student360HealthTab extends StatelessWidget {
  const Student360HealthTab({super.key, required this.detail, required this.snapshot});

  final StudentDetail detail;
  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final visits = snapshot.healthVisits;
    final records = snapshot.healthRecords;
    final hasAlerts = detail.healthNotes != null && detail.healthNotes!.trim().isNotEmpty;

    if (visits.isEmpty && records.isEmpty && !hasAlerts) {
      return ErpEmptyState(
        title: context.l10n.student360NoHealthRecords,
        message: context.l10n.student360HealthRecordsWillAppear,
        icon: Icons.health_and_safety_outlined,
        action: FilledButton(onPressed: () => context.go('/health'), child: Text(context.l10n.student360OpenHealthModule)),
      );
    }

    return ListView(
      children: [
        if (hasAlerts)
          ErpSectionCard(
            title: context.l10n.hmHealthAlerts,
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(child: Text(detail.healthNotes!)),
              ],
            ),
          ),
        if (hasAlerts) const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.student360ClinicVisits,
          subtitle: context.l10n.student360RecordedCount(visits.length),
          child: visits.isEmpty
              ? Text(context.l10n.student360NoClinicVisitsOnRecord, style: Theme.of(context).textTheme.bodyMedium)
              : Column(
                  children: [
                    for (final v in visits.take(15))
                      _RecordTile(
                        title: v['visitType']?.toString() ?? v['reason']?.toString() ?? context.l10n.student360Visit,
                        subtitle: v['date']?.toString() ?? v['visitedAt']?.toString() ?? '',
                        trailing: ErpStatusChip(status: (v['status'] ?? 'RECORDED').toString()),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.student360MedicationHistory,
          subtitle: context.l10n.student360EntriesCount(records.length),
          child: records.isEmpty
              ? Text(context.l10n.student360NoMedicationRecords, style: Theme.of(context).textTheme.bodyMedium)
              : Column(
                  children: [
                    for (final r in records.take(15))
                      _RecordTile(
                        title: r['medication']?.toString() ?? r['diagnosis']?.toString() ?? context.l10n.student360Record,
                        subtitle: r['notes']?.toString() ?? '',
                        trailing: null,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class Student360BoardingTab extends StatelessWidget {
  const Student360BoardingTab({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        StudentAdmissionAssignmentsPanel(detail: detail),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admissionBoardingAssignment,
          child: Column(
            children: [
              _InfoRow(label: context.l10n.hmStatus, value: detail.boardingDayLabel),
              if (detail.assignedDormitory != null)
                _InfoRow(label: context.l10n.student360Dormitory, value: detail.assignedDormitory!),
              if (detail.assignedRoom != null) _InfoRow(label: context.l10n.student360Room, value: detail.assignedRoom!),
              if (detail.assignedBed != null) _InfoRow(label: context.l10n.student360Bed, value: detail.assignedBed!),
              if (!detail.isBoarder)
                Text(
                  context.l10n.student360DayScholarTransportShown,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.navTransport,
          child: Column(
            children: [
              _InfoRow(
                label: context.l10n.requiredField,
                value: detail.transportRequired ? context.l10n.yes : context.l10n.no,
              ),
              if (detail.assignedTransportRoute != null)
                _InfoRow(label: context.l10n.admitPreferredRoute, value: detail.assignedTransportRoute!),
              if (detail.assignedTransportVehicle != null)
                _InfoRow(label: context.l10n.student360Vehicle, value: detail.assignedTransportVehicle!),
              if (detail.assignedTransportDriver != null)
                _InfoRow(label: context.l10n.student360Driver, value: detail.assignedTransportDriver!),
              if (detail.assignedTransportPickupPoint != null)
                _InfoRow(label: context.l10n.admitPickupPoint, value: detail.assignedTransportPickupPoint!),
            ],
          ),
        ),
      ],
    );
  }
}

class Student360DisciplineTab extends StatelessWidget {
  const Student360DisciplineTab({super.key, required this.snapshot});

  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final cases = snapshot.disciplineCases;
    if (cases.isEmpty) {
      return ErpEmptyState(
        title: context.l10n.student360NoDisciplineRecords,
        message: context.l10n.student360DisciplineRecordsWillAppear,
        icon: Icons.gavel_outlined,
        action: FilledButton(onPressed: () => context.go('/discipline'), child: Text(context.l10n.student360DisciplineModule)),
      );
    }

    return ListView(
      children: [
        ErpSectionCard(
          title: context.l10n.student360CasesActions,
          subtitle: context.l10n.student360OnRecordCount(cases.length),
          child: Column(
            children: [
              for (final c in cases)
                _RecordTile(
                  title: c['title']?.toString() ?? c['incidentType']?.toString() ?? context.l10n.student360Case,
                  subtitle: c['description']?.toString() ?? c['action']?.toString() ?? '',
                  trailing: ErpStatusChip(status: (c['status'] ?? c['severity'] ?? 'OPEN').toString()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class Student360WorkflowsTab extends StatelessWidget {
  const Student360WorkflowsTab({super.key, required this.snapshot});

  final Student360Snapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return StudentWorkflowHistoryPanel(
      workflowRequests: snapshot.workflowRequests,
      leaveRequests: snapshot.leaveRequests,
      gatePasses: snapshot.gatePasses,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.title, required this.subtitle, this.trailing});
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        hoverColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
