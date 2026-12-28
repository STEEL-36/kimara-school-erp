import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class CommunicationCenterInboxPage extends ConsumerStatefulWidget {
  const CommunicationCenterInboxPage({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  ConsumerState<CommunicationCenterInboxPage> createState() => _CommunicationCenterInboxPageState();
}

class _CommunicationCenterInboxPageState extends ConsumerState<CommunicationCenterInboxPage> {
  late String _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialCategory ?? 'all';
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'approval':
        return Icons.fact_check_outlined;
      case 'announcement':
        return Icons.campaign_outlined;
      case 'message':
        return Icons.mail_outline;
      case 'emergency':
        return Icons.emergency_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _priorityColor(String? priority) {
    switch (priority?.toUpperCase()) {
      case 'HIGH':
        return AppColors.danger;
      case 'LOW':
        return AppColors.lightBorder;
      default:
        return AppColors.warning;
    }
  }

  Future<void> _openItem(Map<String, dynamic> item) async {
    final repo = ref.read(communicationCenterRepositoryProvider);
    final id = item['id'] as String;
    if (item['category'] == 'emergency' && item['status'] != 'ACKNOWLEDGED') {
      await repo.acknowledgeEmergency(id);
    } else {
      await repo.markRead(id);
    }
    ref.invalidate(communicationCenterInboxProvider);
    ref.invalidate(communicationCenterSummaryProvider);

    if (!mounted) return;
    final route = item['actionRoute'] as String?;
    if (route != null && route.isNotEmpty) {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = _filter == 'all' ? null : _filter;
    final inboxAsync = ref.watch(communicationCenterInboxProvider(category));

    return ErpPageScaffold(
      title: context.l10n.communicationCenterUnifiedInbox,
      subtitle: context.l10n.communicationCenterInboxSubtitle,
      showBack: true,
      scrollBody: false,
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in const ['all', 'approval', 'notification', 'announcement', 'message', 'emergency'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(f == 'all' ? context.l10n.allLabel : f[0].toUpperCase() + f.substring(1)),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: inboxAsync.when(
              loading: () => const ErpListSkeleton(),
              error: (e, _) => ErpEmptyState(title: context.l10n.communicationCenterCouldNotLoadInbox, error: e, icon: Icons.inbox_outlined),
              data: (items) {
                if (items.isEmpty) {
                  return ErpEmptyState(
                    title: context.l10n.communicationCenterInboxClear,
                    message: context.l10n.communicationCenterInboxClearMessage,
                    icon: Icons.check_circle_outline,
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final category = item['category'] as String? ?? 'notification';
                    final unread = item['status'] == 'UNREAD' || item['status'] == 'PENDING_ACTION';
                    return Card(
                      elevation: unread ? 2 : 0,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _priorityColor(item['priority'] as String?).withValues(alpha: 0.15),
                          child: Icon(_iconFor(category), color: _priorityColor(item['priority'] as String?)),
                        ),
                        title: Text(item['title'] as String? ?? ''),
                        subtitle: Text(
                          '${item['body']}\n${item['sourceModule']} · ${item['createdAt'] ?? ''}',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ErpStatusChip(status: category.toUpperCase()),
                            if (item['priority'] == 'HIGH')
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Icon(Icons.priority_high, size: 16, color: AppColors.danger),
                              ),
                          ],
                        ),
                        onTap: () => _openItem(item),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
