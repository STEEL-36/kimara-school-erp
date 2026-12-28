import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/features/communication_center/providers/notification_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Notification bell with unread badge for shell chrome.
class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({super.key, this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(notificationCenterProvider);
    final count = state.badgeCount;

    return IconButton(
      tooltip: l10n.notifications,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Icon(Icons.notifications_outlined),
      ),
    );
  }
}

void showNotificationDrawer(BuildContext context, WidgetRef ref) {
  if (ErpBreakpoints.useCompactChrome(context)) {
    context.push('/notifications');
    return;
  }
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.notifications,
    barrierColor: Colors.black38,
    pageBuilder: (ctx, _, __) => Align(
      alignment: Alignment.centerRight,
      child: Material(
        elevation: 16,
        child: SizedBox(
          width: 400,
          height: MediaQuery.sizeOf(ctx).height,
          child: NotificationCenterPanel(onClose: () => Navigator.pop(ctx)),
        ),
      ),
    ),
    transitionBuilder: (_, anim, __, child) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(anim),
      child: child,
    ),
  );
}

class NotificationCenterPanel extends ConsumerWidget {
  const NotificationCenterPanel({super.key, this.onClose});
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(notificationCenterProvider);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Row(
            children: [
              Text(l10n.notifications, style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              if (state.emergencies > 0)
                Chip(
                  avatar: const Icon(Icons.emergency, size: 16, color: AppColors.danger),
                  label: Text(l10n.notificationEmergenciesCount(state.emergencies)),
                  visualDensity: VisualDensity.compact,
                ),
              IconButton(
                onPressed: () => ref.read(notificationCenterProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
                tooltip: l10n.refresh,
              ),
              if (onClose != null)
                IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _StatPill(label: l10n.unread, value: state.unread, color: AppColors.warning),
              const SizedBox(width: 8),
              _StatPill(label: l10n.approvals, value: state.approvals, color: scheme.primary),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
        Expanded(
          child: state.loading
              ? const ErpListSkeleton(itemCount: 5)
              : state.items.isEmpty
                  ? ErpEmptyState(
                      title: l10n.allCaughtUp,
                      message: l10n.notificationNoUnreadAlertsMessage,
                      icon: Icons.notifications_none_outlined,
                    )
                  : ListView.separated(
                      padding: AppSpacing.pageCompact,
                      itemCount: state.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _NotificationTile(item: state.items[index]),
                    ),
        ),
        const Divider(height: 1),
        Padding(
          padding: AppSpacing.pageCompact,
          child: FilledButton.tonal(
            onPressed: () {
              onClose?.call();
              context.push('/communication-center/inbox');
            },
            child: Text(l10n.openCommunicationCenter),
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value, required this.color});
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$value $label', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color)),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});
  final Map<String, dynamic> item;

  IconData _iconFor(String? category) => switch (category) {
        'approval' => Icons.fact_check_outlined,
        'emergency' => Icons.emergency_outlined,
        'announcement' => Icons.campaign_outlined,
        'message' => Icons.mail_outline,
        _ => Icons.notifications_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = item['category'] as String? ?? 'notification';
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, ref),
        hoverColor: scheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_iconFor(category), size: 22, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['title']?.toString() ?? context.l10n.notification, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      item['body']?.toString() ?? item['summary']?.toString() ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (item['status'] != null) ErpStatusChip(status: item['status'].toString()),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(communicationCenterRepositoryProvider);
    final id = item['id'] as String;
    if (item['category'] == 'emergency' && item['status'] != 'ACKNOWLEDGED') {
      await repo.acknowledgeEmergency(id);
    } else {
      await repo.markRead(id);
    }
    ref.invalidate(communicationCenterInboxProvider);
    ref.invalidate(communicationCenterSummaryProvider);
    ref.read(notificationCenterProvider.notifier).refresh();

    if (!context.mounted) return;
    final route = item['actionRoute'] as String?;
    if (route != null && route.isNotEmpty) context.push(route);
  }
}
