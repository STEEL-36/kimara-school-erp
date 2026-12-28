import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/system_owner/data/system_owner_repository.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_workflow_pages.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/copyable_credentials_dialog.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

Map<String, dynamic> _panelJsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Map<String, dynamic>> _panelJsonMapList(dynamic value) {
  if (value is! List) return const [];
  return [for (final item in value) if (item is Map) Map<String, dynamic>.from(item)];
}

/// Platform control panel for a single school (system owner).
class SystemOwnerSchoolControlPanelPage extends ConsumerWidget {
  const SystemOwnerSchoolControlPanelPage({super.key, required this.schoolId});

  final String schoolId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(schoolSettingsDetailProvider(schoolId));

    return ErpPageScaffold(
      title: context.l10n.soSchoolControlPanelTitle,
      subtitle: context.l10n.soSchoolControlPanelSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.soCouldNotLoadSchool,
          error: e,
          icon: Icons.dashboard_customize_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(schoolSettingsDetailProvider(schoolId)),
            child: Text(context.l10n.retry),
          ),
        ),
        data: (data) => _SchoolControlPanelBody(data: data, schoolId: schoolId),
      ),
    );
  }
}

class _SchoolControlPanelBody extends ConsumerWidget {
  const _SchoolControlPanelBody({required this.data, required this.schoolId});

  final Map<String, dynamic> data;
  final String schoolId;

