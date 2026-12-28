import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/domain/hr_document_utils.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

enum HrDocumentsSection { all, passport, certificates, contract }

/// Passport photo, academic certificates, and employment contract uploads for HR employee records.
class HrEmployeeDocumentsSection extends ConsumerStatefulWidget {
  const HrEmployeeDocumentsSection({
    super.key,
    required this.employeeId,
    this.canEdit = true,
    this.documents,
    this.onChanged,
    this.section = HrDocumentsSection.all,
  });

  final String employeeId;
  final bool canEdit;
  final List<Map<String, dynamic>>? documents;
  final VoidCallback? onChanged;
  final HrDocumentsSection section;

  @override
  ConsumerState<HrEmployeeDocumentsSection> createState() => _HrEmployeeDocumentsSectionState();
}

class _HrEmployeeDocumentsSectionState extends ConsumerState<HrEmployeeDocumentsSection> {
  List<Map<String, dynamic>> _documents = [];
  bool _uploading = false;
  String? _viewingDocumentId;

  @override
  void initState() {
    super.initState();
    _documents = widget.documents ?? [];
  }

  @override
  void didUpdateWidget(HrEmployeeDocumentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.documents != null && widget.documents != oldWidget.documents) {
      _documents = widget.documents!;
    }
  }

  Map<String, dynamic>? get _passportDoc {
    for (final d in _documents) {
      if (d['documentType'] == 'PASSPORT_PHOTO') return d;
    }
    return null;
  }

  List<Map<String, dynamic>> get _certificates => _documents
      .where((d) => d['documentType'] == 'ACADEMIC_CERTIFICATE')
      .toList();

  Map<String, dynamic>? get _contractDoc {
    for (final d in _documents) {
      if (d['documentType'] == 'EMPLOYMENT_CONTRACT') return d;
    }
    return null;
  }

  bool get _showPassport =>
      widget.section == HrDocumentsSection.all || widget.section == HrDocumentsSection.passport;

  bool get _showCertificates =>
      widget.section == HrDocumentsSection.all || widget.section == HrDocumentsSection.certificates;

  bool get _showContract =>
      widget.section == HrDocumentsSection.all || widget.section == HrDocumentsSection.contract;

  Future<void> _refreshDocuments() async {
    final employee = await ref.read(hrRepositoryProvider).getEmployee(widget.employeeId);
    if (!mounted) return;
    setState(() {
      _documents = (employee['documents'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    });
    _invalidatePassportPhoto();
    widget.onChanged?.call();
    ref.invalidate(hrEmployeeProvider(widget.employeeId));
    ref.invalidate(hrEmployeesProvider);
  }

  void _invalidatePassportPhoto() {
    final docId = _passportDoc?['id']?.toString();
    if (docId != null && docId.isNotEmpty) {
      ref.invalidate(hrDocumentBytesProvider(docId));
    }
  }

  Future<void> _uploadPassportPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdCouldNotReadImage)),
        );
      }
      return;
    }
    if (bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoSizeLimit)),
        );
      }
      return;
    }

    setState(() => _uploading = true);
    try {
      final existing = _passportDoc;
      await ref.read(hrRepositoryProvider).uploadDocument({
        if (existing != null) 'id': existing['id'],
        'employeeId': widget.employeeId,
        'documentType': 'PASSPORT_PHOTO',
        'fileName': file.name,
        'mimeType': _mimeForName(file.name),
        'fileContent': base64Encode(bytes),
      });
      await _refreshDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoUploaded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _uploadCertificate() async {
    final titleCtrl = TextEditingController();
    final certType = ValueNotifier<String>('DEGREE');
    final picked = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.hrdUploadAcademicCertificate),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              ValueListenableBuilder(
                valueListenable: certType,
                builder: (ctx, value, _) => DropdownButtonFormField<String>(
                  initialValue: value,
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
                  onChanged: (v) => certType.value = v ?? value,
                ),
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
    if (picked != true) {
      titleCtrl.dispose();
      certType.dispose();
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      titleCtrl.dispose();
      certType.dispose();
      return;
    }

    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      titleCtrl.dispose();
      certType.dispose();
      return;
    }
    if (bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdCertificateSizeLimit)),
        );
      }
      titleCtrl.dispose();
      certType.dispose();
      return;
    }

    final title = titleCtrl.text.trim().isEmpty ? file.name : titleCtrl.text.trim();
    setState(() => _uploading = true);
    try {
      await ref.read(hrRepositoryProvider).uploadDocument({
        'employeeId': widget.employeeId,
        'documentType': 'ACADEMIC_CERTIFICATE',
        'fileName': '$title (${certType.value})',
        'mimeType': _mimeForName(file.name),
        'fileContent': base64Encode(bytes),
      });
      await _refreshDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdCertificateUploaded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
    titleCtrl.dispose();
    certType.dispose();
  }

  Future<void> _uploadContract() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdCouldNotReadFile)),
        );
      }
      return;
    }
    if (bytes.length > 10 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdContractSizeLimit)),
        );
      }
      return;
    }

    setState(() => _uploading = true);
    try {
      final existing = _contractDoc;
      await ref.read(hrRepositoryProvider).uploadDocument({
        if (existing != null) 'id': existing['id'],
        'employeeId': widget.employeeId,
        'documentType': 'EMPLOYMENT_CONTRACT',
        'fileName': file.name,
        'mimeType': _mimeForName(file.name),
        'fileContent': base64Encode(bytes),
      });
      await _refreshDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdContractUploaded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<Map<String, dynamic>?> _loadDocument(String documentId) async {
    if (documentId.isEmpty) return null;
    return ref.read(hrRepositoryProvider).getDocument(documentId);
  }

  Future<void> _download(Map<String, dynamic> doc) async {
    try {
      final full = await _loadDocument(doc['id']?.toString() ?? '');
      final content = full?['fileContent'] as String?;
      if (content == null || content.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.hrdNoFileAttached)),
          );
        }
        return;
      }
      downloadFile(
        bytes: base64Decode(content),
        filename: full!['fileName']?.toString() ?? 'document',
        mimeType: full['mimeType']?.toString(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    }
  }

  Future<void> _view(Map<String, dynamic> doc) async {
    final docId = doc['id']?.toString() ?? '';
    if (docId.isEmpty) return;
    setState(() => _viewingDocumentId = docId);
    try {
      final full = await _loadDocument(docId);
      final content = full?['fileContent'] as String?;
      if (content == null || content.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.hrdNoFileAttached)),
          );
        }
        return;
      }
      final bytes = base64Decode(content);
      final fileName = full!['fileName']?.toString() ?? 'document';
      final mime = full['mimeType']?.toString();

      if (isImageMime(mime, fileName: fileName)) {
        if (!mounted) return;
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
                        Expanded(child: Text(fileName, style: Theme.of(ctx).textTheme.titleMedium)),
                        IconButton(
                          tooltip: context.l10n.hrdDownload,
                          onPressed: () => downloadFile(bytes: bytes, filename: fileName, mimeType: mime),
                          icon: const Icon(Icons.download_outlined),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: InteractiveViewer(
                      child: Image.memory(Uint8List.fromList(bytes), fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return;
      }

      if (isPdfMime(mime, fileName: fileName) && canViewFileInBrowser) {
        viewFile(bytes: bytes, filename: fileName, mimeType: mime ?? 'application/pdf');
        return;
      }

      downloadFile(bytes: bytes, filename: fileName, mimeType: mime);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _viewingDocumentId = null);
    }
  }

  Widget _passportPreview() {
    final docId = _passportDoc?['id']?.toString();
    if (docId == null || docId.isEmpty) {
      return Icon(Icons.person_outline, size: 40, color: Theme.of(context).colorScheme.outline);
    }

    final async = ref.watch(hrDocumentBytesProvider(docId));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => Icon(Icons.person_outline, size: 40, color: Theme.of(context).colorScheme.outline),
      data: (bytes) {
        if (bytes == null || bytes.isEmpty) {
          return Icon(Icons.person_outline, size: 40, color: Theme.of(context).colorScheme.outline);
        }
        return Image.memory(bytes, fit: BoxFit.cover);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.section) {
      HrDocumentsSection.passport => context.l10n.hrdPassportPhoto,
      HrDocumentsSection.certificates => context.l10n.hrdAcademicCertificates,
      HrDocumentsSection.contract => context.l10n.hrdEmploymentContract,
      HrDocumentsSection.all => context.l10n.hrdPhotosDocuments,
    };
    final subtitle = switch (widget.section) {
      HrDocumentsSection.passport => context.l10n.hrdPassportPhotoSubtitle,
      HrDocumentsSection.certificates => context.l10n.hrdAcademicCertificatesSubtitle,
      HrDocumentsSection.contract => context.l10n.hrdEmploymentContractSubtitle,
      HrDocumentsSection.all => context.l10n.hrdPhotosDocumentsSubtitle,
    };

    return ErpSectionCard(
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_showPassport) ...[
            Text(context.l10n.hrdPassportSizePhoto, style: Theme.of(context).textTheme.titleSmall),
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
                  child: _passportPreview(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.hrdPassportGuidance,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (_passportDoc != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _passportDoc!['fileName']?.toString() ?? context.l10n.hrdUploaded,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      if (widget.canEdit) ...[
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: _uploading ? null : _uploadPassportPhoto,
                          icon: const Icon(Icons.photo_camera_outlined, size: 18),
                          label: Text(_passportDoc == null ? context.l10n.hrdUploadPhoto : context.l10n.hrdReplacePhoto),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (_showPassport && (_showCertificates || _showContract)) const SizedBox(height: AppSpacing.lg),
          if (_showCertificates) ...[
            Row(
              children: [
                Expanded(
                  child: Text(context.l10n.hrdAcademicCertificates, style: Theme.of(context).textTheme.titleSmall),
                ),
                if (widget.canEdit)
                  TextButton.icon(
                    onPressed: _uploading ? null : _uploadCertificate,
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: Text(context.l10n.hrdAddCertificate),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_certificates.isEmpty)
              Text(
                context.l10n.hrdNoCertificatesYet,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              )
            else
              ..._certificates.map(
                (c) {
                  final docId = c['id']?.toString() ?? '';
                  final viewing = _viewingDocumentId == docId;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.school_outlined),
                    title: Text(c['fileName']?.toString() ?? context.l10n.hrdCertificate),
                    subtitle: Text(c['uploadedAt']?.toString().split('T').first ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: context.l10n.hrdView,
                          onPressed: viewing ? null : () => _view(c),
                          icon: viewing
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.visibility_outlined),
                        ),
                        IconButton(
                          tooltip: context.l10n.hrdDownload,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: () => _download(c),
                        ),
                      ],
                    ),
                    onTap: viewing ? null : () => _view(c),
                  );
                },
              ),
          ],
          if (_showCertificates && _showContract) const SizedBox(height: AppSpacing.lg),
          if (_showContract) ...[
            Row(
              children: [
                Expanded(
                  child: Text(context.l10n.hrdEmploymentContract, style: Theme.of(context).textTheme.titleSmall),
                ),
                if (widget.canEdit)
                  TextButton.icon(
                    onPressed: _uploading ? null : _uploadContract,
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: Text(_contractDoc == null ? context.l10n.hrdUploadContract : context.l10n.hrdReplaceContract),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_contractDoc == null)
              Text(
                context.l10n.hrdNoContractYet,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              )
            else
              Builder(
                builder: (context) {
                  final c = _contractDoc!;
                  final docId = c['id']?.toString() ?? '';
                  final viewing = _viewingDocumentId == docId;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.description_outlined),
                    title: Text(c['fileName']?.toString() ?? context.l10n.hrdEmploymentContract),
                    subtitle: Text(c['uploadedAt']?.toString().split('T').first ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: context.l10n.hrdView,
                          onPressed: viewing ? null : () => _view(c),
                          icon: viewing
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.visibility_outlined),
                        ),
                        IconButton(
                          tooltip: context.l10n.hrdDownload,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: () => _download(c),
                        ),
                      ],
                    ),
                    onTap: viewing ? null : () => _view(c),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

String _mimeForName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}
