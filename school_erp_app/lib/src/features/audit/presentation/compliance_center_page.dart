import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/design_system/adaptive/adaptive_form.dart';
import 'package:school_erp_app/src/design_system/enterprise/enterprise_timeline_card.dart';
import 'package:school_erp_app/src/features/audit/data/audit_repository.dart';
import 'package:school_erp_app/src/shared/utils/table_export_helper.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final complianceAuditProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, ComplianceAuditFilter>((ref, filter) {
  return ref.watch(auditRepositoryProvider).listEvents(
        limit: filter.limit,
        actorUserId: filter.actorUserId,
        action: filter.action,
        resourceType: filter.resourceType,
      );
});

class ComplianceAuditFilter {
  const ComplianceAuditFilter({
    this.actorUserId,
    this.action,
    this.resourceType,
    this.category = ComplianceCategory.all,
    this.from,
    this.to,
    this.limit = 300,
  });

  final String? actorUserId;
  final String? action;
  final String? resourceType;
  final ComplianceCategory category;
  final DateTime? from;
  final DateTime? to;
  final int limit;

  ComplianceAuditFilter copyWith({
    String? actorUserId,
    String? action,
    String? resourceType,
    ComplianceCategory? category,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    return ComplianceAuditFilter(
      actorUserId: actorUserId ?? this.actorUserId,
      action: action ?? this.action,
      resourceType: resourceType ?? this.resourceType,
      category: category ?? this.category,
      from: from ?? this.from,
      to: to ?? this.to,
      limit: limit ?? this.limit,
    );
  }
}

enum ComplianceCategory { all, login, workflow, finance, student, role }

class ComplianceCenterPage extends ConsumerStatefulWidget {
  const ComplianceCenterPage({super.key});

  @override
  ConsumerState<ComplianceCenterPage> createState() => _ComplianceCenterPageState();
}

class _ComplianceCenterPageState extends ConsumerState<ComplianceCenterPage> {
  var _filter = const ComplianceAuditFilter();
  final _actorController = TextEditingController();
  final _actionController = TextEditingController();

  @override
  void dispose() {
    _actorController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    setState(() {
      _filter = _filter.copyWith(
        actorUserId: _actorController.text.trim().isEmpty ? null : _actorController.text.trim(),
        action: _actionController.text.trim().isEmpty ? null : _actionController.text.trim(),
        resourceType: _resourceForCategory(_filter.category),
      );
    });
  }

  String? _resourceForCategory(ComplianceCategory c) => switch (c) {
        ComplianceCategory.all => null,
        ComplianceCategory.login => 'AUTH',
        ComplianceCategory.workflow => 'WORKFLOW',
        ComplianceCategory.finance => 'FINANCE',
        ComplianceCategory.student => 'STUDENT',
        ComplianceCategory.role => 'USER',
      };

  List<Map<String, dynamic>> _clientFilter(List<Map<String, dynamic>> events) {
    return events.where((e) {
      final created = DateTime.tryParse('${e['createdAt'] ?? ''}');
      if (_filter.from != null && created != null && created.isBefore(_filter.from!)) return false;
      if (_filter.to != null && created != null && created.isAfter(_filter.to!.add(const Duration(days: 1)))) return false;
      if (_filter.category == ComplianceCategory.login) {
        final action = '${e['action']}'.toUpperCase();
        if (!action.startsWith('AUTH_')) return false;
      }
      return true;
    }).toList();
  }

