import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/students/domain/student_document_utils.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/admission_file_field.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

Future<void> viewLocalAdmissionFile(BuildContext context, PickedAdmissionFile file) async {
  if (isStudentImageMime(file.mimeType, fileName: file.fileName)) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(child: Text(file.fileName, style: Theme.of(ctx).textTheme.titleMedium)),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(child: InteractiveViewer(child: Image.memory(file.bytes, fit: BoxFit.contain))),
            ],
          ),
        ),
      ),
    );
    return;
  }
  if (isStudentPdfMime(file.mimeType, fileName: file.fileName) && canViewFileInBrowser) {
    viewFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType);
    return;
  }
  downloadFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType);
}

/// Student passport photo and birth certificate on the Student tab.
class StudentAdmissionStudentDocsPanel extends StatefulWidget {
  const StudentAdmissionStudentDocsPanel({
    super.key,
    required this.files,
    required this.onChanged,
    this.passportError,
    this.birthCertError,
  });

  final Map<String, PickedAdmissionFile?> files;
  final VoidCallback onChanged;
  final String? passportError;
  final String? birthCertError;

  @override
  State<StudentAdmissionStudentDocsPanel> createState() => _StudentAdmissionStudentDocsPanelState();
}

class _StudentAdmissionStudentDocsPanelState extends State<StudentAdmissionStudentDocsPanel> {
  PickedAdmissionFile? get _passport => widget.files['PASSPORT_PHOTO'];

  Future<void> _pickPassport() async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: true);
    if (picked == null) return;
    if (picked.bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoSizeLimit)),
        );
      }
      return;
    }
    widget.files['PASSPORT_PHOTO'] = picked;
    widget.onChanged();
    setState(() {});
  }

  Future<void> _pickBirthCert() async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sadBirthCertificateSizeLimit)),
        );
      }
      return;
    }
    widget.files['BIRTH_CERTIFICATE'] = picked;
    widget.onChanged();
    setState(() {});
  }

  Future<void> _pickClinicCard() async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sdocFileSizeLimit)),
        );
      }
      return;
    }
    widget.files['CLINIC_CARD'] = picked;
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final passport = _passport;
    final birthCert = widget.files['BIRTH_CERTIFICATE'];
    final clinicCard = widget.files['CLINIC_CARD'];
    return ErpSectionCard(
      title: context.l10n.sadStudentDocumentsTitle,
      subtitle: context.l10n.sadStudentDocumentsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.sadPassportSizePhotoRequired, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Container(
                width: 96,
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                clipBehavior: Clip.antiAlias,
                child: passport != null
                    ? Image.memory(passport.bytes, fit: BoxFit.cover)
                    : Icon(Icons.person_outline, size: 40, color: Theme.of(context).colorScheme.outline),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.sadJpegPng2mb, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _pickPassport,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(passport == null ? context.l10n.sadUploadPassportPhoto : context.l10n.hrdReplacePhoto),
                    ),
                    if (passport != null)
                      TextButton.icon(
                        onPressed: () => viewLocalAdmissionFile(context, passport),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: Text(context.l10n.hrePreview),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.passportError != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.passportError!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AdmissionFileField(
            label: context.l10n.sadBirthCertificateRequired,
            hint: context.l10n.sadBirthCertificateHint,
            fileName: birthCert?.fileName,
            errorText: widget.birthCertError,
            onPick: _pickBirthCert,
            onClear: () {
              widget.files['BIRTH_CERTIFICATE'] = null;
              widget.onChanged();
              setState(() {});
            },
            onView: birthCert == null ? null : () => viewLocalAdmissionFile(context, birthCert),
            onDownload: birthCert == null
                ? null
                : () => downloadFile(bytes: birthCert.bytes, filename: birthCert.fileName, mimeType: birthCert.mimeType),
          ),
          const SizedBox(height: AppSpacing.lg),
          AdmissionFileField(
            label: context.l10n.sadClinicCardOptional,
            hint: context.l10n.sadClinicCardHint,
            fileName: clinicCard?.fileName,
            onPick: _pickClinicCard,
            onClear: () {
              widget.files['CLINIC_CARD'] = null;
              widget.onChanged();
              setState(() {});
            },
            onView: clinicCard == null ? null : () => viewLocalAdmissionFile(context, clinicCard),
            onDownload: clinicCard == null
                ? null
                : () => downloadFile(bytes: clinicCard.bytes, filename: clinicCard.fileName, mimeType: clinicCard.mimeType),
          ),
        ],
      ),
    );
  }
}