  Future<void> _openInSchoolContext(BuildContext context, WidgetRef ref, String route) async {
    try {
      await switchActiveSchool(ref, schoolId);
      if (context.mounted) context.push(route);
    } catch (e) {
      if (context.mounted) {
        RoleWorkflowKit.snack(context, apiErrorMessage(e));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final school = _panelJsonMap(data['school']);
    final structure = _panelJsonMap(data['structure']);
    final modules = _panelJsonMapList(data['modules']);
    final classes = _panelJsonMapList(data['classes']);
    final branding = _panelJsonMap(
      _panelJsonMap(data['whiteLabel'])['branding'] ?? data['branding'],
    );
    final schoolName = RoleWorkflowKit.pick(school, ['name'], fallback: context.l10n.soSchool);
    final isActive = school['isActive'] != false;
    final logoUrl = resolveBrandingAssetUrl(
      (branding['logoUrl'] ?? branding['logo'] ?? '').toString(),
    );
    final enabledModules = modules.where((m) => m['enabled'] == true).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpSectionCard(
          title: schoolName,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (logoUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(logoUrl, width: 72, height: 72, fit: BoxFit.contain),
                )
              else
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.school_outlined, color: Theme.of(context).colorScheme.primary, size: 36),
                ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schoolName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      RoleWorkflowKit.pick(school, ['structureTypeLabel', 'structureType']),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Chip(
                      avatar: Icon(
                        isActive ? Icons.check_circle_outline : Icons.pause_circle_outline,
                        size: 18,
                        color: isActive ? Colors.green.shade700 : Theme.of(context).colorScheme.error,
                      ),
                      label: Text(isActive ? context.l10n.soActive : context.l10n.sahInactive),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: isActive
                    ? () => _openInSchoolContext(context, ref, '/school-admin')
                    : null,
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(context.l10n.soOpenSchoolWorkspace),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _ControlStatChip(
              icon: Icons.class_outlined,
              label: '${classes.length}',
              caption: context.l10n.soClasses,
            ),
            _ControlStatChip(
              icon: Icons.extension_outlined,
              label: '$enabledModules/${modules.length}',
              caption: context.l10n.soErpModules,
            ),
            _ControlStatChip(
              icon: Icons.location_on_outlined,
              label: RoleWorkflowKit.pick(school, ['region', 'location'], fallback: '—'),
              caption: context.l10n.soLocation,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          context.l10n.soSchoolAdministratorTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SchoolAdministratorPanel(schoolId: schoolId),
        const SizedBox(height: AppSpacing.xl),
        Text(
          context.l10n.sdQuickActions,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossCount = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 560 ? 2 : 1);
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: crossCount == 1 ? 2.8 : 1.55,
              children: [
                _ControlActionCard(
                  icon: Icons.badge_outlined,
                  title: context.l10n.soControlProfile,
                  subtitle: context.l10n.soControlProfileSubtitle,
                  onTap: () => context.push('/system-owner/schools/$schoolId/profile'),
                ),
                _ControlActionCard(
                  icon: Icons.tune_outlined,
                  title: context.l10n.soControlStructure,
                  subtitle: context.l10n.soControlStructureSubtitle,
                  onTap: () => context.push('/system-owner/schools/$schoolId/structure'),
                ),
                _ControlActionCard(
                  icon: Icons.manage_accounts_outlined,
                  title: context.l10n.soControlStaffAccounts,
                  subtitle: context.l10n.soControlStaffAccountsSubtitle,
                  onTap: isActive
                      ? () => _openInSchoolContext(context, ref, '/school-admin/staff-accounts')
                      : null,
                ),
                _ControlActionCard(
                  icon: Icons.admin_panel_settings_outlined,
                  title: context.l10n.soControlSchoolAdmin,
                  subtitle: context.l10n.soControlSchoolAdminSubtitle,
                  onTap: isActive ? () => _openInSchoolContext(context, ref, '/school-admin') : null,
                ),
                _ControlActionCard(
                  icon: Icons.palette_outlined,
                  title: context.l10n.setInstitutionLogoTitle,
                  subtitle: context.l10n.setInstitutionLogoSubtitle,
                  onTap: () => context.push('/system-owner/schools/$schoolId/profile'),
                ),
                _ControlActionCard(
                  icon: Icons.insights_outlined,
                  title: context.l10n.soControlOverview,
                  subtitle: context.l10n.soControlOverviewSubtitle,
                  onTap: () => context.push('/system-owner/schools/$schoolId/overview'),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.soControlOverview,
          subtitle: RoleWorkflowKit.pick(school, ['structureTypeLabel', 'structureType']),
          child: Column(
            children: [
              for (final entry in [
                (context.l10n.navBoarding, structure['boardingEnabled'] == true),
                (context.l10n.navTransport, structure['transportEnabled'] == true),
                (context.l10n.navHealth, structure['healthEnabled'] != false),
                (context.l10n.navDiscipline, structure['disciplineEnabled'] != false),
              ])
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.$1),
                  value: entry.$2,
                  onChanged: null,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SchoolLifecyclePanel(
          schoolId: schoolId,
          schoolName: schoolName,
          isActive: isActive,
        ),
      ],
    );
  }
}

class _ControlStatChip extends StatelessWidget {
  const _ControlStatChip({required this.icon, required this.label, required this.caption});

  final IconData icon;
  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(caption, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlActionCard extends StatelessWidget {
  const _ControlActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: onTap == null ? scheme.outline : scheme.primary, size: 28),
              const Spacer(),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onTap == null ? scheme.outline : null,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SchoolAdministratorPanel extends ConsumerStatefulWidget {
  const _SchoolAdministratorPanel({required this.schoolId});

  final String schoolId;

  @override
  ConsumerState<_SchoolAdministratorPanel> createState() => _SchoolAdministratorPanelState();
}

class _SchoolAdministratorPanelState extends ConsumerState<_SchoolAdministratorPanel> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _showCreateForm = false;
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    setState(() => _busy = true);
    try {
      final result = await ref.read(systemOwnerRepositoryProvider).resetSchoolAdministratorPassword(widget.schoolId);
      ref.invalidate(schoolAdministratorProvider(widget.schoolId));
      if (!mounted) return;
      final temp = result['temporaryPassword']?.toString();
      await showCopyableCredentialsDialog(
        context: context,
        title: context.l10n.soResetAdminPassword,
        message: context.l10n.soAdminPasswordReset,
        temporaryPassword: temp,
      );
    } catch (e) {
      if (mounted) RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _assignAdministrator() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty) {
      RoleWorkflowKit.snack(context, context.l10n.requiredField);
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      RoleWorkflowKit.snack(context, context.l10n.ssaValidEmailRequired);
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await ref.read(systemOwnerRepositoryProvider).provisionSchoolAdministrator(
            widget.schoolId,
            email: email,
            fullName: name,
          );
      ref.invalidate(schoolAdministratorProvider(widget.schoolId));
      if (!mounted) return;
      setState(() => _showCreateForm = false);
      final temp = result['temporaryPassword']?.toString();
      if (temp != null && temp.isNotEmpty) {
        await showCopyableCredentialsDialog(
          context: context,
          title: context.l10n.soSchoolAdministratorTitle,
          message: context.l10n.soAdminAssigned,
          email: email,
          temporaryPassword: temp,
        );
      } else {
        RoleWorkflowKit.snack(context, context.l10n.soAdminAssigned);
      }
    } catch (e) {
      if (mounted) RoleWorkflowKit.snack(context, apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminAsync = ref.watch(schoolAdministratorProvider(widget.schoolId));

    return ErpSectionCard(
      title: context.l10n.soSchoolAdministratorTitle,
      subtitle: context.l10n.soSchoolAdministratorSubtitle,
      child: adminAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text(apiErrorMessage(e)),
        data: (admin) {
          if (admin != null && !_showCreateForm) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(admin['fullName']?.toString() ?? ''),
                  subtitle: Text(admin['email']?.toString() ?? ''),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _resetPassword,
                      icon: const Icon(Icons.lock_reset_outlined, size: 18),
                      label: Text(context.l10n.soResetAdminPassword),
                    ),
                  ],
                ),
              ],
            );
          }

          if (!_showCreateForm) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.l10n.soNoSchoolAdministrator),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _busy ? null : () => setState(() => _showCreateForm = true),
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(context.l10n.soCreateSchoolAdministrator),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: context.l10n.soAdminFullName),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: context.l10n.soAdminEmail),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  TextButton(
                    onPressed: _busy ? null : () => setState(() => _showCreateForm = false),
                    child: Text(context.l10n.cancel),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: _busy ? null : _assignAdministrator,
                    child: Text(context.l10n.soCreateSchoolAdministrator),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
