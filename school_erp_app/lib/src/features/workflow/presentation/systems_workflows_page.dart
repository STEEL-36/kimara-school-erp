import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/catalog_label_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/navigation/role_responsibilities_catalog.dart';
import 'package:school_erp_app/src/core/navigation/system_workflows_catalog.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Interactive map of Dello ERP systems and step-by-step operational workflows.
class SystemsWorkflowsPage extends StatefulWidget {
  const SystemsWorkflowsPage({super.key, this.highlightPipelineId});

  /// Optional workflow to expand on open (e.g. `student_admission`, `employee_enrollment`).
  final String? highlightPipelineId;

  @override
  State<SystemsWorkflowsPage> createState() => _SystemsWorkflowsPageState();
}

class _SystemsWorkflowsPageState extends State<SystemsWorkflowsPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    if (widget.highlightPipelineId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tabs.animateTo(1));
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return ErpPageScaffold(
      title: l10n.admissionSystemsWorkflows,
      subtitle: l10n.workflowSystemsSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        TextButton.icon(
          onPressed: () => context.go('/workflow/requests'),
          icon: const Icon(Icons.hub_outlined, size: 18),
          label: Text(l10n.workflowMyApprovals),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.workflowHowDelloWorks,
            subtitle: l10n.workflowHowDelloWorksDesc,
            child: Row(
              children: [
                Icon(Icons.account_tree_outlined, color: scheme.primary, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.workflowCatalogCounts(
                      SystemWorkflowsCatalog.systems.length,
                      SystemWorkflowsCatalog.pipelines.length,
                      RoleResponsibilitiesCatalog.roles.length,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: l10n.systems, icon: const Icon(Icons.apps_outlined, size: 18)),
              Tab(text: l10n.workflowsTab, icon: const Icon(Icons.route_outlined, size: 18)),
              Tab(text: l10n.rolesTab, icon: const Icon(Icons.badge_outlined, size: 18)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _SystemsTab(onOpen: (route) => _go(context, route)),
                _WorkflowsTab(
                  highlightId: widget.highlightPipelineId,
                  onOpen: (route) => _go(context, route),
                ),
                _RolesTab(onOpen: (route) => _go(context, route)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, String route) {
    final path = GoRouterState.of(context).uri.path;
    if (path == route || path.startsWith('$route/')) return;
    context.go(route);
  }
}

class _SystemsTab extends StatelessWidget {
  const _SystemsTab({required this.onOpen});
  final void Function(String route) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, AppSpacing.sm, 0, AppSpacing.lg),
      children: [
        FedenaModuleGrid(
          title: l10n.erpModules,
          showTitle: true,
          useListLayout: true,
          modules: [
            for (final s in SystemWorkflowsCatalog.systems)
              (label: localizedWfSystemTitle(l10n, s.hubRoute), icon: s.icon, route: s.hubRoute, subtitle: localizedWfSystemSubtitle(l10n, s.hubRoute)),
          ],
          onModuleTap: onOpen,
        ),
      ],
    );
  }
}

class _WorkflowsTab extends StatelessWidget {
  const _WorkflowsTab({required this.onOpen, this.highlightId});
  final void Function(String route) onOpen;
  final String? highlightId;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, AppSpacing.sm, 0, AppSpacing.lg),
      children: [
        for (final pipeline in SystemWorkflowsCatalog.pipelines)
          _WorkflowPipelineCard(
            pipeline: pipeline,
            initiallyExpanded: pipeline.id == highlightId,
            onOpen: onOpen,
          ),
      ],
    );
  }
}

class _WorkflowPipelineCard extends StatelessWidget {
  const _WorkflowPipelineCard({
    required this.pipeline,
    required this.onOpen,
    this.initiallyExpanded = false,
  });