/// Passport photo on the Student tab during admission.
class StudentAdmissionPassportPanel extends StatefulWidget {
  const StudentAdmissionPassportPanel({
    super.key,
    required this.files,
    required this.onChanged,
    this.errorText,
  });

  final Map<String, PickedAdmissionFile?> files;
  final VoidCallback onChanged;
  final String? errorText;

  @override
  State<StudentAdmissionPassportPanel> createState() => _StudentAdmissionPassportPanelState();
}

class _StudentAdmissionPassportPanelState extends State<StudentAdmissionPassportPanel> {
  PickedAdmissionFile? get _passport => widget.files['PASSPORT_PHOTO'];

  Future<void> _pickPassport() async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: true);
    if (picked == null) return;
    if (picked.bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoSizeLimit)),
        );
      }
      return;
    }
    widget.files['PASSPORT_PHOTO'] = picked;
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final passport = _passport;
    return ErpSectionCard(
      title: context.l10n.hrdPassportPhoto,
      subtitle: context.l10n.sadPassportPhotoSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 96,
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                clipBehavior: Clip.antiAlias,
                child: passport != null
                    ? Image.memory(passport.bytes, fit: BoxFit.cover)
                    : Icon(Icons.person_outline, size: 40, color: Theme.of(context).colorScheme.outline),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.sadJpegPng2mb, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: _pickPassport,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(passport == null ? context.l10n.hrdUploadPhoto : context.l10n.hrdReplacePhoto),
                    ),
                    if (passport != null)
                      TextButton.icon(
                        onPressed: () => viewLocalAdmissionFile(context, passport),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: Text(context.l10n.hrePreview),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.errorText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

/// Parent/guardian passport uploads on the Parents tab.
class StudentAdmissionParentIdPanel extends StatefulWidget {
  const StudentAdmissionParentIdPanel({
    super.key,
    required this.files,
    required this.onChanged,
    this.requireFatherPassport = false,
    this.requireMotherPassport = false,
    this.requireGuardianPassport = false,
    this.fatherPassportError,
    this.motherPassportError,
    this.guardianPassportError,
  });

  final Map<String, PickedAdmissionFile?> files;
  final VoidCallback onChanged;
  final bool requireFatherPassport;
  final bool requireMotherPassport;
  final bool requireGuardianPassport;
  final String? fatherPassportError;
  final String? motherPassportError;
  final String? guardianPassportError;

  @override
  State<StudentAdmissionParentIdPanel> createState() => _StudentAdmissionParentIdPanelState();
}

class _StudentAdmissionParentIdPanelState extends State<StudentAdmissionParentIdPanel> {
  Future<void> _pick(String type) async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sdocFileSizeLimit)),
        );
      }
      return;
    }
    widget.files[type] = picked;
    widget.onChanged();
    setState(() {});
  }

  Widget _passportField({
    required String type,
    required String label,
    required bool required,
    String? hint,
    String? errorText,
  }) {
    final file = widget.files[type];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: AdmissionFileField(
        label: required ? '$label *' : label,
        hint: hint,
        fileName: file?.fileName,
        errorText: errorText,
        onPick: () => _pick(type),
        onClear: () {
          widget.files[type] = null;
          widget.onChanged();
          setState(() {});
        },
        onView: file == null ? null : () => viewLocalAdmissionFile(context, file),
        onDownload: file == null
            ? null
            : () => downloadFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.sadParentGuardianPassportsTitle,
      subtitle: context.l10n.sadParentGuardianPassportsSubtitle,
      child: Column(
        children: [
          _passportField(
            type: 'FATHER_ID',
            label: context.l10n.sdocFatherPassportNida,
            required: widget.requireFatherPassport,
            hint: context.l10n.sadPassportNidaHint,
            errorText: widget.fatherPassportError,
          ),
          _passportField(
            type: 'MOTHER_ID',
            label: context.l10n.sdocMotherPassportNida,
            required: widget.requireMotherPassport,
            hint: context.l10n.sadPassportNidaHint,
            errorText: widget.motherPassportError,
          ),
          _passportField(
            type: 'GUARDIAN_ID',
            label: context.l10n.sdocGuardianPassportNida,
            required: widget.requireGuardianPassport,
            hint: context.l10n.sadPassportNidaHint,
            errorText: widget.guardianPassportError,
          ),
        ],
      ),
    );
  }
}

