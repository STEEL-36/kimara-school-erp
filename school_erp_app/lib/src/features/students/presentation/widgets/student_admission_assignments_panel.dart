import 'package:flutter/material.dart';
import 'package:school_erp_app/src/design_system/premium_surface.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Admission workflow status — academic, transport, and two-step boarding.
class StudentAdmissionAssignmentsPanel extends StatelessWidget {
  const StudentAdmissionAssignmentsPanel({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final isBoarder = detail.studentType == 'BOARDING' || detail.boardingApprovalStatus != 'NOT_APPLICABLE';

    return PremiumSurface(
      glassHeader: Text('Admission & assignments', style: Theme.of(context).textTheme.titleMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AssignmentStatusRow(label: 'Overall status', status: detail.studentStatus),
          _AssignmentStatusRow(label: 'Academic master', status: detail.academicApprovalStatus),
          if (detail.transportApprovalStatus != 'NOT_APPLICABLE') ...[
            _AssignmentStatusRow(label: 'Transport (driver)', status: detail.transportApprovalStatus),
            if (detail.assignedTransportRoute != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _InfoRow(label: 'Bus route', value: detail.assignedTransportRoute!),
              _InfoRow(label: 'Vehicle', value: detail.assignedTransportVehicle ?? '—'),
              _InfoRow(label: 'Driver', value: detail.assignedTransportDriver ?? '—'),
              if (detail.assignedTransportPickupPoint != null)
                _InfoRow(label: 'Pickup point', value: detail.assignedTransportPickupPoint!),
            ] else if (detail.route != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _InfoRow(label: 'Requested route', value: detail.route!),
              if (detail.pickupPoint != null) _InfoRow(label: 'Pickup point', value: detail.pickupPoint!),
            ],
          ],
          if (isBoarder) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Boarding placement', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            _AssignmentStatusRow(
              label: 'Head matron (dormitory)',
              status: boardingDormitoryStatus(detail.boardingApprovalStatus),
            ),
            _AssignmentStatusRow(
              label: 'Dorm matron (room & bed)',
              status: boardingBedStatus(detail.boardingApprovalStatus),
            ),
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              label: 'Dormitory',
              value: detail.assignedDormitory ?? (detail.boardingApprovalStatus == 'PENDING' ? 'Awaiting head matron' : '—'),
            ),
            _InfoRow(
              label: 'Room',
              value: detail.assignedRoom ??
                  (detail.boardingApprovalStatus == 'DORMITORY_ASSIGNED' ? 'Awaiting dorm matron' : '—'),
            ),
            _InfoRow(
              label: 'Bed',
              value: detail.assignedBed ??
                  (detail.boardingApprovalStatus == 'DORMITORY_ASSIGNED' ? 'Awaiting dorm matron' : '—'),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _AssignmentStatusRow(label: 'Accounts (fees)', status: detail.financeApprovalStatus),
          if (detail.financeApprovalStatus == 'ACCEPTED' && detail.assignedFeeCharges.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Assigned charges', style: Theme.of(context).textTheme.titleSmall),
            for (final charge in detail.assignedFeeCharges)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${charge['label'] ?? 'Fee'} — ${charge['chargeType'] ?? ''} — '
                  '${charge['totalAmount'] ?? ''} TZS',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

String boardingDormitoryStatus(String boardingApprovalStatus) => switch (boardingApprovalStatus) {
      'PENDING' => 'PENDING',
      'DORMITORY_ASSIGNED' || 'ACCEPTED' => 'ACCEPTED',
      _ => 'NOT APPLICABLE',
    };

String boardingBedStatus(String boardingApprovalStatus) => switch (boardingApprovalStatus) {
      'PENDING' => 'PENDING',
      'DORMITORY_ASSIGNED' => 'PENDING',
      'ACCEPTED' => 'ACCEPTED',
      _ => 'NOT APPLICABLE',
    };

class _AssignmentStatusRow extends StatelessWidget {
  const _AssignmentStatusRow({required this.label, required this.status});
  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'ACCEPTED' => AppColors.success,
      'PENDING' || 'DORMITORY ASSIGNED' || 'DORMITORY_ASSIGNED' => AppColors.warning,
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 168, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Chip(
            label: Text(status.replaceAll('_', ' ')),
            backgroundColor: color.withValues(alpha: 0.12),
            labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 168, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