  final WorkflowPipelineDef pipeline;
  final void Function(String route) onOpen;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final accent = pipeline.color ?? scheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: CircleAvatar(
            backgroundColor: accent.withValues(alpha: 0.12),
            child: Icon(pipeline.icon, color: accent, size: 20),
          ),
          title: Text(localizedWfPipelineTitle(l10n, pipeline.id), style: Theme.of(context).textTheme.titleSmall),
          subtitle: Text(l10n.workflowPipelineSubtitle(localizedCatalogLabel(l10n, pipeline.systemLabel), pipeline.steps.length)),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          children: [
            Text(localizedWfPipelineSubtitle(l10n, pipeline.id), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.md),
            _PipelineTrack(steps: pipeline.steps, accent: accent, pipelineId: pipeline.id),
            const SizedBox(height: AppSpacing.md),
            ...pipeline.steps.map(
              (step) => _WorkflowStepTile(step: step, accent: accent, onOpen: onOpen, pipelineId: pipeline.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _PipelineTrack extends StatelessWidget {
  const _PipelineTrack({required this.steps, required this.accent, required this.pipelineId});
  final List<WorkflowStepDef> steps;
  final Color accent;
  final String pipelineId;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _TrackNode(order: steps[i].order, label: localizedWfStepTitle(context.l10n, pipelineId, steps[i].order), accent: accent, optional: steps[i].optional),
            if (i < steps.length - 1)
              Container(
                width: 24,
                height: 2,
                color: accent.withValues(alpha: 0.3),
              ),
          ],
        ],
      ),
    );
  }
}

class _TrackNode extends StatelessWidget {
  const _TrackNode({
    required this.order,
    required this.label,
    required this.accent,
    required this.optional,
  });

  final int order;
  final String label;
  final Color accent;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: optional ? Colors.transparent : accent.withValues(alpha: 0.15),
            border: Border.all(color: accent, width: optional ? 1 : 0),
          ),
          alignment: Alignment.center,
          child: Text('$order', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accent)),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 72,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

class _WorkflowStepTile extends StatelessWidget {
  const _WorkflowStepTile({
    required this.step,
    required this.accent,
    required this.onOpen,
    required this.pipelineId,
  });
  final WorkflowStepDef step;
  final Color accent;
  final void Function(String route) onOpen;
  final String pipelineId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: accent.withValues(alpha: 0.12),
        child: Text('${step.order}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: accent)),
      ),
      title: Row(
        children: [
          Expanded(child: Text(localizedWfStepTitle(l10n, pipelineId, step.order))),
          if (step.optional)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Chip(
                label: Text(l10n.optionalLabel),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (step.roleLabel != null) ...[
            const SizedBox(height: 2),
            Text(localizedWfStepRole(l10n, pipelineId, step.order), style: Theme.of(context).textTheme.labelSmall),
          ],
          const SizedBox(height: 4),
          Text(localizedWfStepDescription(l10n, pipelineId, step.order)),
        ],
      ),
      trailing: IconButton(
        tooltip: l10n.openLabel,
        icon: const Icon(Icons.open_in_new, size: 18),
        onPressed: () => onOpen(step.route),
      ),
      onTap: () => onOpen(step.route),
    );
  }
}

class _RolesTab extends StatefulWidget {
  const _RolesTab({required this.onOpen});
  final void Function(String route) onOpen;

  @override
  State<_RolesTab> createState() => _RolesTabState();
}

class _RolesTabState extends State<_RolesTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final filtered = RoleResponsibilitiesCatalog.roles.where((r) {
      if (_query.isEmpty) return true;
      final hay = '${r.title} ${r.summary} ${r.group} ${r.responsibleModules.join(' ')} ${r.keyTasks.join(' ')}'
          .toLowerCase();
      return hay.contains(_query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: l10n.workflowSearchRolesHint,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            children: [
              for (final group in RoleResponsibilitiesCatalog.groups) ...[
                if (filtered.any((r) => r.group == group)) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, AppSpacing.sm, 0, AppSpacing.xs),
                    child: Text(localizedRoleGroup(l10n, group), style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary)),
                  ),
                  for (final role in filtered.where((r) => r.group == group))
                    _RoleCard(role: role, onOpen: widget.onOpen),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role, required this.onOpen});
  final RoleResponsibilityDef role;
  final void Function(String route) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(role.icon, size: 20, color: scheme.onPrimaryContainer),
          ),
          title: Text(localizedRoleTitle(l10n, role.id), style: Theme.of(context).textTheme.titleSmall),
          subtitle: Text(localizedRoleSummary(l10n, role.id), maxLines: 2, overflow: TextOverflow.ellipsis),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          children: [
            Text(l10n.responsibleModules, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var i = 0; i < role.responsibleModules.length; i++)
                  Chip(
                    label: Text(localizedRoleModule(l10n, role.id, i + 1)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.keyTasksLabel, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            ...[
              for (var i = 0; i < role.keyTasks.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                  title: Text(localizedRoleTask(l10n, role.id, i + 1), style: Theme.of(context).textTheme.bodyMedium),
                ),
            ],
            if (role.hubRoute != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: () => onOpen(role.hubRoute!),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.workflowOpenWorkspace(localizedRoleTitle(l10n, role.id))),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