  Future<void> _exportCsv(List<Map<String, dynamic>> events) async {
    final l10n = context.l10n;
    final rows = events
        .map((e) => [
              '${e['createdAt'] ?? ''}',
              '${e['action'] ?? ''}',
              '${e['actorUserId'] ?? ''}',
              '${e['actorRole'] ?? ''}',
              '${e['resourceType'] ?? ''}',
              '${e['resourceId'] ?? ''}',
            ])
        .toList();
    await TableExportHelper.copyCsvToClipboard(
      columns: [l10n.csvTimestamp, l10n.csvAction, l10n.csvActor, l10n.csvRole, l10n.csvResource, l10n.csvResourceId],
      rows: rows,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.complianceAuditExportCopied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(complianceAuditProvider(_filter));

    return ErpPageScaffold(
      scrollBody: false,
      eyebrow: l10n.complianceEyebrow,
      title: l10n.complianceTitle,
      subtitle: l10n.complianceSubtitle,
      actions: [
        OutlinedButton.icon(
          onPressed: async.hasValue ? () => _exportCsv(_clientFilter(async.value!)) : null,
          icon: const Icon(Icons.download_outlined, size: 18),
          label: Text(l10n.exportCsvLabel),
        ),
        IconButton(
          tooltip: l10n.refresh,
          onPressed: () => ref.invalidate(complianceAuditProvider(_filter)),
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
            onPressed: () => ref.invalidate(complianceAuditProvider(_filter)),
            child: Text(l10n.retry),
          ),
        ),
        data: (raw) {
          final events = _clientFilter(raw);
          return ListView(
            children: [
              ErpSectionCard(
                title: l10n.filtersLabel,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ComplianceCategory.values.map((c) {
                        final selected = _filter.category == c;
                        return FilterChip(
                          label: Text(_categoryLabel(l10n, c)),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _filter = _filter.copyWith(category: c));
                            _applyFilters();
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AdaptiveFormRow(
                      children: [
                        TextField(
                          controller: _actorController,
                          decoration: InputDecoration(
                            labelText: l10n.complianceActorUserId,
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                        ),
                        TextField(
                          controller: _actionController,
                          decoration: InputDecoration(
                            labelText: l10n.complianceActionContains,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final range = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime.now().subtract(const Duration(days: 365)),
                              lastDate: DateTime.now(),
                            );
                            if (range != null) {
                              setState(() => _filter = _filter.copyWith(from: range.start, to: range.end));
                            }
                          },
                          icon: const Icon(Icons.date_range_outlined, size: 18),
                          label: Text(
                            _filter.from == null
                                ? l10n.dateRangeLabel
                                : '${DateFormat.yMMMd().format(_filter.from!)} – ${DateFormat.yMMMd().format(_filter.to!)}',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton(onPressed: _applyFilters, child: Text(l10n.applyLabel)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.complianceModuleAuditTrails,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ActionChip(
                      label: Text(l10n.communicationLabel),
                      onPressed: () => context.go('/communication-center/audit'),
                    ),
                    ActionChip(
                      label: Text(l10n.navAutomation),
                      onPressed: () => context.go('/automation/audit'),
                    ),
                    ActionChip(
                      label: Text(l10n.headmasterTitle),
                      onPressed: () => context.go('/headmaster/audit'),
                    ),
                    ActionChip(
                      label: Text(l10n.directorLabel),
                      onPressed: () => context.go('/school-director/audit'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.complianceEventsCount(events.length),
                child: events.isEmpty
                    ? ErpEmptyState(
                        title: l10n.complianceNoMatchingEvents,
                        message: l10n.complianceAdjustFilters,
                        icon: Icons.history,
                      )
                    : Column(
                        children: [
                          for (final e in events.take(100))
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: EnterpriseTimelineCard(
                                title: '${e['action'] ?? l10n.eventLabel}'.replaceAll('_', ' '),
                                subtitle: l10n.complianceTimelineActor(
                                  '${e['actorUserId'] ?? '—'}',
                                  '${e['resourceType'] ?? ''}',
                                  '${e['resourceId'] ?? ''}',
                                ),
                                status: '${e['actorRole'] ?? ''}',
                                leading: Icon(_iconFor('${e['action']}'), color: _colorFor('${e['action']}')),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _categoryLabel(dynamic l10n, ComplianceCategory c) => switch (c) {
        ComplianceCategory.all => l10n.allLabel,
        ComplianceCategory.login => l10n.complianceLogin,
        ComplianceCategory.workflow => l10n.navWorkflow,
        ComplianceCategory.finance => l10n.navFinance,
        ComplianceCategory.student => l10n.studentLabel,
        ComplianceCategory.role => l10n.complianceRoles,
      };

  Color _colorFor(String action) {
    if (action.startsWith('AUTH_')) return AppColors.info;
    if (action.contains('DELETE')) return AppColors.danger;
    if (action.contains('CREATE')) return AppColors.success;
    return AppColors.secondary;
  }

  IconData _iconFor(String action) {
    if (action.startsWith('AUTH_')) return Icons.vpn_key_outlined;
    if (action.contains('WORKFLOW')) return Icons.hub_outlined;
    if (action.contains('FINANCE') || action.contains('FEE')) return Icons.payments_outlined;
    return Icons.history;
  }
}
