import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/domain/hr_document_utils.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class PickedHrFile {
  const PickedHrFile({
    required this.fileName,
    required this.bytes,
    required this.mimeType,
  });

  final String fileName;
  final Uint8List bytes;
  final String mimeType;
}

class PendingHrCertificate {
  const PendingHrCertificate({
    required this.title,
    required this.certType,
    required this.file,
  });

  final String title;
  final String certType;
  final PickedHrFile file;
}

Future<void> uploadHrEnrollmentDocuments({
  required HrRepository repo,
  required String employeeId,
  PickedHrFile? passportPhoto,
  PickedHrFile? employmentContract,
  List<PendingHrCertificate> certificates = const [],
}) async {
  if (passportPhoto != null) {
    await repo.uploadDocument({
      'employeeId': employeeId,
      'documentType': 'PASSPORT_PHOTO',
      'fileName': passportPhoto.fileName,
      'mimeType': passportPhoto.mimeType,
      'fileContent': base64Encode(passportPhoto.bytes),
    });
  }
  if (employmentContract != null) {
    await repo.uploadDocument({
      'employeeId': employeeId,
      'documentType': 'EMPLOYMENT_CONTRACT',
      'fileName': employmentContract.fileName,
      'mimeType': employmentContract.mimeType,
      'fileContent': base64Encode(employmentContract.bytes),
    });
  }
  for (final cert in certificates) {
    await repo.uploadDocument({
      'employeeId': employeeId,
      'documentType': 'ACADEMIC_CERTIFICATE',
      'fileName': '${cert.title} (${cert.certType})',
      'mimeType': cert.file.mimeType,
      'fileContent': base64Encode(cert.file.bytes),
    });
  }
}

