import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';

class CommunicationCenterAuditPage extends ConsumerWidget {
  const CommunicationCenterAuditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auditAsync = ref.watch(communicationCenterAuditProvider);

    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.communicationCenterAuditTitle,
      subtitle: context.l10n.communicationCenterAuditSubtitle,
      showBack: true,
      child: auditAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 6),
        error: (e, _) => ErpEmptyState(title: context.l10n.communicationCenterCouldNotLoadAuditLog, error: e, icon: Icons.history),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(title: context.l10n.communicationCenterNoAuditEntriesYet, icon: Icons.history);
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final e = items[i];
              return ListTile(
                title: Text('${e['action']} — ${e['detail']}'),
                subtitle: Text('${e['actorRole']} · ${e['createdAt']}'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
