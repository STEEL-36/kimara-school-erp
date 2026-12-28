import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/students/domain/student_document_utils.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class PickedAdmissionFile {
  const PickedAdmissionFile({
    required this.fileName,
    required this.bytes,
    required this.mimeType,
  });

  final String fileName;
  final Uint8List bytes;
  final String mimeType;
}

Future<void> uploadAdmissionDocuments({
  required Future<Map<String, dynamic>> Function(Map<String, dynamic> body) upload,
  required String studentId,
  required Map<String, PickedAdmissionFile?> files,
}) async {
  for (final entry in files.entries) {
    final file = entry.value;
    if (file == null) continue;
    await upload({
      'studentId': studentId,
      'documentType': entry.key,
      'fileName': file.fileName,
      'mimeType': file.mimeType,
      'fileContent': base64Encode(file.bytes),
    });
  }
}

/// Document / photo picker row for admission forms.
class AdmissionFileField extends StatelessWidget {
  const AdmissionFileField({
    super.key,
    required this.label,
    required this.fileName,
    required this.onPick,
    required this.onClear,
    this.hint,
    this.imageOnly = false,
    this.errorText,
    this.onView,
    this.onDownload,
  });

  final String label;
  final String? fileName;
  final String? hint;
  final bool imageOnly;
  final String? errorText;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(hint!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: Icon(imageOnly ? Icons.photo_camera_outlined : Icons.upload_file_outlined, size: 18),
          label: Text(fileName == null ? context.l10n.hrdChooseFile : context.l10n.sdocReplace),
        ),
        if (fileName != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(imageOnly ? Icons.image_outlined : Icons.insert_drive_file_outlined, color: scheme.primary),
            title: Text(fileName!, overflow: TextOverflow.ellipsis),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onView != null)
                  IconButton(tooltip: context.l10n.hrdView, onPressed: onView, icon: const Icon(Icons.visibility_outlined, size: 18)),
                if (onDownload != null)
                  IconButton(tooltip: context.l10n.hrdDownload, onPressed: onDownload, icon: const Icon(Icons.download_outlined, size: 18)),
                IconButton(tooltip: context.l10n.hreRemove, onPressed: onClear, icon: const Icon(Icons.close, size: 18)),
              ],
            ),
          ),
        ],
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }
}

Future<String?> pickAdmissionFile({required bool imageOnly}) async {
  final picked = await pickAdmissionFileWithBytes(imageOnly: imageOnly);
  return picked?.fileName;
}

Future<PickedAdmissionFile?> pickAdmissionFileWithBytes({required bool imageOnly}) async {
  final result = await FilePicker.platform.pickFiles(
    type: imageOnly ? FileType.image : FileType.custom,
    allowedExtensions: imageOnly ? null : ['pdf', 'jpg', 'jpeg', 'png'],
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  final file = result.files.single;
  final bytes = file.bytes;
  if (bytes == null) return null;
  return PickedAdmissionFile(
    fileName: file.name,
    bytes: bytes,
    mimeType: mimeForStudentFileName(file.name),
  );
}