/// Transfer letter on the Academic tab.
class StudentAdmissionAcademicDocsPanel extends StatefulWidget {
  const StudentAdmissionAcademicDocsPanel({
    super.key,
    required this.files,
    required this.onChanged,
    required this.isTransfer,
    this.transferLetterError,
  });

  final Map<String, PickedAdmissionFile?> files;
  final VoidCallback onChanged;
  final bool isTransfer;
  final String? transferLetterError;

  @override
  State<StudentAdmissionAcademicDocsPanel> createState() => _StudentAdmissionAcademicDocsPanelState();
}

class _StudentAdmissionAcademicDocsPanelState extends State<StudentAdmissionAcademicDocsPanel> {
  Future<void> _pick(String type) async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sdocFileSizeLimit)),
        );
      }
      return;
    }
    widget.files[type] = picked;
    widget.onChanged();
    setState(() {});
  }

  Widget _docField({
    required String type,
    required String label,
    String? hint,
    String? errorText,
  }) {
    final file = widget.files[type];
    return AdmissionFileField(
      label: label,
      hint: hint,
      fileName: file?.fileName,
      errorText: errorText,
      onPick: () => _pick(type),
      onClear: () {
        widget.files[type] = null;
        widget.onChanged();
        setState(() {});
      },
      onView: file == null ? null : () => viewLocalAdmissionFile(context, file),
      onDownload: file == null
          ? null
          : () => downloadFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isTransfer) {
      return const SizedBox.shrink();
    }
    return ErpSectionCard(
      title: context.l10n.sadTransferDocumentsTitle,
      subtitle: context.l10n.sadTransferDocumentsSubtitle,
      child: _docField(
        type: 'TRANSFER_LETTER',
        label: context.l10n.sadTransferLetterRequired,
        hint: context.l10n.sadTransferLetterHint,
        errorText: widget.transferLetterError,
      ),
    );
  }
}

/// Medical report on the Health & transport tab.
class StudentAdmissionMedicalPanel extends StatefulWidget {
  const StudentAdmissionMedicalPanel({
    super.key,
    required this.files,
    required this.onChanged,
  });

  final Map<String, PickedAdmissionFile?> files;
  final VoidCallback onChanged;

  @override
  State<StudentAdmissionMedicalPanel> createState() => _StudentAdmissionMedicalPanelState();
}

class _StudentAdmissionMedicalPanelState extends State<StudentAdmissionMedicalPanel> {
  Future<void> _pick() async {
    final picked = await pickAdmissionFileWithBytes(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sdocFileSizeLimit)),
        );
      }
      return;
    }
    widget.files['MEDICAL_REPORT'] = picked;
    widget.onChanged();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final file = widget.files['MEDICAL_REPORT'];
    return ErpSectionCard(
      title: context.l10n.sdocMedicalReport,
      subtitle: context.l10n.sadMedicalReportSubtitle,
      child: AdmissionFileField(
        label: context.l10n.sdocMedicalReport,
        hint: context.l10n.sadPdfOrImage5mb,
        fileName: file?.fileName,
        onPick: _pick,
        onClear: () {
          widget.files['MEDICAL_REPORT'] = null;
          widget.onChanged();
          setState(() {});
        },
        onView: file == null ? null : () => viewLocalAdmissionFile(context, file),
        onDownload: file == null
            ? null
            : () => downloadFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType),
      ),
    );
  }
}
