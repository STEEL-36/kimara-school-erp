import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/headmaster_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/headmaster/config/headmaster_modules.dart';
import 'package:school_erp_app/src/features/headmaster/config/headmaster_support_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HeadmasterHubPage extends StatefulWidget {
  const HeadmasterHubPage({super.key, this.initialSupportExpanded = false});
  final bool initialSupportExpanded;

  @override
  State<HeadmasterHubPage> createState() => _HeadmasterHubPageState();
}

class _HeadmasterHubPageState extends State<HeadmasterHubPage> {
  late var _supportExpanded = widget.initialSupportExpanded;
  String _supportQuery = '';

  void _openSupportModule(BuildContext context, HeadmasterSupportModule module) {
    if (module.requiresStaffAccount) {
      context.push('/headmaster/support/staff/${module.id}');
      return;
    }
    context.push(module.route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final filteredSupport = HeadmasterSupportModules.all.where((m) {
      if (_supportQuery.isEmpty) return true;
      final hay =
          '${localizedHeadmasterSupportTitle(l10n, m.id)} ${localizedHeadmasterSupportSubtitle(l10n, m.id)} ${localizedHeadmasterSupportRoleLabel(l10n, m.id)} ${localizedHeadmasterSupportGroup(l10n, m.group)}'
              .toLowerCase();
      return hay.contains(_supportQuery);
    }).toList();

    return ErpPageScaffold(
      title: l10n.headmasterTitle,
      subtitle: l10n.headmasterSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ErpSectionCard(
            title: l10n.fullSchoolAccess,
            subtitle: l10n.fullSchoolAccessBody,
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings_outlined, color: scheme.primary, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.hmLeadershipSupportCounts(
                      HeadmasterModules.all.length,
                      HeadmasterSupportModules.all.length,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FedenaModuleGrid(
            title: l10n.leadershipModules,
            showTitle: true,
            useListLayout: true,
            modules: HeadmasterModules.all
                .map((m) => (
                      label: localizedHeadmasterModuleTitle(l10n, m.id),
                      icon: m.icon,
                      route: m.route,
                      subtitle: localizedHeadmasterModuleSubtitle(l10n, m.id),
                    ))
                .toList(),
            onModuleTap: (route) => context.push(route),
          ),
          const SizedBox(height: AppSpacing.lg),
          ErpSectionCard(
            title: l10n.supportModules,
            subtitle: l10n.supportModulesSubtitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  onChanged: (v) => setState(() => _supportQuery = v.trim().toLowerCase()),
                  decoration: InputDecoration(
                    hintText: l10n.searchRoleWorkspaces,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.showAllSupportModules),
                  subtitle: Text(l10n.showAllSupportModulesSubtitle),
                  value: _supportExpanded,
                  onChanged: (v) => setState(() => _supportExpanded = v),
                ),
              ],
            ),
          ),
          if (_supportExpanded) ...[
            for (final group in HeadmasterSupportModules.groups) ...[
              if (filteredSupport.any((m) => m.group == group)) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, AppSpacing.md, 0, AppSpacing.xs),
                  child: Text(
                    localizedHeadmasterSupportGroup(l10n, group),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary),
                  ),
                ),
                ...filteredSupport.where((m) => m.group == group).map(
                      (m) => Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.surfaceContainerHighest,
                            child: Icon(m.icon, size: 20),
                          ),
                          title: Text(localizedHeadmasterSupportTitle(l10n, m.id)),
                          subtitle: Text(localizedHeadmasterSupportLine(l10n, m.id)),
                          trailing: const Icon(Icons.open_in_new, size: 18),
                          onTap: () => _openSupportModule(context, m),
                        ),
                      ),
                    ),
              ],
            ],
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            FedenaModuleGrid(
              title: l10n.quickAccess,
              showTitle: true,
              useListLayout: true,
              modules: filteredSupport
                  .take(8)
                  .map((m) => (
                        label: localizedHeadmasterSupportTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedHeadmasterSupportRoleLabel(l10n, m.id),
                      ))
                  .toList(),
              onModuleTap: (route) {
                final module = HeadmasterSupportModules.all.where((m) => m.route == route).firstOrNull;
                if (module != null) {
                  _openSupportModule(context, module);
                } else {
                  context.push(route);
                }
              },
            ),
            if (filteredSupport.length > 8)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _supportExpanded = true),
                  icon: const Icon(Icons.expand_more),
                  label: Text(l10n.showAllSupportCount(filteredSupport.length)),
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
