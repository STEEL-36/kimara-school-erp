import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';

class CommunicationCenterApprovalsPage extends ConsumerWidget {
  const CommunicationCenterApprovalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvalsAsync = ref.watch(communicationCenterApprovalsProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.communicationCenterApprovalQueue,
      subtitle: context.l10n.communicationCenterApprovalQueueSubtitle,
      showBack: true,
      child: approvalsAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 5),
        error: (e, _) => ErpEmptyState(title: context.l10n.communicationCenterCouldNotLoadApprovals, error: e, icon: Icons.fact_check_outlined),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.communicationCenterNoPendingApprovals,
              message: context.l10n.communicationCenterUpToDate,
              icon: Icons.check_circle_outline,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final a = items[i];
              return ListTile(
                title: Text(a['title'] as String? ?? ''),
                subtitle: Text('${a['body']}\n${context.l10n.communicationCenterModulePrefix} ${a['sourceModule']}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final route = a['actionRoute'] as String?;
                  if (route != null && route.isNotEmpty) {
                    context.push(route);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
