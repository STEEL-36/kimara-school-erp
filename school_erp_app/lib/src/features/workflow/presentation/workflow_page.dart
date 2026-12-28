import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/design_system/premium_surface.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class WorkflowPage extends ConsumerStatefulWidget {
  const WorkflowPage({super.key});

  @override
  ConsumerState<WorkflowPage> createState() => _WorkflowPageState();
}

class _WorkflowPageState extends ConsumerState<WorkflowPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final firstRole = (session == null || session.roles.isEmpty) ? UserRole.administration : session.roles.first;
    final role = firstRole.name;
    final requestsAsync = ref.watch(workflowRequestsProvider((role: role, stage: null)));

    return ErpPageScaffold(
      title: l10n.workflowMyRequests,
      subtitle: l10n.workflowPageSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/workflow/analytics'),
          icon: const Icon(Icons.insights_outlined, size: 18),
          label: Text(l10n.analyticsLabel),
        ),
      ],
      scrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.workflowSearchSemantic,
            textField: true,
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.workflowSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: requestsAsync.when(
              loading: () => const ErpListSkeleton(),
              error: (error, _) => ErpEmptyState(
                title: l10n.workflowFailedToLoad,
                message: '$error',
                icon: Icons.error_outline,
                action: FilledButton(
                  onPressed: () => ref.invalidate(workflowRequestsProvider((role: role, stage: null))),
                  child: Text(l10n.retry),
                ),
              ),
              data: (items) {
                final filtered = items.where((row) {
                  if (_query.isEmpty) return true;
                  final haystack =
                      '${row['requestId']} ${row['requestType']} ${row['workflowType']} ${row['currentStage']} ${row['status']}'
                          .toLowerCase();
                  return haystack.contains(_query);
                }).toList();

                if (filtered.isEmpty) {
                  return ErpEmptyState(
                    title: _query.isEmpty ? l10n.workflowNoRequests : l10n.noMatchesLabel,
                    message: _query.isEmpty ? l10n.workflowNoRequestsMessage : l10n.tryDifferentSearchTerm,
                    icon: Icons.hub_outlined,
                  );
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final row = filtered[index];
                    final status = (row['status'] ?? 'PENDING').toString();
                    final requestId = '${row['requestId']}';
                    final type = '${row['requestType'] ?? row['workflowType'] ?? '--'}';
                    final stage = '${row['currentStage'] ?? '--'}';
                    return PremiumSurface(
                      interactive: true,
                      onTap: () => context.go('/workflow/timeline/$requestId'),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            child: Text(requestId.substring(0, 1).toUpperCase()),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.requestIdLabel(requestId),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.workflowRequestDetail(type, stage),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          ErpStatusChip(status: status),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right),
                        ],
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
