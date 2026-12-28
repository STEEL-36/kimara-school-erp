import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/school_director/providers/school_director_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SchoolDirectorAuditPage extends ConsumerStatefulWidget {
  const SchoolDirectorAuditPage({super.key});

  @override
  ConsumerState<SchoolDirectorAuditPage> createState() => _SchoolDirectorAuditPageState();
}

class _SchoolDirectorAuditPageState extends ConsumerState<SchoolDirectorAuditPage> {
  String _filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logsAsync = ref.watch(schoolDirectorAuditLogsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.sdAuditPageTitle,
      subtitle: l10n.sdAuditPageSubtitle,
      showBack: true,
      actions: [
        IconButton(
          tooltip: l10n.refresh,
          onPressed: () => ref.invalidate(schoolDirectorAuditLogsProvider),
          icon: const Icon(Icons.refresh),
        ),
      ],
      child: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.sdCouldNotLoadAuditLogs,
          error: e,
          icon: Icons.error_outline,
          action: FilledButton(onPressed: () => ref.invalidate(schoolDirectorAuditLogsProvider), child: Text(l10n.retry)),
        ),
        data: (items) {
          final modules = {'ALL', ...items.map((e) => (e['module'] as String? ?? '').toUpperCase()).where((m) => m.isNotEmpty)};
          final filtered = _filter == 'ALL'
              ? items
              : items.where((e) => (e['module'] as String? ?? '').toUpperCase() == _filter).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final m in modules)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: FilterChip(
                          label: Text(m == 'ALL' ? l10n.navAllModules : m),
                          selected: _filter == m,
                          onSelected: (_) => setState(() => _filter = m),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: filtered.isEmpty
                    ? ErpEmptyState(
                        title: l10n.sdNoAuditEntries,
                        message: l10n.sdNoAuditEntriesMessage,
                        icon: Icons.history,
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (_, i) {
                          final log = filtered[i];
                          final severity = (log['severity'] as String? ?? 'INFO').toUpperCase();
                          final color = switch (severity) {
                            'HIGH' || 'CRITICAL' => AppColors.danger,
                            'MEDIUM' || 'WARN' => AppColors.warning,
                            _ => AppColors.info,
                          };
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.12),
                                child: Icon(Icons.shield_outlined, color: color, size: 20),
                              ),
                              title: Text(log['action'] as String? ?? l10n.sdActionFallback),
                              subtitle: Text(
                                '${log['actorName'] ?? 'System'} · ${log['module'] ?? ''}\n${log['timestamp'] ?? ''}',
                              ),
                              isThreeLine: true,
                              trailing: Chip(label: Text(severity), visualDensity: VisualDensity.compact),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