Future<PickedHrFile?> pickHrFile({required bool imageOnly}) async {
  final result = await FilePicker.platform.pickFiles(
    type: imageOnly ? FileType.image : FileType.custom,
    allowedExtensions: imageOnly ? null : const ['pdf', 'jpg', 'jpeg', 'png'],
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  final file = result.files.single;
  final bytes = file.bytes;
  if (bytes == null) return null;
  return PickedHrFile(
    fileName: file.name,
    bytes: bytes,
    mimeType: mimeForHrFileName(file.name),
  );
}

Future<void> viewLocalHrFile(BuildContext context, PickedHrFile file) async {
  if (_isHrImage(file)) {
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
              Expanded(
                child: InteractiveViewer(
                  child: Image.memory(file.bytes, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return;
  }
  if (isPdfMime(file.mimeType, fileName: file.fileName) && canViewFileInBrowser) {
    viewFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType);
    return;
  }
  downloadFile(bytes: file.bytes, filename: file.fileName, mimeType: file.mimeType);
}

bool _isHrImage(PickedHrFile file) =>
    file.mimeType.startsWith('image/') || RegExp(r'\.(jpe?g|png)$', caseSensitive: false).hasMatch(file.fileName);

String mimeForHrFileName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}

/// Passport photo picked during new employee enrollment (Basic tab).
class HrEnrollmentPassportPanel extends StatefulWidget {
  const HrEnrollmentPassportPanel({
    super.key,
    required this.passportPhoto,
    required this.onPassportChanged,
    required this.onChanged,
  });

  final PickedHrFile? passportPhoto;
  final ValueChanged<PickedHrFile?> onPassportChanged;
  final VoidCallback onChanged;

  @override
  State<HrEnrollmentPassportPanel> createState() => _HrEnrollmentPassportPanelState();
}

class _HrEnrollmentPassportPanelState extends State<HrEnrollmentPassportPanel> {
  Future<void> _pickPassport() async {
    final picked = await pickHrFile(imageOnly: true);
    if (picked == null) return;
    if (picked.bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoSizeLimit)),
        );
      }
      return;
    }
    widget.onPassportChanged(picked);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final passport = widget.passportPhoto;
    return ErpSectionCard(
      title: context.l10n.hrdPassportPhoto,
      subtitle: context.l10n.hrePassportSubtitle,
      child: Row(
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
                Text(
                  context.l10n.hrePassportGuidance,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (passport != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(passport.fileName, style: Theme.of(context).textTheme.bodySmall),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickPassport,
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(passport == null ? context.l10n.hrdUploadPhoto : context.l10n.hrdReplacePhoto),
                    ),
                    if (passport != null) ...[
                      TextButton.icon(
                        onPressed: () => viewLocalHrFile(context, passport),
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: Text(context.l10n.hrePreview),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          widget.onPassportChanged(null);
                          widget.onChanged();
                        },
                        icon: const Icon(Icons.close, size: 18),
                        label: Text(context.l10n.hreRemove),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Academic certificates picked during enrollment (Academic tab).
class HrEnrollmentCertificatesPanel extends StatefulWidget {
  const HrEnrollmentCertificatesPanel({
    super.key,
    required this.certificates,
    required this.onChanged,
  });

  final List<PendingHrCertificate> certificates;
  final VoidCallback onChanged;

  @override
  State<HrEnrollmentCertificatesPanel> createState() => _HrEnrollmentCertificatesPanelState();
}

class _HrEnrollmentCertificatesPanelState extends State<HrEnrollmentCertificatesPanel> {
  Future<void> _addCertificate() async {
    final titleCtrl = TextEditingController();
    var certType = 'DEGREE';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.hreAddAcademicCertificate),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: context.l10n.hrdCertificateTitle,
                  hintText: context.l10n.hrdCertificateTitleHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: certType,
                decoration: InputDecoration(
                  labelText: context.l10n.hrdCertificateType,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'DEGREE', child: Text(context.l10n.hrdCertTypeDegree)),
                  DropdownMenuItem(value: 'DIPLOMA', child: Text(context.l10n.hrdCertTypeDiploma)),
                  DropdownMenuItem(value: 'MASTERS', child: Text(context.l10n.hrdCertTypeMasters)),
                  DropdownMenuItem(value: 'PGDE', child: Text(context.l10n.hrdCertTypePgde)),
                  DropdownMenuItem(value: 'PROFESSIONAL', child: Text(context.l10n.hrdCertTypeProfessional)),
                  DropdownMenuItem(value: 'OTHER', child: Text(context.l10n.hrdCertTypeOther)),
                ],
                onChanged: (v) => certType = v ?? certType,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.hrdChooseFile)),
        ],
      ),
    );
    if (ok != true) {
      titleCtrl.dispose();
      return;
    }

    final title = titleCtrl.text.trim();
    titleCtrl.dispose();

    final picked = await pickHrFile(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdCertificateSizeLimit)),
        );
      }
      return;
    }

    widget.certificates.add(
      PendingHrCertificate(
        title: title.isEmpty ? picked.fileName : title,
        certType: certType,
        file: picked,
      ),
    );
    widget.onChanged();
  }

  void _removeCertificate(int index) {
    widget.certificates.removeAt(index);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return ErpSectionCard(
      title: context.l10n.hrdAcademicCertificates,
      subtitle: context.l10n.hreCertificatesSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _addCertificate,
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: Text(context.l10n.hrdAddCertificate),
            ),
          ),
          if (widget.certificates.isEmpty)
            Text(
              context.l10n.hreNoCertificatesAddedYet,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            )
          else
            ...widget.certificates.asMap().entries.map(
              (entry) {
                final cert = entry.value;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.school_outlined),
                  title: Text('${cert.title} (${cert.certType})'),
                  subtitle: Text(cert.file.fileName, overflow: TextOverflow.ellipsis),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: context.l10n.hrePreview,
                        icon: const Icon(Icons.visibility_outlined),
                        onPressed: () => viewLocalHrFile(context, cert.file),
                      ),
                      IconButton(
                        tooltip: context.l10n.hreRemove,
                        icon: const Icon(Icons.close),
                        onPressed: () => _removeCertificate(entry.key),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Employment contract picked during enrollment (Employment tab).
class HrEnrollmentContractPanel extends StatefulWidget {
  const HrEnrollmentContractPanel({
    super.key,
    required this.contract,
    required this.onContractChanged,
    required this.onChanged,
  });

  final PickedHrFile? contract;
  final ValueChanged<PickedHrFile?> onContractChanged;
  final VoidCallback onChanged;

  @override
  State<HrEnrollmentContractPanel> createState() => _HrEnrollmentContractPanelState();
}

class _HrEnrollmentContractPanelState extends State<HrEnrollmentContractPanel> {
  Future<void> _pickContract() async {
    final picked = await pickHrFile(imageOnly: false);
    if (picked == null) return;
    if (picked.bytes.length > 10 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdContractSizeLimit)),
        );
      }
      return;
    }
    widget.onContractChanged(picked);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final contract = widget.contract;
    return ErpSectionCard(
      title: context.l10n.hrdEmploymentContract,
      subtitle: context.l10n.hreContractSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.hreContractGuidance,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (contract != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(contract.fileName, overflow: TextOverflow.ellipsis),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: _pickContract,
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: Text(contract == null ? context.l10n.hrdUploadContract : context.l10n.hrdReplaceContract),
              ),
              if (contract != null) ...[
                TextButton.icon(
                  onPressed: () => viewLocalHrFile(context, contract),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(context.l10n.hrePreview),
                ),
                TextButton.icon(
                  onPressed: () {
                    widget.onContractChanged(null);
                    widget.onChanged();
                  },
                  icon: const Icon(Icons.close, size: 18),
                  label: Text(context.l10n.hreRemove),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
