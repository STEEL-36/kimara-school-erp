import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';

/// Role-scoped pending leave queue (server filters by workflow stage).
class StaffLeavePendingPage extends ConsumerWidget {
  const StaffLeavePendingPage({super.key, this.title});

  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pendingAsync = ref.watch(pendingLeaveRequestsProvider);

    return ErpPageScaffold(
      title: title ?? l10n.staffLeavePendingReviewsTitle,
      subtitle: l10n.staffLeavePendingReviewsSubtitle,
      showBack: true,
      child: pendingAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 4),
        error: (e, _) => ErpEmptyState(title: l10n.couldNotLoadRequests, error: e, icon: Icons.event_busy_outlined),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.noPendingRequests,
              message: l10n.newParentSubmissionsAppearHere,
              icon: Icons.check_circle_outline,
            );
          }
          return ErpSectionCard(
            title: l10n.requestCountLabel(items.length),
            child: Column(
              children: items
                  .map(
                    (l) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${l['studentName']} — ${l['reason']}'),
                      subtitle: Text(
                        '${l['departureDate']} → ${l['returnDate']}\n'
                        '${l10n.stageLabel}: ${l['currentStage']} · ${l['leaveMode'] ?? l['leaveType']}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/student-leave/${l['id']}/review'),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}
