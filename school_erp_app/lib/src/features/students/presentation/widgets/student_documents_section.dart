import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_document_utils.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/utils/file_view.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentDocumentsSection extends ConsumerStatefulWidget {
  const StudentDocumentsSection({
    super.key,
    required this.studentId,
    this.canEdit = true,
    this.documents,
    this.onChanged,
  });

  final String studentId;
  final bool canEdit;
  final List<Map<String, dynamic>>? documents;
  final VoidCallback? onChanged;

  @override
  ConsumerState<StudentDocumentsSection> createState() => _StudentDocumentsSectionState();
}

class _StudentDocumentsSectionState extends ConsumerState<StudentDocumentsSection> {
  List<Map<String, dynamic>> _documents = [];
  bool _uploading = false;
  String? _viewingDocumentId;

  @override
  void initState() {
    super.initState();
    _documents = widget.documents ?? [];
  }

  @override
  void didUpdateWidget(StudentDocumentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.documents != null && widget.documents != oldWidget.documents) {
      _documents = widget.documents!;
    }
  }

  Map<String, dynamic>? _docByType(String type) {
    for (final d in _documents) {
      if (d['documentType'] == type) return d;
    }
    return null;
  }

  Map<String, dynamic>? get _passportDoc => _docByType('PASSPORT_PHOTO');

  Future<void> _refreshDocuments() async {
    final detail = await ref.read(studentRepositoryProvider).getStudent(
          id: widget.studentId,
          roleHeader: ref.read(authSessionProvider)?.primaryRoleCode ?? '',
        );
    if (!mounted) return;
    setState(() {
      _documents = detail.documents;
    });
    _invalidatePassportPhoto();
    widget.onChanged?.call();
    ref.invalidate(studentDetailProvider(widget.studentId));
    ref.invalidate(studentsProvider);
  }

  void _invalidatePassportPhoto() {
    final docId = _passportDoc?['id']?.toString();
    if (docId != null && docId.isNotEmpty) {
      ref.invalidate(studentDocumentBytesProvider(docId));
    }
  }

  Future<void> _uploadPassportPhoto() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) return;
    if (bytes.length > 2 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrdPassportPhotoSizeLimit)),
        );
      }
      return;
    }
    await _upload(
      documentType: 'PASSPORT_PHOTO',
      fileName: file.name,
      mimeType: mimeForStudentFileName(file.name),
      bytes: bytes,
      existingId: _passportDoc?['id']?.toString(),
    );
  }

  Future<void> _uploadDocument(String documentType, String label) async {
    final l10n = context.l10n;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null) return;
    if (bytes.length > 5 * 1024 * 1024) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sdocFileSizeLimit)),
        );
      }
      return;
    }
    await _upload(
      documentType: documentType,
      fileName: file.name,
      mimeType: mimeForStudentFileName(file.name),
      bytes: bytes,
      existingId: _docByType(documentType)?['id']?.toString(),
      successMessage: l10n.sdocLabelUploaded(label),
    );
  }

  Future<void> _upload({
    required String documentType,
    required String fileName,
    required String mimeType,
    required Uint8List bytes,
    String? existingId,
    String? successMessage,
  }) async {
    setState(() => _uploading = true);
    try {
      await ref.read(studentRepositoryProvider).uploadDocument({
        if (existingId != null) 'id': existingId,
        'studentId': widget.studentId,
        'documentType': documentType,
        'fileName': fileName,
        'mimeType': mimeType,
        'fileContent': base64Encode(bytes),
      });
      await _refreshDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage ?? context.l10n.sdocDocumentUploaded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _download(Map<String, dynamic> doc) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final full = await ref.read(studentRepositoryProvider).getDocument(doc['id']?.toString() ?? '');
      final content = full['fileContent'] as String?;
      if (content == null || content.isEmpty) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.hrdNoFileAttached)));
        }
        return;
      }
      downloadFile(
        bytes: base64Decode(content),
        filename: full['fileName']?.toString() ?? l10n.hrecDocument,
        mimeType: full['mimeType']?.toString(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    }
  }

  Future<void> _view(Map<String, dynamic> doc) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final docId = doc['id']?.toString() ?? '';
    if (docId.isEmpty) return;
    setState(() => _viewingDocumentId = docId);
    try {
      final full = await ref.read(studentRepositoryProvider).getDocument(docId);
      final content = full['fileContent'] as String?;
      if (content == null || content.isEmpty) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.hrdNoFileAttached)));
        }
        return;
      }
      final bytes = base64Decode(content);
      final fileName = full['fileName']?.toString() ?? l10n.hrecDocument;
      final mime = full['mimeType']?.toString();
      if (isStudentImageMime(mime, fileName: fileName)) {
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
                        IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: InteractiveViewer(child: Image.memory(Uint8List.fromList(bytes), fit: BoxFit.contain))),
                ],
              ),
            ),
          ),
        );
        return;
      }
      if (isStudentPdfMime(mime, fileName: fileName) && canViewFileInBrowser) {
        viewFile(bytes: bytes, filename: fileName, mimeType: mime ?? 'application/pdf');
        return;
      }
      downloadFile(bytes: bytes, filename: fileName, mimeType: mime);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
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
    final async = ref.watch(studentDocumentBytesProvider(docId));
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
    return ErpSectionCard(
      title: context.l10n.sdocDocumentsTitle,
      subtitle: context.l10n.sdocDocumentsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                      context.l10n.sdocPassportShownAfterUpload,
                      style: Theme.of(context).textTheme.bodySmall,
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
          const SizedBox(height: AppSpacing.lg),
          Text(context.l10n.sdocAdmissionDocuments, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          ...[
            ('BIRTH_CERTIFICATE', context.l10n.sdocBirthCertificate),
            ('CLINIC_CARD', context.l10n.sdocClinicCard),
            ('TRANSFER_LETTER', context.l10n.sdocTransferLetter),
            ('MEDICAL_REPORT', context.l10n.sdocMedicalReport),
            ('FATHER_ID', context.l10n.sdocFatherPassportNida),
            ('MOTHER_ID', context.l10n.sdocMotherPassportNida),
            ('GUARDIAN_ID', context.l10n.sdocGuardianPassportNida),
          ].map((entry) {
            final existing = _docByType(entry.$1);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(entry.$2),
                      subtitle: Text(existing?['fileName']?.toString() ?? context.l10n.sdocNotUploaded),
                      onTap: existing == null || _viewingDocumentId == existing['id']?.toString()
                          ? null
                          : () => _view(existing),
                    ),
                  ),
                  if (existing != null) ...[
                    IconButton(
                      tooltip: context.l10n.hrdView,
                      onPressed: _viewingDocumentId == existing['id']?.toString() ? null : () => _view(existing),
                      icon: const Icon(Icons.visibility_outlined),
                    ),
                    IconButton(
                      tooltip: context.l10n.hrdDownload,
                      onPressed: () => _download(existing),
                      icon: const Icon(Icons.download_outlined),
                    ),
                  ],
                  if (widget.canEdit)
                    TextButton(
                      onPressed: _uploading ? null : () => _uploadDocument(entry.$1, entry.$2),
                      child: Text(existing == null ? context.l10n.sdocUpload : context.l10n.sdocReplace),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
