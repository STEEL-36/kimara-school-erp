import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_avatar.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Student 360 identity header — stacked on mobile, horizontal on desktop.
class AdaptiveStudentProfileHeader extends StatelessWidget {
  const AdaptiveStudentProfileHeader({
    super.key,
    required this.student,
    this.detail,
  });

  final Student student;
  final StudentDetail? detail;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final boardingLabel = d?.boardingDayLabel ??
        (student.studentType.toLowerCase().contains('board') ? 'Boarding' : 'Day scholar');
    final isMobile = ErpBreakpoints.isMobile(context);

    final avatar = StudentAvatar(
      fullName: student.fullName,
      photoFileName: d?.passportPhotoFileName,
      passportPhotoDocumentId: d?.passportPhotoDocumentId ?? student.passportPhotoDocumentId,
      radius: isMobile ? 36 : 40,
    );

    final meta = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(student.fullName, style: Theme.of(context).textTheme.titleLarge),
        Text('${student.className} · ${student.streamName}'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(student.admissionNo), visualDensity: VisualDensity.compact),
            Chip(label: Text(boardingLabel), visualDensity: VisualDensity.compact),
            if (d != null) ErpStatusChip(status: d.studentStatus),
            ActionChip(
              avatar: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit profile'),
              onPressed: () => context.go('/students/${student.id}/edit'),
            ),
          ],
        ),
      ],
    );

    return Semantics(
      container: true,
      label: 'Student profile ${student.fullName}',
      child: Container(
        padding: EdgeInsets.all(isMobile ? AppSpacing.lg : 20),
        decoration: BoxDecoration(
          color: context.sisPrimaryContainer.withValues(alpha: 0.65),
          borderRadius: SisTheme.radiusMd,
          border: Border.all(color: context.sisPrimary.withValues(alpha: 0.35)),
        ),
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: avatar),
                  const SizedBox(height: AppSpacing.lg),
                  meta,
                ],
              )
            : Row(
                children: [
                  avatar,
                  const SizedBox(width: 20),
                  Expanded(child: meta),
                ],
              ),
      ),
    );
  }
}
