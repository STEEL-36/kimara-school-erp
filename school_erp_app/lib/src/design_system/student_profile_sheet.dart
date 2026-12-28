import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_avatar.dart';
import 'package:school_erp_app/src/design_system/premium_surface.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_admission_assignments_panel.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Premium student profile presented as bottom sheet (mobile) or side panel pattern.
Future<void> showStudentProfileSheet(
  BuildContext context,
  Student student, {
  StudentDetail? detail,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 720;
  if (isWide) {
    return showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 640),
          child: StudentProfilePanel(student: student, detail: detail),
        ),
      ),
    );
  }
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => StudentProfilePanel(
        student: student,
        detail: detail,
        scrollController: scrollController,
      ),
    ),
  );
}

class StudentProfilePanel extends StatelessWidget {
  const StudentProfilePanel({
    super.key,
    required this.student,
    this.detail,
    this.scrollController,
  });

  final Student student;
  final StudentDetail? detail;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = detail;

    final statusLabel = (d?.studentStatus ?? student.studentStatus).replaceAll('_', ' ');
    final academicLabel = d == null
        ? '—'
        : (d.academicApprovalStatus == 'APPROVED'
            ? 'Approved'
            : d.academicApprovalStatus.replaceAll('_', ' '));
    final opsLabel = d == null
        ? student.studentType
        : (d.boardingApprovalStatus != 'NOT_APPLICABLE'
            ? d.boardingApprovalStatus.replaceAll('_', ' ')
            : (d.transportRequired ? d.transportApprovalStatus.replaceAll('_', ' ') : 'Day scholar'));

    return Material(
      color: scheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: ListView(
        controller: scrollController,
        padding: AppSpacing.page,
        children: [
          Row(
            children: [
              StudentAvatar(
                fullName: student.fullName,
                photoFileName: d?.passportPhotoFileName,
                passportPhotoDocumentId: d?.passportPhotoDocumentId ?? student.passportPhotoDocumentId,
                radius: 32,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student.fullName, style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                      '${student.className} · ${student.streamName}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(label: Text(student.studentType), visualDensity: VisualDensity.compact),
                        Chip(label: Text(student.admissionNo), visualDensity: VisualDensity.compact),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 200,
                child: PremiumKpiCard(
                  label: 'Status',
                  value: statusLabel,
                  icon: Icons.fact_check_outlined,
                  accentColor: (d?.isFullyActive ?? student.studentStatus == 'ACTIVE')
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ),
              SizedBox(
                width: 200,
                child: PremiumKpiCard(
                  label: 'Academic approval',
                  value: academicLabel,
                  icon: Icons.school_outlined,
                  accentColor: AppColors.info,
                ),
              ),
              SizedBox(
                width: 200,
                child: PremiumKpiCard(
                  label: 'Boarding / transport',
                  value: opsLabel,
                  icon: Icons.verified_outlined,
                  accentColor: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/students/${student.id}');
            },
            icon: const Icon(Icons.open_in_full, size: 18),
            label: const Text('Open Student 360'),
          ),
          if (d != null) ...[
            const SizedBox(height: AppSpacing.xl),
            StudentAdmissionAssignmentsPanel(detail: d),
          ] else ...[
            const SizedBox(height: AppSpacing.xl),
            PremiumSurface(
              glassHeader: Text('Guardian & boarding', style: Theme.of(context).textTheme.titleMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(label: 'Scholar type', value: student.studentType),
                  _InfoRow(
                    label: 'Boarding',
                    value: student.studentType.toLowerCase().contains('board') ? 'Boarder' : 'Day',
                  ),
                  const _InfoRow(label: 'Transport', value: '—'),
                ],
              ),
            ),
          ],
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
        children: [
          SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
