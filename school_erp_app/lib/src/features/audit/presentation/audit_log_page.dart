import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/audit/data/audit_repository.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final auditEventsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.watch(auditRepositoryProvider).listEvents(limit: 200);
});

class AuditLogPage extends ConsumerWidget {
  const AuditLogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(auditEventsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      eyebrow: l10n.securityEyebrow,
      title: l10n.auditLogTitle,
      subtitle: l10n.auditLogSubtitle,
      actions: [
        IconButton(
          tooltip: l10n.refresh,
          onPressed: () => ref.invalidate(auditEventsProvider),
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.auditCouldNotLoadEvents,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(auditEventsProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (events) {
          if (events.isEmpty) {
            return ErpEmptyState(
              title: l10n.auditNoEventsYet,
              message: l10n.auditNoEventsMessage,
              icon: Icons.history,
            );
          }
          return ErpSectionCard(
            title: l10n.auditRecentEvents(events.length),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: events.length,
              separatorBuilder: (_, __) => Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
              itemBuilder: (context, index) => _AuditRow(event: events[index]),
            ),
          );
        },
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.event});
  final Map<String, dynamic> event;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final action = event['action']?.toString() ?? '—';
    final actor = event['actorUserId']?.toString() ?? '—';
    final role = event['actorRole']?.toString() ?? '';
    final resource = event['resourceType']?.toString() ?? '';
    final resourceId = event['resourceId']?.toString();
    final created = _formatTime(event['createdAt']?.toString());
    final color = _colorForAction(action);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_iconForAction(action), size: 20, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(action.replaceAll('_', ' '), style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  l10n.auditActorLine(actor, role.isNotEmpty ? ' · $role' : ''),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (resource.isNotEmpty)
                  Text(
                    '$resource${resourceId != null && resourceId.isNotEmpty ? ' · $resourceId' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (created.isNotEmpty)
            Text(created, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  String _formatTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat.MMMd().add_jm().format(parsed.toLocal());
  }

  Color _colorForAction(String action) {
    if (action.startsWith('AUTH_')) return AppColors.info;
    if (action.contains('DELETE')) return AppColors.danger;
    if (action.contains('CREATE')) return AppColors.success;
    return AppColors.secondary;
  }

  IconData _iconForAction(String action) {
    if (action.startsWith('AUTH_')) return Icons.vpn_key_outlined;
    if (action.contains('DELETE')) return Icons.delete_outline;
    if (action.contains('CREATE')) return Icons.add_circle_outline;
    if (action.contains('UPDATE')) return Icons.edit_outlined;
    return Icons.history;
  }
}
