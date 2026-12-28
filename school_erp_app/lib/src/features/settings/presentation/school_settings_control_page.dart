import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/white_label/utils/branding_asset_url.dart';
import 'package:school_erp_app/src/shared/presentation/role_workflow_kit.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

Map<String, dynamic> _jsonMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<Map<String, dynamic>> _jsonMapList(dynamic value) {
  if (value is! List) return const [];
  return [for (final item in value) if (item is Map) Map<String, dynamic>.from(item)];
}

/// School control panel — platform administers the active school (super admin).
class SchoolSettingsControlPage extends ConsumerWidget {
  const SchoolSettingsControlPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolId = ref.watch(selectedSchoolIdProvider);
    final async = ref.watch(schoolSettingsDetailProvider(schoolId));

    return ErpPageScaffold(
      title: context.l10n.soSchoolControlPanelTitle,
      subtitle: context.l10n.setInstitutionSetupSubtitle,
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
        data: (data) => _SchoolSettingsControlBody(data: data),
      ),
    );
  }
}

class _SchoolSettingsControlBody extends StatelessWidget {
  const _SchoolSettingsControlBody({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final school = _jsonMap(data['school']);
    final structure = _jsonMap(data['structure']);
    final modules = _jsonMapList(data['modules']);
    final classes = _jsonMapList(data['classes']);
    final branding = _jsonMap(
      _jsonMap(data['whiteLabel'])['branding'] ?? data['branding'],
    );
    final schoolName = RoleWorkflowKit.pick(school, ['name'], fallback: context.l10n.soSchool);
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
                    Text(
                      RoleWorkflowKit.pick(school, ['region', 'location', 'address']),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            _StatChip(icon: Icons.class_outlined, label: '${classes.length}', caption: context.l10n.soClasses),
            _StatChip(
              icon: Icons.extension_outlined,
              label: '$enabledModules/${modules.length}',
              caption: context.l10n.soErpModules,
            ),
            _StatChip(
              icon: Icons.location_on_outlined,
              label: RoleWorkflowKit.pick(school, ['region', 'location'], fallback: '—'),
              caption: context.l10n.soLocation,
            ),
          ],
        ),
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
                _ActionCard(
                  icon: Icons.badge_outlined,
                  title: context.l10n.soControlProfile,
                  subtitle: context.l10n.soControlProfileSubtitle,
                  onTap: () => context.push('/settings/institution/profile'),
                ),
                _ActionCard(
                  icon: Icons.tune_outlined,
                  title: context.l10n.soControlStructure,
                  subtitle: context.l10n.soControlStructureSubtitle,
                  onTap: () => context.push('/settings/institution/structure'),
                ),
                _ActionCard(
                  icon: Icons.palette_outlined,
                  title: context.l10n.setInstitutionLogoTitle,
                  subtitle: context.l10n.setInstitutionLogoSubtitle,
                  onTap: () => context.push('/settings/branding'),
                ),
                _ActionCard(
                  icon: Icons.manage_accounts_outlined,
                  title: context.l10n.soControlStaffAccounts,
                  subtitle: context.l10n.soControlStaffAccountsSubtitle,
                  onTap: () => context.push('/school-admin/staff-accounts'),
                ),
                _ActionCard(
                  icon: Icons.admin_panel_settings_outlined,
                  title: context.l10n.soControlSchoolAdmin,
                  subtitle: context.l10n.soControlSchoolAdminSubtitle,
                  onTap: () => context.push('/school-admin'),
                ),
                _ActionCard(
                  icon: Icons.description_outlined,
                  title: context.l10n.brandDocumentsPageTitle,
                  subtitle: context.l10n.brandDocumentsPageSubtitle,
                  onTap: () => context.push('/settings/branding/documents'),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.soStructureModules,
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
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label, required this.caption});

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

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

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
              Icon(icon, color: scheme.primary, size: 28),
              const Spacer(),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
