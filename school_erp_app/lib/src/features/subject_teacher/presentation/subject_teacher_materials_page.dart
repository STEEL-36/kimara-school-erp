import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/subject_teacher/data/subject_teacher_repository.dart';
import 'package:school_erp_app/src/features/subject_teacher/domain/subject_teacher_models.dart';
import 'package:school_erp_app/src/features/subject_teacher/providers/subject_teacher_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectTeacherMaterialsPage extends ConsumerWidget {
  const SubjectTeacherMaterialsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(subjectTeacherMaterialsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectTeacherLearningMaterials,
      subtitle: context.l10n.subjectTeacherLearningMaterialsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _uploadMaterial(context, ref),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(context.l10n.upload),
        ),
      ],
      child: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectTeacherNoMaterials,
              message: context.l10n.subjectTeacherNoMaterialsMessage,
              icon: Icons.folder_outlined,
              action: FilledButton.icon(
                onPressed: () => _uploadMaterial(context, ref),
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(context.l10n.subjectTeacherUploadMaterial),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final m = items[i];
              return Card(
                child: ListTile(
                  leading: Icon(_icon(m.fileType)),
                  title: Text(m.title),
                  subtitle: Text(
                    [
                      if (m.subject.isNotEmpty) m.subject,
                      '${m.className} ${m.streamName}'.trim(),
                      m.topic,
                      if (m.fileName != null) m.fileName!,
                      if (m.uploadedAt != null && m.uploadedAt!.isNotEmpty)
                        m.uploadedAt!.split('T').first,
                    ].where((s) => s.isNotEmpty).join(' · '),
                  ),
                  isThreeLine: true,
                  trailing: m.hasFile
                      ? IconButton(
                          tooltip: context.l10n.downloadLabel,
                          icon: const Icon(Icons.download_outlined),
                          onPressed: () => _downloadMaterial(context, ref, m),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _uploadMaterial(BuildContext context, WidgetRef ref) async {
    final assignments = await ref.read(subjectTeacherAssignmentsProvider.future);
    if (!context.mounted) return;
    if (assignments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.subjectTeacherNeedAssignmentsBeforeMaterials)),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final topicCtrl = TextEditingController();
    SubjectAssignment? selected = assignments.first;
    String? pickedName;
    String? pickedMime;
    String? pickedBase64;
    var uploading = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> pickFile() async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: const ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'jpg', 'jpeg', 'png', 'mp4'],
              withData: true,
            );
            if (result == null || result.files.isEmpty) return;
            final file = result.files.single;
            final bytes = file.bytes;
            if (bytes == null) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(context.l10n.subjectTeacherCouldNotReadFile)),
                );
              }
              return;
            }
            if (bytes.length > 5 * 1024 * 1024) {
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text(context.l10n.subjectTeacherFileTooLarge)),
                );
              }
              return;
            }
            setDialogState(() {
              pickedName = file.name;
              pickedMime = _mimeForName(file.name);
              pickedBase64 = base64Encode(bytes);
            });
          }

          return AlertDialog(
            title: Text(context.l10n.subjectTeacherUploadMaterial),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<SubjectAssignment>(
                    initialValue: selected,
                    decoration: InputDecoration(
                      labelText: context.l10n.subjectTeacherClassSubject,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final a in assignments)
                        DropdownMenuItem(value: a, child: Text('${a.subject} · ${a.classLabel}')),
                    ],
                    onChanged: uploading ? null : (v) => setDialogState(() => selected = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: titleCtrl,
                    enabled: !uploading,
                    decoration: InputDecoration(
                      labelText: context.l10n.titleLabel,
                      hintText: context.l10n.subjectTeacherTitleHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: topicCtrl,
                    enabled: !uploading,
                    decoration: InputDecoration(
                      labelText: context.l10n.subjectTeacherTopicUnit,
                      hintText: context.l10n.subjectTeacherTopicHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: uploading ? null : pickFile,
                    icon: const Icon(Icons.attach_file_outlined, size: 18),
                    label: Text(pickedName == null ? context.l10n.subjectTeacherChooseFile : context.l10n.subjectTeacherReplaceFile),
                  ),
                  if (pickedName != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      pickedName!,
                      style: Theme.of(ctx).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: uploading ? null : () => Navigator.pop(ctx, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: uploading
                    ? null
                    : () async {
                        if (selected == null ||
                            titleCtrl.text.trim().isEmpty ||
                            topicCtrl.text.trim().isEmpty ||
                            pickedBase64 == null) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(content: Text(context.l10n.subjectTeacherFillTitleTopicChooseFile)),
                          );
                          return;
                        }
                        setDialogState(() => uploading = true);
                        try {
                          await ref.read(subjectTeacherRepositoryProvider).saveMaterial({
                            'title': titleCtrl.text.trim(),
                            'topic': topicCtrl.text.trim(),
                            'subject': selected!.subject,
                            'className': selected!.className,
                            'streamName': selected!.streamName,
                            'fileType': _fileTypeForName(pickedName ?? ''),
                            'fileName': pickedName,
                            'mimeType': pickedMime,
                            'fileContent': pickedBase64,
                          });
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        } catch (e) {
                          setDialogState(() => uploading = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(content: Text(apiErrorMessage(e))),
                            );
                          }
                        }
                      },
                child: uploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(context.l10n.upload),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true) {
      ref.invalidate(subjectTeacherMaterialsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.subjectTeacherMaterialUploaded)));
      }
    }
  }

  Future<void> _downloadMaterial(BuildContext context, WidgetRef ref, MaterialEntry material) async {
    try {
      final data = await ref.read(subjectTeacherRepositoryProvider).getMaterial(material.id);
      final content = data['fileContent'] as String?;
      final name = data['fileName'] as String? ?? '${material.title}.pdf';
      if (content == null || content.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.subjectTeacherNoFileAttached)),
          );
        }
        return;
      }
      downloadFile(
        bytes: base64Decode(content),
        filename: name,
        mimeType: data['mimeType'] as String?,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e))),
        );
      }
    }
  }

  IconData _icon(String type) => switch (type) {
        'VIDEO' => Icons.play_circle_outline,
        'PDF' => Icons.picture_as_pdf_outlined,
        _ => Icons.description_outlined,
      };
}

String _fileTypeForName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.mp4')) return 'VIDEO';
  if (lower.endsWith('.pdf')) return 'PDF';
  return 'DOCUMENT';
}

String _mimeForName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.doc')) return 'application/msword';
  if (lower.endsWith('.docx')) {
    return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  }
  if (lower.endsWith('.ppt')) return 'application/vnd.ms-powerpoint';
  if (lower.endsWith('.pptx')) {
    return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
  }
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.mp4')) return 'video/mp4';
  return 'application/octet-stream';
}
