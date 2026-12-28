import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/automation/data/automation_repository.dart';
import 'package:school_erp_app/src/features/automation/providers/automation_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class AutomationHubPage extends ConsumerWidget {
  const AutomationHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(automationDashboardProvider);

    return ErpPageScaffold(
      title: context.l10n.autoHubTitle,
      subtitle: context.l10n.autoHubSubtitle,
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: context.l10n.autoCreateRule,
          onPressed: () => context.push('/automation/rules/new'),
        ),
      ],
      child: dashAsync.when(
        loading: () => const ErpListSkeleton(itemCount: 4),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (dash) {
          final stats = dash['executionStatistics'] as Map<String, dynamic>? ?? {};
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = (constraints.maxWidth - AppSpacing.md * 2) / 3;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      SizedBox(width: w, child: ErpStatCard(label: context.l10n.autoActiveRules, value: '${dash['activeRules'] ?? 0}', icon: Icons.rule_outlined, accentColor: AppColors.seed)),
                      SizedBox(width: w, child: ErpStatCard(label: context.l10n.autoFailedRuns, value: '${dash['failedExecutions'] ?? 0}', icon: Icons.error_outline, accentColor: AppColors.danger)),
                      SizedBox(width: w, child: ErpStatCard(label: context.l10n.autoSuccessRate, value: '${(stats['successRate'] as num?)?.toStringAsFixed(0) ?? '100'}%', icon: Icons.analytics_outlined, accentColor: AppColors.success)),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ActionChip(label: Text(context.l10n.autoAllRules), onPressed: () => context.push('/automation/rules')),
                  ActionChip(label: Text(context.l10n.autoExecutions), onPressed: () => context.push('/automation/executions')),
                  ActionChip(label: Text(context.l10n.autoAuditLog), onPressed: () => context.push('/automation/audit')),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(context.l10n.autoRecentExecutions, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ...((dash['recentExecutions'] as List? ?? []).take(8).map((e) {
                final m = (e as Map).cast<String, dynamic>();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(m['ruleName'] as String? ?? ''),
                  subtitle: Text('${m['trigger']} · ${m['status']} · ${m['executedAt']}'),
                  trailing: Icon(
                    m['status'] == 'SUCCESS' ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: m['status'] == 'SUCCESS' ? AppColors.success : AppColors.danger,
                  ),
                  onTap: () => context.push('/automation/rules/${m['ruleId']}'),
                );
              })),
            ],
          );
        },
      ),
    );
  }
}

class AutomationRulesPage extends ConsumerWidget {
  const AutomationRulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(automationRulesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.autoRulesTitle,
      showBack: true,
      actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () => context.push('/automation/rules/new')),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (rules) => ListView.separated(
          itemCount: rules.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final r = rules[i];
            return ListTile(
              title: Text(r['name'] as String? ?? ''),
              subtitle: Text('${r['trigger']} · ${r['scheduleType']} · ${r['moduleScope']}'),
              trailing: Switch(
                value: r['enabled'] as bool? ?? true,
                onChanged: (v) async {
                  await ref.read(automationRepositoryProvider).updateRule(r['id'] as String, {'enabled': v});
                  ref.invalidate(automationRulesProvider);
                },
              ),
              onTap: () => context.push('/automation/rules/${r['id']}'),
            );
          },
        ),
      ),
    );
  }
}

class AutomationRuleDetailPage extends ConsumerStatefulWidget {
  const AutomationRuleDetailPage({super.key, required this.ruleId});
  final String ruleId;

  @override
  ConsumerState<AutomationRuleDetailPage> createState() => _AutomationRuleDetailPageState();
}

class _AutomationRuleDetailPageState extends ConsumerState<AutomationRuleDetailPage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    if (widget.ruleId == 'new') {
      return AutomationRuleEditorPage(onSaved: () => context.pop());
    }
    final async = ref.watch(automationRuleDetailProvider(widget.ruleId));
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.autoRuleDetailsTitle,
      showBack: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.play_arrow_outlined),
          onPressed: _busy
              ? null
              : () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final l10n = context.l10n;
                  setState(() => _busy = true);
                  try {
                    final result = await ref.read(automationRepositoryProvider).executeRule(widget.ruleId);
                    if (mounted) {
                      messenger.showSnackBar(SnackBar(content: Text(l10n.autoExecutedStatus('${result['status']}'))));
                    }
                  } catch (e) {
                    if (mounted) messenger.showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
                  } finally {
                    if (mounted) setState(() => _busy = false);
                  }
                },
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (rule) {
          final conditions = (rule['conditions'] as List? ?? []).cast<Map<String, dynamic>>();
          final actions = (rule['actions'] as List? ?? []).cast<Map<String, dynamic>>();
          return ListView(
            children: [
              Text(rule['name'] as String? ?? '', style: Theme.of(context).textTheme.headlineSmall),
              Text(rule['description'] as String? ?? ''),
              const SizedBox(height: 16),
              Text(context.l10n.autoTriggerSchedule('${rule['trigger']}', '${rule['scheduleType']}')),
              Text(context.l10n.autoExecutionsFailures('${rule['executionCount']}', '${rule['failureCount']}')),
              const SizedBox(height: 16),
              Text(context.l10n.autoConditions, style: Theme.of(context).textTheme.titleMedium),
              for (final c in conditions) Text('${c['field']} ${c['operator']} ${c['value']}'),
              const SizedBox(height: 16),
              Text(context.l10n.autoActions, style: Theme.of(context).textTheme.titleMedium),
              for (final a in actions) Text('${a['type']} ${a['params']}'),
            ],
          );
        },
      ),
    );
  }
}

