import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_avatar.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentAdmissionConfirmationPage extends ConsumerStatefulWidget {
  const StudentAdmissionConfirmationPage({super.key, required this.studentId});
  final String studentId;

  @override
  ConsumerState<StudentAdmissionConfirmationPage> createState() => _StudentAdmissionConfirmationPageState();
}

class _StudentAdmissionConfirmationPageState extends ConsumerState<StudentAdmissionConfirmationPage> {
  var _downloading = false;

  Future<void> _downloadPdf() async {
    setState(() => _downloading = true);
    try {
      final role = ref.read(authSessionProvider)?.primaryRoleCode ?? '';
      final result = await ref.read(studentRepositoryProvider).exportAdmissionConfirmation(
            studentId: widget.studentId,
            roleHeader: role,
          );
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 == null || contentBase64.isEmpty) {
        throw StateError('PDF content missing');
      }
      final fileName = result['fileName'] as String? ?? 'admission.pdf';
      final bytes = base64Decode(contentBase64);
      downloadFile(bytes: bytes, filename: fileName, mimeType: 'application/pdf');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.admissionDownloaded(fileName))));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _previewPdf() async {
    setState(() => _downloading = true);
    try {
      final role = ref.read(authSessionProvider)?.primaryRoleCode ?? '';
      final result = await ref.read(studentRepositoryProvider).exportAdmissionConfirmation(
            studentId: widget.studentId,
            roleHeader: role,
          );
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 == null || contentBase64.isEmpty) return;
      final fileName = result['fileName'] as String? ?? 'admission.pdf';
      if (canViewFileInBrowser) {
        viewFile(bytes: base64Decode(contentBase64), filename: fileName, mimeType: 'application/pdf');
      } else {
        await _downloadPdf();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(studentDetailProvider(widget.studentId));
    final regAsync = ref.watch(studentRegistrationForEditProvider(widget.studentId));
    final scheme = Theme.of(context).colorScheme;

    if (detailAsync.isLoading || regAsync.isLoading) {
      return ErpPageScaffold(
        title: context.l10n.student360AdmissionConfirmation,
        showBack: true,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (detailAsync.hasError) {
      return ErpPageScaffold(
        title: context.l10n.student360AdmissionConfirmation,
        showBack: true,
        child: Center(child: Text(apiErrorMessage(detailAsync.error!))),
      );
    }
    if (regAsync.hasError) {
      return ErpPageScaffold(
        title: context.l10n.student360AdmissionConfirmation,
        showBack: true,
        child: Center(child: Text(apiErrorMessage(regAsync.error!))),
      );
    }

    final detail = detailAsync.value!;
    final reg = regAsync.value!;
    final documents = detail.documents;
    final fullName = detail.fullName;
    final schoolName = ref.watch(brandedSchoolDisplayNameProvider);

    return _buildContent(context, scheme, detail, reg, documents, fullName, schoolName);
  }

  Widget _buildContent(
    BuildContext context,
    ColorScheme scheme,
    StudentDetail detail,
    StudentRegistration reg,
    List<Map<String, dynamic>> documents,
    String fullName,
    String schoolName,
  ) {
    final institutionName =
        schoolName.isNotEmpty ? schoolName : context.l10n.admissionSchoolName;

    return ErpPageScaffold(
      scrollBody: false,
          title: context.l10n.student360AdmissionConfirmation,
          subtitle: detail.admissionNo,
          showBack: true,
          actions: [
            TextButton.icon(
              onPressed: _downloading ? null : _previewPdf,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(context.l10n.admissionPreviewPdf),
            ),
            FilledButton.icon(
              onPressed: _downloading ? null : _downloadPdf,
              icon: _downloading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.download_outlined, size: 18),
              label: Text(context.l10n.admissionDownloadPdf),
            ),
          ],
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const BrandedLogoMark(size: 56, useSchoolBranding: true),
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            width: 88,
                            child: Text(
                              institutionName,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      StudentAvatar(
                        fullName: fullName,
                        passportPhotoDocumentId: detail.passportPhotoDocumentId,
                        radius: 36,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(institutionName, style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 4),
                            Text(
                              context.l10n.admissionStudentAdmissionConfirmation,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(fullName, style: Theme.of(context).textTheme.titleMedium),
                            Text(context.l10n.admissionNoLabel(detail.admissionNo)),
                            Text(context.l10n.admissionClassStreamYear(detail.className, detail.streamName, detail.academicYear)),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              children: [
                                Chip(
                                  avatar: const Icon(Icons.hourglass_top, size: 16),
                                  label: Text(_statusLabel(context, detail.studentStatus)),
                                ),
                                Chip(label: Text(detail.studentType == 'BOARDING' ? context.l10n.navBoarding : context.l10n.admissionDayScholar)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _InteractiveSection(
                title: context.l10n.admitAdmissionDetails,
                icon: Icons.school_outlined,
                initiallyExpanded: true,
                rows: [
                  _Row(context.l10n.admitAdmissionNumber, detail.admissionNo),
                  _Row(context.l10n.admitAcademicYear, detail.academicYear),
                  _Row(context.l10n.admissionClassStream, '${detail.className} · ${detail.streamName}'),
                  _Row(context.l10n.admitStudentType, detail.studentType == 'BOARDING' ? context.l10n.navBoarding : context.l10n.admissionDayScholar),
                  _Row(context.l10n.admissionTransferStatus, _transferLabel(context, reg.transferStatus)),
                ],
              ),
              _InteractiveSection(
                title: context.l10n.admissionStudentInformation,
                icon: Icons.person_outline,
                rows: [
                  _Row(context.l10n.admissionFullName, fullName),
                  _Row(context.l10n.admitGender, reg.gender),
                  _Row(context.l10n.admitDateOfBirth, reg.dateOfBirth),
                  _Row(context.l10n.admissionNationality, reg.nationality),
                  _Row(context.l10n.admitNidaNumber, reg.nidaNumber),
                  _Row(context.l10n.admissionBirthCertificateNo, reg.birthCertificateNo),
                  _Row(context.l10n.admitReligion, reg.religion),
                  _Row(context.l10n.hmBloodGroup, reg.bloodGroup),
                  _Row(context.l10n.admitPhone, reg.phone),
                  _Row(context.l10n.hmEmail, reg.email),
                  _Row(context.l10n.hmAddress, reg.address),
                  _Row(context.l10n.hmRegion, reg.region),
                  _Row(context.l10n.admitDistrict, reg.district),
                  _Row(context.l10n.admitWard, reg.ward),
                  _Row(context.l10n.admitPreviousSchool, reg.previousSchool),
                  _Row(context.l10n.admitPreviousSchoolHeadmasterPhone, reg.previousSchoolHeadmasterPhone),
                ],
              ),
              _InteractiveSection(
                title: context.l10n.admissionParentsGuardians,
                icon: Icons.family_restroom_outlined,
                rows: [
                  _Row(context.l10n.admitPrimaryContact, _primaryLabel(context, reg.primaryContact)),
                  _Row(context.l10n.admitFather, _person(reg.fatherFirstName, reg.fatherMiddleName, reg.fatherLastName)),
                  _Row(context.l10n.admissionFatherNida, reg.fatherNida),
                  _Row(context.l10n.admissionFatherPhone, reg.fatherPhone),
                  _Row(context.l10n.admissionFatherEmail, reg.fatherEmail),
                  _Row(context.l10n.admitMother, _person(reg.motherFirstName, reg.motherMiddleName, reg.motherLastName)),
                  _Row(context.l10n.admissionMotherNida, reg.motherNida),
                  _Row(context.l10n.admissionMotherPhone, reg.motherPhone),
                  _Row(context.l10n.admissionMotherEmail, reg.motherEmail),
                  _Row(context.l10n.admissionGuardian, _person(reg.guardianFirstName, reg.guardianMiddleName, reg.guardianLastName)),
                  _Row(context.l10n.admissionGuardianNida, reg.guardianNida),
                  _Row(context.l10n.admissionGuardianPhone, reg.guardianPhone),
                  _Row(context.l10n.admissionGuardianEmail, reg.guardianEmail),
                  _Row(context.l10n.admissionGuardianRelation, reg.guardianRelation),
                  _Row(context.l10n.admitEmergencyContact, reg.emergencyContactName),
                  _Row(context.l10n.admissionEmergencyPhone, reg.emergencyContactPhone),
                ],
              ),
              _InteractiveSection(
                title: context.l10n.admissionDocumentsSubmitted,
                icon: Icons.folder_open_outlined,
                initiallyExpanded: true,
                child: documents.isEmpty
                    ? Text(
                        context.l10n.admissionNoDocumentsYet,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      )
                    : Column(
                        children: documents.map((d) {
                          final type = d['documentType']?.toString() ?? '';
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.check_circle, color: scheme.primary, size: 20),
                            title: Text(_docLabel(type)),
                            subtitle: Text(d['fileName']?.toString() ?? context.l10n.admissionUploaded),
                          );
                        }).toList(),
                      ),
              ),
              _InteractiveSection(
                title: context.l10n.admissionEnrollmentWorkflow,
                icon: Icons.route_outlined,
                child: Column(
                  children: [
                    _WorkflowStep(
                      label: context.l10n.admissionAcademicApproval,
                      status: detail.academicApprovalStatus,
                      done: detail.academicApprovalStatus == 'ACCEPTED',
                    ),
                    _WorkflowStep(
                      label: context.l10n.admissionTransportAssignment,
                      status: detail.transportApprovalStatus,
                      done: detail.transportApprovalStatus == 'ASSIGNED' || detail.transportApprovalStatus == 'NOT_APPLICABLE',
                    ),
                    _WorkflowStep(
                      label: context.l10n.admissionBoardingAssignment,
                      status: detail.boardingApprovalStatus,
                      done: detail.boardingApprovalStatus == 'ASSIGNED' || detail.boardingApprovalStatus == 'NOT_APPLICABLE',
                    ),
                    _WorkflowStep(
                      label: context.l10n.admissionFinanceFees,
                      status: detail.financeApprovalStatus,
                      done: detail.financeApprovalStatus == 'ASSIGNED',
                    ),
                  ],
                ),
              ),
              if (detail.transportRequired || (reg.healthNotes ?? '').isNotEmpty) ...[
                _InteractiveSection(
                  title: context.l10n.admitTabHealthTransport,
                  icon: Icons.local_hospital_outlined,
                  rows: [
                    _Row(context.l10n.admitHealthNotes, reg.healthNotes),
                    _Row(context.l10n.admissionTransportRequired, detail.transportRequired ? context.l10n.yes : context.l10n.no),
                    if (detail.transportRequired) _Row(context.l10n.admitPreferredRoute, reg.route),
                    if (detail.transportRequired) _Row(context.l10n.admitPickupPoint, reg.pickupPoint),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.admissionOfficialCopy,
                subtitle: context.l10n.admissionOfficialCopySubtitle,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: _downloading ? null : _downloadPdf,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(context.l10n.admissionDownloadPdf),
                    ),
                    OutlinedButton.icon(
                      onPressed: _downloading ? null : _previewPdf,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(context.l10n.admissionOpenPdf),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/workflow/systems?pipeline=student_admission'),
                      icon: const Icon(Icons.account_tree_outlined),
                      label: Text(context.l10n.admissionSystemsWorkflows),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/students/${widget.studentId}'),
                      icon: const Icon(Icons.person_outline),
                      label: Text(context.l10n.admissionViewStudentRecord),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
  }
}

class _Row {
  const _Row(this.label, this.value);
  final String label;
  final String? value;
}

class _InteractiveSection extends StatelessWidget {
  const _InteractiveSection({
    required this.title,
    required this.icon,
    this.rows = const [],
    this.child,
    this.initiallyExpanded = false,
  });

  final String title;
  final IconData icon;
  final List<_Row> rows;
  final Widget? child;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final visibleRows = rows.where((r) => r.value != null && r.value!.trim().isNotEmpty).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon),
          title: Text(title, style: Theme.of(context).textTheme.titleSmall),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          children: [
            if (child != null) child!,
            if (visibleRows.isNotEmpty)
              ...visibleRows.map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 140, child: Text(r.label, style: Theme.of(context).textTheme.bodySmall)),
                      Expanded(child: Text(r.value!, style: Theme.of(context).textTheme.bodyMedium)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WorkflowStep extends StatelessWidget {
  const _WorkflowStep({required this.label, required this.status, required this.done});
  final String label;
  final String status;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? Colors.green : null),
      title: Text(label),
      trailing: Chip(label: Text(status)),
    );
  }
}

String _person(String? first, String? middle, String? last) {
  final name = [first, middle, last].where((p) => p != null && p.trim().isNotEmpty).join(' ').trim();
  return name.isEmpty ? '—' : name;
}

String _statusLabel(BuildContext context, String status) => switch (status) {
      'PENDING_APPROVAL' => context.l10n.hmPendingActivation,
      'ACTIVE' => context.l10n.hmActive,
      _ => status,
    };

String _transferLabel(BuildContext context, String? status) => switch (status) {
      'NOT_APPLICABLE' => context.l10n.admissionNewAdmission,
      'PENDING' => context.l10n.admissionTransferPending,
      'APPROVED' => context.l10n.admissionTransferApproved,
      _ => status ?? '—',
    };

String _primaryLabel(BuildContext context, String? contact) => switch (contact) {
      'FATHER' => context.l10n.admitFather,
      'MOTHER' => context.l10n.admitMother,
      'GUARDIAN' => context.l10n.admissionGuardian,
      _ => contact ?? '—',
    };

String _docLabel(String type) => switch (type) {
      'PASSPORT_PHOTO' => 'Student passport photo',
      'BIRTH_CERTIFICATE' => 'Birth certificate',
      'FATHER_ID' => 'Father passport / NIDA',
      'MOTHER_ID' => 'Mother passport / NIDA',
      'GUARDIAN_ID' => 'Guardian passport / NIDA',
      'TRANSFER_LETTER' => 'Transfer letter',
      'MEDICAL_REPORT' => 'Medical report',
      _ => type.isEmpty ? 'Document' : type,
    };
