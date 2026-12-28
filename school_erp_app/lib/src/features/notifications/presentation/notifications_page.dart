import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/services/modules/modules_repository.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

final notificationsSummaryProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(modulesRepositoryProvider).fetchSummary('/api/v1/notifications/summary'),
);

final notificationsInboxProvider = FutureProvider<List<ModuleListItem>>(
  (ref) => ref.watch(modulesRepositoryProvider).fetchList('/api/v1/notifications'),
);

/// All school alerts and messages — single inbox (not on role dashboards).
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summaryAsync = ref.watch(notificationsSummaryProvider);
    final inboxAsync = ref.watch(notificationsInboxProvider);

    return ErpPageScaffold(
      title: l10n.notificationsTitle,
      subtitle: l10n.notifPageSubtitle,
      scrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          summaryAsync.when(
            data: (data) {
              final stats = data['stats'] as Map<String, dynamic>? ?? {};
              return LayoutBuilder(
                builder: (context, constraints) {
                  final w = (constraints.maxWidth - AppSpacing.md * 2) / 3;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        SizedBox(
                          width: w,
                          child: ErpStatCard(
                            label: l10n.notifStatUnread,
                            value: '${stats['unread'] ?? '—'}',
                            icon: Icons.mark_email_unread_outlined,
                            accentColor: AppColors.warning,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: ErpStatCard(
                            label: l10n.notifStatAlerts,
                            value: '${stats['alerts'] ?? '—'}',
                            icon: Icons.notifications_active_outlined,
                            accentColor: AppColors.danger,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: ErpStatCard(
                            label: l10n.notifStatHighPriority,
                            value: '${stats['highPriority'] ?? '—'}',
                            icon: Icons.priority_high,
                            accentColor: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Padding(padding: EdgeInsets.only(bottom: AppSpacing.lg), child: ErpDashboardSkeleton()),
            error: (_, __) => const SizedBox.shrink(),
          ),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'all', label: Text(l10n.allLabel)),
              ButtonSegment(value: 'unread', label: Text(l10n.notifStatUnread)),
              ButtonSegment(value: 'alerts', label: Text(l10n.notifStatAlerts)),
            ],
            selected: {_filter},
            onSelectionChanged: (s) => setState(() => _filter = s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: inboxAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(
                title: l10n.notifCouldNotLoad,
                error: e,
                icon: Icons.cloud_off_outlined,
                action: FilledButton(
                  onPressed: () => ref.invalidate(notificationsInboxProvider),
                  child: Text(l10n.retry),
                ),
              ),
              data: (items) {
                final filtered = _applyFilter(items);
                if (filtered.isEmpty) {
                  return ErpEmptyState(
                    title: l10n.notifInboxClear,
                    message: l10n.notifNoMatchFilter,
                    icon: Icons.inbox_outlined,
                  );
                }
                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: context.sisBorder),
                  itemBuilder: (context, index) => _NotificationTile(
                    item: filtered[index],
                    onOpen: () => _openItem(context, filtered[index]),
                    onMarkRead: () => _markRead(ref, filtered[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<ModuleListItem> _applyFilter(List<ModuleListItem> items) {
    return items.where((item) {
      final isRead = item.fields['isRead'] == true;
      final isAlert = item.fields['channel'] == 'ALERT';
      return switch (_filter) {
        'unread' => !isRead,
        'alerts' => isAlert,
        _ => true,
      };
    }).toList();
  }

  void _openItem(BuildContext context, ModuleListItem item) {
    final route = item.fields['route'] as String?;
    if (route != null && route.isNotEmpty) {
      context.go(route);
    }
  }

  Future<void> _markRead(WidgetRef ref, ModuleListItem item) async {
    if (item.fields['isRead'] == true) return;
    try {
      await ref.read(modulesRepositoryProvider).update(
            '/api/v1/notifications',
            item.id,
            {...item.fields, 'isRead': true},
          );
      ref.invalidate(notificationsInboxProvider);
      ref.invalidate(notificationsSummaryProvider);
    } catch (_) {}
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onOpen, required this.onMarkRead});

  final ModuleListItem item;
  final VoidCallback onOpen;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = item.fields['title'] as String? ?? l10n.notifFallbackTitle;
    final body = item.fields['body'] as String? ?? '';
    final isRead = item.fields['isRead'] == true;
    final priority = item.fields['priority'] as String? ?? '';
    final channel = item.fields['channel'] as String? ?? '';
    final route = item.fields['route'] as String?;

    final priorityColor = switch (priority.toUpperCase()) {
      'HIGH' => AppColors.danger,
      'MEDIUM' => AppColors.warning,
      _ => context.sisTextSecondary,
    };

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      leading: CircleAvatar(
        backgroundColor: priorityColor.withValues(alpha: 0.12),
        child: Icon(
          channel == 'ALERT' ? Icons.warning_amber_rounded : Icons.notifications_outlined,
          color: priorityColor,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: isRead ? FontWeight.w500 : FontWeight.w700),
      ),
      subtitle: Text(body),
      trailing: route != null && route.isNotEmpty
          ? IconButton(
              tooltip: l10n.openLabel,
              icon: const Icon(Icons.open_in_new),
              onPressed: onOpen,
            )
          : null,
      onTap: onOpen,
      onLongPress: isRead ? null : onMarkRead,
    );
  }
}