class AutomationRuleEditorPage extends ConsumerStatefulWidget {
  const AutomationRuleEditorPage({super.key, this.onSaved});
  final VoidCallback? onSaved;

  @override
  ConsumerState<AutomationRuleEditorPage> createState() => _AutomationRuleEditorPageState();
}

class _AutomationRuleEditorPageState extends ConsumerState<AutomationRuleEditorPage> {
  final _name = TextEditingController();
  final _trigger = TextEditingController(text: 'FEE_BALANCE_CHANGED');
  final _field = TextEditingController(text: 'feeBalance');
  final _value = TextEditingController(text: '500000');
  String _operator = 'GT';
  String _action = 'SEND_NOTIFICATION';
  String _schedule = 'REALTIME';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _trigger.dispose();
    _field.dispose();
    _value.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(automationRepositoryProvider).createRule({
        'name': _name.text.trim().isEmpty ? context.l10n.autoNewRule : _name.text.trim(),
        'trigger': _trigger.text.trim(),
        'scheduleType': _schedule,
        'conditions': [
          {'field': _field.text.trim(), 'operator': _operator, 'value': num.tryParse(_value.text) ?? _value.text},
        ],
        'actions': [
          {
            'type': _action,
            'params': {'title': _name.text, 'targetRoles': ['administration']},
          },
        ],
      });
      ref.invalidate(automationRulesProvider);
      ref.invalidate(automationDashboardProvider);
      widget.onSaved?.call();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.autoRuleCreated)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.autoCreateRule,
      showBack: true,
      actions: [
        FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.save)),
      ],
      child: ListView(
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.autoRuleName)),
          TextField(controller: _trigger, decoration: InputDecoration(labelText: context.l10n.autoTrigger)),
          DropdownButtonFormField<String>(
            initialValue: _schedule,
            items: [
              DropdownMenuItem(value: 'REALTIME', child: Text(context.l10n.autoRealTime)),
              DropdownMenuItem(value: 'DAILY', child: Text(context.l10n.autoDaily)),
              DropdownMenuItem(value: 'WEEKLY', child: Text(context.l10n.autoWeekly)),
            ],
            onChanged: (v) => setState(() => _schedule = v ?? 'REALTIME'),
            decoration: InputDecoration(labelText: context.l10n.autoSchedule),
          ),
          const Divider(),
          Text(context.l10n.autoCondition, style: Theme.of(context).textTheme.titleMedium),
          TextField(controller: _field, decoration: InputDecoration(labelText: context.l10n.autoField)),
          DropdownButtonFormField<String>(
            initialValue: _operator,
            items: [
              DropdownMenuItem(value: 'GT', child: Text(context.l10n.autoGreaterThan)),
              DropdownMenuItem(value: 'LT', child: Text(context.l10n.autoLessThan)),
              DropdownMenuItem(value: 'EQ', child: Text(context.l10n.autoEquals)),
            ],
            onChanged: (v) => setState(() => _operator = v ?? 'GT'),
            decoration: InputDecoration(labelText: context.l10n.autoOperator),
          ),
          TextField(controller: _value, decoration: InputDecoration(labelText: context.l10n.autoValue)),
          const Divider(),
          Text(context.l10n.autoAction, style: Theme.of(context).textTheme.titleMedium),
          DropdownButtonFormField<String>(
            initialValue: _action,
            items: [
              DropdownMenuItem(value: 'SEND_NOTIFICATION', child: Text(context.l10n.autoSendNotification)),
              DropdownMenuItem(value: 'CREATE_PROCUREMENT_REQUEST', child: Text(context.l10n.autoCreateProcurementRequest)),
              DropdownMenuItem(value: 'GENERATE_TASK', child: Text(context.l10n.autoGenerateTask)),
            ],
            onChanged: (v) => setState(() => _action = v ?? 'SEND_NOTIFICATION'),
            decoration: InputDecoration(labelText: context.l10n.autoActionType),
          ),
        ],
      ),
    );
  }
}

class AutomationExecutionsPage extends ConsumerWidget {
  const AutomationExecutionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(automationExecutionsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.autoExecutionLogTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(context.l10n.failedWithError('$e')),
        data: (items) => ListView(
          children: items
              .map(
                (e) => ListTile(
                  title: Text(e['ruleName'] as String? ?? ''),
                  subtitle: Text('${e['status']} · ${e['durationMs']}ms\n${e['failureReason'] ?? ''}'),
                  isThreeLine: true,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class AutomationAuditPage extends ConsumerStatefulWidget {
  const AutomationAuditPage({super.key});
  @override
  ConsumerState<AutomationAuditPage> createState() => _AutomationAuditPageState();
}

class _AutomationAuditPageState extends ConsumerState<AutomationAuditPage> {
  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.autoAuditTitle,
      showBack: true,
      child: FutureBuilder(
        future: ref.read(automationRepositoryProvider).listAudit(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          return ListView(
            children: items
                .map(
                  (a) => ListTile(
                    title: Text(a['action'] as String? ?? ''),
                    subtitle: Text('${a['detail']}\n${a['actorRole']} · ${a['timestamp']}'),
                    isThreeLine: true,
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}
