import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';

/// Approved boarding leaves for matron/patron checkout preparation.
class HeadBoardingStudentLeavePage extends ConsumerWidget {
  const HeadBoardingStudentLeavePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(approvedBoardingLeavesProvider);

    return ErpPageScaffold(
      title: l10n.hbLeaveOpsTitle,
      subtitle: l10n.hbLeaveOpsSubtitle,
      child: async.when(
        loading: () => const ErpListSkeleton(itemCount: 3),
        error: (e, _) => ErpEmptyState(title: l10n.hbCouldNotLoadLeaves, error: e, icon: Icons.night_shelter_outlined),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: l10n.hbNoApprovedLeaves,
              message: l10n.hbNoApprovedLeavesMessage,
              icon: Icons.check_circle_outline,
            );
          }
          return ErpSectionCard(
            title: l10n.hbApprovedLeavesCount(items.length),
            child: Column(
              children: items
                  .map(
                    (l) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.brdStudentProfileLine('${l['studentName']}', '${l['classLabel']}')),
                      subtitle: Text(
                        l10n.hbApprovedLeaveDetail(
                          '${l['reason']}',
                          '${l['departureDate']}',
                          '${l['returnDate']}',
                          '${l['gatePassNumber'] ?? 'pending'}',
                        ),
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/student-leave/${l['id']}'),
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
