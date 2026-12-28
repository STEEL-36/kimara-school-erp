import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/announcement.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class AcademicCommunicationsPage extends ConsumerWidget {
  const AcademicCommunicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.academicCommunicationsTitle,
      subtitle: context.l10n.academicCommunicationsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.campaign_outlined, size: 18),
          label: Text(context.l10n.academicCommunicationsNewAnnouncement),
        ),
      ],
      child: announcementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, i) => _AnnouncementTile(item: items[i]),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _AnnouncementDialog());
    if (ok == true) ref.invalidate(announcementsProvider);
  }
}

class _AnnouncementTile extends ConsumerWidget {
  const _AnnouncementTile({required this.item});
  final AcademicAnnouncement item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        title: Text(item.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('${AnnouncementCategory.labels[item.category] ?? item.category} · ${item.channels.join(', ')}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(label: Text(item.status)),
            if (item.status == 'DRAFT')
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () => _send(context, ref),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).sendAnnouncement(id: item.id, roleHeader: role);
    ref.invalidate(announcementsProvider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.academicCommunicationsAnnouncementSent)));
  }
}

class _AnnouncementDialog extends ConsumerStatefulWidget {
  const _AnnouncementDialog();
  @override
  ConsumerState<_AnnouncementDialog> createState() => _AnnouncementDialogState();
}

class _AnnouncementDialogState extends ConsumerState<_AnnouncementDialog> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _category = 'GENERAL';
  final _channels = <String>{'APP'};

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.academicCommunicationsNewAnnouncement),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleCtrl, decoration: InputDecoration(labelText: context.l10n.academicCommunicationsTitleLabel)),
            TextField(controller: _bodyCtrl, decoration: InputDecoration(labelText: context.l10n.hmMessage), maxLines: 4),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(labelText: context.l10n.curriculumCategory),
              items: AnnouncementCategory.labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            Wrap(
              spacing: 8,
              children: ['SMS', 'EMAIL', 'APP', 'PARENT_PORTAL'].map((c) {
                return FilterChip(
                  label: Text(c),
                  selected: _channels.contains(c),
                  onSelected: (s) => setState(() => s ? _channels.add(c) : _channels.remove(c)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(context.l10n.academicCommunicationsSaveDraft)),
      ],
    );
  }

  Future<void> _save() async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).createAnnouncement(
          body: {
            'title': _titleCtrl.text.trim(),
            'body': _bodyCtrl.text.trim(),
            'category': _category,
            'channels': _channels.toList(),
          },
          roleHeader: role,
        );
    if (mounted) Navigator.pop(context, true);
  }
}
