import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/workflow/data/workflow_repository.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class WorkflowPolicySettingsPage extends ConsumerStatefulWidget {
  const WorkflowPolicySettingsPage({super.key});

  @override
  ConsumerState<WorkflowPolicySettingsPage> createState() => _WorkflowPolicySettingsPageState();
}

class _WorkflowPolicySettingsPageState extends ConsumerState<WorkflowPolicySettingsPage> {
  bool _initialized = false;
  bool _saving = false;
  bool _scanning = false;
  List<Map<String, dynamic>> _recentEvents = const [];

  final _channels = <String, bool>{};
  final _timeoutControllers = <String, TextEditingController>{};
  final _escalationControllers = <String, TextEditingController>{};

  @override
  void dispose() {
    for (final c in _timeoutControllers.values) {
      c.dispose();
    }
    for (final c in _escalationControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _initBundle(Map<String, dynamic> bundle) {
    if (_initialized) return;
    final channels = Map<String, dynamic>.from(bundle['notificationChannels'] as Map? ?? const {});
    final timeouts = Map<String, dynamic>.from(bundle['stageTimeouts'] as Map? ?? const {});
    final escalation = Map<String, dynamic>.from(bundle['escalationMatrix'] as Map? ?? const {});

    for (final e in channels.entries) {
      _channels[e.key] = e.value == true;
    }
    for (final e in timeouts.entries) {
      _timeoutControllers[e.key] = TextEditingController(text: '${e.value}');
    }
    for (final e in escalation.entries) {
      _escalationControllers[e.key] = TextEditingController(text: e.value.toString());
    }
    _initialized = true;
  }

  Future<void> _save(String role) async {
    final l10n = context.l10n;
    final timeouts = <String, int>{};
    for (final entry in _timeoutControllers.entries) {
      final parsed = int.tryParse(entry.value.text.trim());
      if (parsed == null || parsed <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowInvalidTimeout(entry.key))),
        );
        return;
      }
      timeouts[entry.key] = parsed;
    }

    final escalation = <String, String>{};
    for (final entry in _escalationControllers.entries) {
      final value = entry.value.text.trim();
      if (value.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowEscalationRoleRequired(entry.key))),
        );
        return;
      }
      escalation[entry.key] = value;
    }

    setState(() => _saving = true);
    try {
      await ref.read(workflowRepositoryProvider).updateWorkflowPolicyBundle(
            role: role,
            notificationChannels: Map<String, bool>.from(_channels),
            stageTimeouts: timeouts,
            escalationMatrix: escalation,
          );
      ref.invalidate(workflowPolicyBundleProvider(role));
      ref.invalidate(workflowTrendAnalyticsProvider((role: role, days: 7, slaHours: 48)));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowPolicyUpdated)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedWithError('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runTimeoutScan(String role) async {
    final l10n = context.l10n;
    setState(() => _scanning = true);
    try {
      final result = await ref.read(workflowRepositoryProvider).scanTimeoutEscalations(role: role);
      final count = result['count'] ?? 0;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowTimeoutScanCompleted('$count'))),
        );
      }
      await _loadEvents(role);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.workflowTimeoutScanFailed('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _loadEvents(String role) async {
    try {
      final events = await ref.read(workflowRepositoryProvider).listAutomationEvents(role: role, limit: 20);
      if (mounted) {
        setState(() => _recentEvents = events);
      }
    } catch (_) {
      // Keep screen usable even if list endpoint fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final role = (session == null || session.roles.isEmpty) ? UserRole.administration.name : session.roles.first.name;
    final isAdmin = role == UserRole.administration.name || role == UserRole.superAdmin.name;
    final bundleAsync = ref.watch(workflowPolicyBundleProvider(role));

    return ErpPageScaffold(
      title: l10n.workflowPolicyTitle,
      subtitle: l10n.workflowPolicySubtitle,
      child: !isAdmin
          ? Center(child: Text(l10n.adminRoleRequired))
          : bundleAsync.when(
                loading: () => const Column(
                  children: [
                    ErpChartSkeleton(height: 140),
                    SizedBox(height: AppSpacing.xl),
                    ErpChartSkeleton(height: 140),
                    SizedBox(height: AppSpacing.xl),
                    ErpListSkeleton(itemCount: 3),
                  ],
                ),
                error: (error, _) => Text(l10n.workflowFailedLoadPolicy('$error')),
                data: (bundle) {
                  _initBundle(bundle);
                  if (_recentEvents.isEmpty) {
                    unawaited(_loadEvents(role));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ErpSectionCard(
                        title: l10n.workflowNotificationChannels,
                        child: Column(
                          children: [
                            ..._channels.entries.map(
                              (e) => SwitchListTile(
                                title: Text(e.key),
                                value: e.value,
                                onChanged: (v) => setState(() => _channels[e.key] = v),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ErpSectionCard(
                        title: l10n.workflowStageTimeouts,
                        child: Column(
                          children: [
                            ..._timeoutControllers.entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TextField(
                                  controller: e.value,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(labelText: e.key),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ErpSectionCard(
                        title: l10n.workflowEscalationMatrix,
                        child: Column(
                          children: [
                            ..._escalationControllers.entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TextField(
                                  controller: e.value,
                                  decoration: InputDecoration(labelText: e.key),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: _saving ? null : () => _save(role),
                            child: Text(_saving ? l10n.savingLabel : l10n.workflowSavePolicy),
                          ),
                          OutlinedButton.icon(
                            onPressed: _scanning ? null : () => _runTimeoutScan(role),
                            icon: _scanning
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.play_arrow),
                            label: Text(l10n.workflowRunTimeoutScan),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _loadEvents(role),
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.workflowRefreshEvents),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ErpSectionCard(
                        title: l10n.workflowRecentEscalationEvents,
                        child: _recentEvents.isEmpty
                            ? Text(l10n.workflowNoEscalationEvents)
                            : Column(
                                children: _recentEvents
                                    .map(
                                      (e) => ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(l10n.workflowEscalationEventTitle(
                                          '${e['fromStage'] ?? '--'}',
                                          '${e['toRole'] ?? '--'}',
                                        )),
                                        subtitle: Text(
                                          l10n.workflowEscalationEventSubtitle(
                                            '${e['workflowRequestId'] ?? '--'}',
                                            '${e['reason'] ?? '--'}',
                                            '${e['createdAt'] ?? '--'}',
                                          ),
                                        ),
                                        isThreeLine: true,
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                    ],
                  );
                },
              ),
    );
  }
}
