import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/domain/hr_document_utils.dart';
import 'package:school_erp_app/src/features/hr/presentation/widgets/hr_employee_avatar.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HrEmployeeEnrollmentConfirmationPage extends ConsumerStatefulWidget {
  const HrEmployeeEnrollmentConfirmationPage({super.key, required this.employeeId});
  final String employeeId;

  @override
  ConsumerState<HrEmployeeEnrollmentConfirmationPage> createState() => _HrEmployeeEnrollmentConfirmationPageState();
}

class _HrEmployeeEnrollmentConfirmationPageState extends ConsumerState<HrEmployeeEnrollmentConfirmationPage> {
  var _downloading = false;

  Future<void> _downloadPdf() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloading = true);
    try {
      final result = await ref.read(hrRepositoryProvider).exportEnrollmentConfirmation(widget.employeeId);
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 == null || contentBase64.isEmpty) {
        throw StateError(l10n.hrecPdfContentMissing);
      }
      final fileName = result['fileName'] as String? ?? l10n.hrecEnrollmentPdfDefaultName;
      downloadFile(bytes: base64Decode(contentBase64), filename: fileName, mimeType: 'application/pdf');
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.hrecDownloaded(fileName))));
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
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _downloading = true);
    try {
      final result = await ref.read(hrRepositoryProvider).exportEnrollmentConfirmation(widget.employeeId);
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 == null || contentBase64.isEmpty) return;
      final fileName = result['fileName'] as String? ?? l10n.hrecEnrollmentPdfDefaultName;
      if (canViewFileInBrowser) {
        viewFile(bytes: base64Decode(contentBase64), filename: fileName, mimeType: 'application/pdf');
      } else {
        await _downloadPdf();
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(hrEmployeeProvider(widget.employeeId));
    final scheme = Theme.of(context).colorScheme;

    return async.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.hrecEnrollmentConfirmationTitle,
        showBack: true,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.hrecEnrollmentConfirmationTitle,
        showBack: true,
        child: Center(child: Text(apiErrorMessage(e))),
      ),
      data: (employee) => _buildContent(context, scheme, employee, ref.watch(brandedSchoolDisplayNameProvider)),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme scheme, Map<String, dynamic> employee, String schoolName) {
    final institutionName =
        schoolName.isNotEmpty ? schoolName : context.l10n.hrecDelloSchool;
    final profile = Map<String, dynamic>.from(employee['profile'] as Map? ?? const {});
    final payroll = Map<String, dynamic>.from(profile['payrollInfo'] as Map? ?? const {});
    final medical = Map<String, dynamic>.from(profile['medicalInfo'] as Map? ?? const {});
    final academic = Map<String, dynamic>.from(profile['academicInfo'] as Map? ?? const {});
    final attendance = Map<String, dynamic>.from(profile['attendanceInfo'] as Map? ?? const {});
    final documents = (employee['documents'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final name = employee['fullName']?.toString() ?? employee['name']?.toString() ?? context.l10n.hrEmployee;
    final staffType = profile['staffType'] as String? ?? '';
    final isTeaching = staffType == 'TEACHING';

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.hrecEnrollmentConfirmationTitle,
      subtitle: employee['employeeNumber']?.toString(),
      showBack: true,
      actions: [
        TextButton.icon(
          onPressed: _downloading ? null : _previewPdf,
          icon: const Icon(Icons.visibility_outlined, size: 18),
          label: Text(context.l10n.hrecPreviewPdf),
        ),
        FilledButton.icon(
          onPressed: _downloading ? null : _downloadPdf,
          icon: _downloading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download_outlined, size: 18),
          label: Text(context.l10n.hrecDownloadPdf),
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
                  HrEmployeeAvatar(
                    fullName: name,
                    passportPhotoDocumentId: passportPhotoDocumentId(employee),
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
                          context.l10n.hrecEmployeeEnrollmentConfirmation,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(name, style: Theme.of(context).textTheme.titleMedium),
                        Text(context.l10n.hrecEmployeeNumber(employee['employeeNumber']?.toString() ?? '')),
                        Text(
                          '${employee['departmentName'] ?? employee['departmentId']} · ${profile['designation'] ?? employee['roleId']}',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Chip(
                              avatar: const Icon(Icons.badge_outlined, size: 16),
                              label: Text(_statusLabel(context, employee['status']?.toString())),
                            ),
                            Chip(label: Text(_staffTypeLabel(context, staffType))),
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
            title: context.l10n.hrecEmploymentDetails,
            icon: Icons.work_outline,
            initiallyExpanded: true,
            rows: [
              _Row(context.l10n.hrfEmployeeNumberAuto, employee['employeeNumber']?.toString()),
              _Row(context.l10n.hrfDepartmentLabel, employee['departmentName']?.toString() ?? employee['departmentId']?.toString()),
              _Row(context.l10n.hrfDesignationPositionLabel, profile['designation']?.toString() ?? employee['roleId']?.toString()),
              _Row(context.l10n.hrfStaffTypeLabel, _staffTypeLabel(context, staffType)),
              _Row(context.l10n.hrfEmploymentTypeLabel, _employmentTypeLabel(context, employee['employmentType']?.toString())),
              _Row(context.l10n.hrfDateHiredLabel, employee['hireDate']?.toString()),
              _Row(context.l10n.hrfProbationStartLabel, profile['probationStartDate']?.toString()),
              _Row(context.l10n.hrfProbationEndLabel, profile['probationEndDate']?.toString()),
              _Row(context.l10n.hrfStatusLabel, _statusLabel(context, employee['status']?.toString())),
            ],
          ),
          _InteractiveSection(
            title: context.l10n.hrecPersonalInformation,
            icon: Icons.person_outline,
            rows: [
              _Row(context.l10n.ssaFullName, name),
              _Row(context.l10n.hrfGenderLabel, employee['gender']?.toString()),
              _Row(context.l10n.hrfDateOfBirthLabel, employee['dateOfBirth']?.toString()),
              _Row(context.l10n.hrfNationalityLabel, profile['nationality']?.toString()),
              _Row(context.l10n.hrfMaritalStatusLabel, profile['maritalStatus']?.toString()),
              _Row(context.l10n.hrfNationalIdLabel, employee['nationalId']?.toString()),
              _Row(context.l10n.hrfVoterIdLabel, profile['voterIdNumber']?.toString()),
              _Row(context.l10n.hrfDrivingLicenseLabel, profile['drivingLicenseNumber']?.toString()),
            ],
          ),
          _InteractiveSection(
            title: context.l10n.hrecContactAddress,
            icon: Icons.contact_mail_outlined,
            rows: [
              _Row(context.l10n.hrfPhoneLabel, employee['phone']?.toString()),
              _Row(context.l10n.hrfAlternativePhoneLabel, profile['altPhone']?.toString()),
              _Row(context.l10n.email, employee['email']?.toString()),
              _Row(context.l10n.hrfAddressLabel, employee['address']?.toString()),
              _Row(context.l10n.hrfRegionLabel, profile['region']?.toString()),
              _Row(context.l10n.hrfDistrictLabel, profile['district']?.toString()),
              _Row(context.l10n.hrfWardLabel, profile['ward']?.toString()),
              _Row(context.l10n.hrfEmergencyContactNameLabel, profile['emergencyContactName']?.toString()),
              _Row(context.l10n.hrfEmergencyContactPhoneLabel, profile['emergencyContactPhone']?.toString()),
              _Row(context.l10n.hrfEmergencyRelationshipLabel, profile['emergencyContactRelationship']?.toString()),
            ],
          ),
          _InteractiveSection(
            title: context.l10n.hrecPayrollStatutory,
            icon: Icons.payments_outlined,
            rows: [
              _Row(context.l10n.hrfBasicSalaryInputLabel, employee['basicSalary']?.toString()),
              _Row(context.l10n.hrfBankNameLabel, payroll['bankName']?.toString()),
              _Row(context.l10n.hrfAccountNameLabel, payroll['accountName']?.toString()),
              _Row(context.l10n.hrfAccountNumberLabel, payroll['accountNumber']?.toString()),
              _Row(context.l10n.hrfBranchLabel, payroll['branch']?.toString()),
              _Row(context.l10n.hrfMobileMoneyNumberLabel, payroll['mobileMoneyNumber']?.toString()),
              _Row(context.l10n.hrfTinLabel, employee['tinNumber']?.toString()),
              _Row(context.l10n.hrfNssfLabel, employee['nssfNumber']?.toString()),
              _Row(context.l10n.hrfPensionLabel, employee['pensionNumber']?.toString()),
              _Row(context.l10n.hrfPayeNumberLabel, payroll['payeNumber']?.toString()),
            ],
          ),
          if (isTeaching)
            _InteractiveSection(
              title: context.l10n.hrecAcademicQualifications,
              icon: Icons.school_outlined,
              rows: [
                _Row(context.l10n.hrfSchoolLevelLabel, academic['teachingLevel']?.toString()),
                _Row(context.l10n.hrfProfessionalRegistrationLabel, academic['professionalRegistration']?.toString()),
                _Row(context.l10n.hrfTeachingLicenseLabel, academic['teachingLicense']?.toString()),
                _Row(context.l10n.hrecSubjectsQualified, academic['subjectsQualified']?.toString()),
                _Row(context.l10n.hrecClassesTaught, academic['classesTaught']?.toString()),
                _Row(context.l10n.hrecYearsOfExperience, academic['yearsOfExperience']?.toString()),
              ],
            ),
          _InteractiveSection(
            title: context.l10n.hrecMedicalAttendance,
            icon: Icons.local_hospital_outlined,
            rows: [
              _Row(context.l10n.hrfBloodGroupLabel, medical['bloodGroup']?.toString()),
              _Row(context.l10n.hrfAllergiesLabel, medical['allergies']?.toString()),
              _Row(context.l10n.hrfChronicConditionsLabel, medical['chronicConditions']?.toString()),
              _Row(context.l10n.hrfMedicalNotesLabel, medical['medicalNotes']?.toString()),
              _Row(context.l10n.hrfCheckInMethodLabel, attendance['checkInMethod']?.toString()),
              _Row(context.l10n.hrfRfidCardNumberLabel, attendance['rfidCardNumber']?.toString()),
              _Row(context.l10n.hrfFingerprintIdLabel, attendance['fingerprintId']?.toString()),
            ],
          ),
          _InteractiveSection(
            title: context.l10n.sahIdentityAccessTitle,
            icon: Icons.admin_panel_settings_outlined,
            rows: [
              _Row(context.l10n.hrfUsernameEmailLoginLabel, profile['username']?.toString()),
              _Row(context.l10n.hrfSystemRoleLabel, profile['systemRole']?.toString() ?? employee['roleId']?.toString()),
              _Row(context.l10n.hrfAccountStatusLabel, profile['accountStatus']?.toString()),
            ],
          ),
          _InteractiveSection(
            title: context.l10n.hrecDocumentsSubmitted,
            icon: Icons.folder_open_outlined,
            initiallyExpanded: true,
            child: documents.isEmpty
                ? Text(
                    context.l10n.hrecNoDocumentsYet,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  )
                : Column(
                    children: documents.map((d) {
                      final type = d['documentType']?.toString() ?? '';
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.check_circle, color: scheme.primary, size: 20),
                        title: Text(_docLabel(context, type)),
                        subtitle: Text(d['fileName']?.toString() ?? context.l10n.hrdUploaded),
                      );
                    }).toList(),
                  ),
          ),
          _InteractiveSection(
            title: context.l10n.hrecOnboardingWorkflow,
            icon: Icons.route_outlined,
            child: Column(
              children: [
                _WorkflowStep(label: context.l10n.hrecHrRecordCreated, status: context.l10n.hrecCreated, done: true),
                _WorkflowStep(
                  label: context.l10n.hrecDocumentsSubmitted,
                  status: documents.isNotEmpty ? context.l10n.hrecSubmitted : context.l10n.hrecPending,
                  done: documents.isNotEmpty,
                ),
                _WorkflowStep(
                  label: context.l10n.hrecSystemAccount,
                  status: profile['accountStatus']?.toString() ?? context.l10n.hrecPending,
                  done: (profile['accountStatus']?.toString().toUpperCase() ?? '') == 'ACTIVE',
                ),
                _WorkflowStep(
                  label: context.l10n.hrecPayrollSetup,
                  status: _payrollReady(employee, payroll) ? context.l10n.hrecReady : context.l10n.hrecPending,
                  done: _payrollReady(employee, payroll),
                ),
                if (isTeaching)
                  _WorkflowStep(
                    label: context.l10n.hrecTeachingQualifications,
                    status: _teachingReady(academic) ? context.l10n.hrecRecorded : context.l10n.hrecPending,
                    done: _teachingReady(academic),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: context.l10n.hrecOfficialCopy,
            subtitle: context.l10n.hrecOfficialCopySubtitle,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: _downloading ? null : _downloadPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: Text(context.l10n.hrecDownloadPdf),
                ),
                OutlinedButton.icon(
                  onPressed: _downloading ? null : _previewPdf,
                  icon: const Icon(Icons.open_in_new),
                  label: Text(context.l10n.hrecOpenPdf),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/workflow/systems?pipeline=employee_enrollment'),
                  icon: const Icon(Icons.account_tree_outlined),
                  label: Text(context.l10n.workflowHowDelloWorks),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/hr/employees/${widget.employeeId}'),
                  icon: const Icon(Icons.person_outline),
                  label: Text(context.l10n.hrecViewEmployeeRecord),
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

bool _payrollReady(Map<String, dynamic> employee, Map<String, dynamic> payroll) {
  final salary = employee['basicSalary'];
  final bank = payroll['bankName'] ?? payroll['accountNumber'];
  return (salary != null && '$salary'.trim().isNotEmpty) || (bank != null && '$bank'.trim().isNotEmpty);
}

bool _teachingReady(Map<String, dynamic> academic) {
  final subjects = academic['subjectsQualified'] ?? academic['subjectCount'];
  return subjects != null && '$subjects'.trim().isNotEmpty;
}

String _statusLabel(BuildContext context, String? status) => switch (status?.toUpperCase()) {
      'ACTIVE' => context.l10n.soActive,
      'ON_LEAVE' => context.l10n.hrecOnLeave,
      'SUSPENDED' => context.l10n.hrecSuspended,
      'TERMINATED' => context.l10n.hrecTerminated,
      _ => status ?? '—',
    };

String _staffTypeLabel(BuildContext context, String? type) => switch (type) {
      'TEACHING' => context.l10n.hrecTeachingStaff,
      'NON_TEACHING' => context.l10n.hrecNonTeachingStaff,
      _ => type ?? '—',
    };

String _employmentTypeLabel(BuildContext context, String? type) => switch (type?.toUpperCase()) {
      'PERMANENT' => context.l10n.hrecPermanent,
      'CONTRACT' => context.l10n.hrecContract,
      'PART_TIME' => context.l10n.hrecPartTime,
      'INTERN' => context.l10n.hrecIntern,
      _ => type ?? '—',
    };

String _docLabel(BuildContext context, String type) => switch (type) {
      'PASSPORT_PHOTO' => context.l10n.hrdPassportPhoto,
      'EMPLOYMENT_CONTRACT' => context.l10n.hrdEmploymentContract,
      'ACADEMIC_CERTIFICATE' => context.l10n.hrdCertificate,
      _ => type.isEmpty ? context.l10n.hrecDocument : type,
    };
