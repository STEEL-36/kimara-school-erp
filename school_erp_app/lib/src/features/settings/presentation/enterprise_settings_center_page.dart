import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/settings_section_l10n.dart';
import 'package:school_erp_app/src/config/env/app_env.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Unified settings hub — operational shortcuts for school staff; full school
/// configuration (profile, structure, branding) is platform-only.
class EnterpriseSettingsCenterPage extends ConsumerWidget {
  const EnterpriseSettingsCenterPage({super.key});

  static const _platformOnlySectionIds = {'school', 'branding'};

  static List<_SettingsSection> get _allSections => [
    _SettingsSection('school', Icons.apartment_outlined, [
      _SettingsLink('institution_setup', '/system-owner/schools'),
      _SettingsLink('school_profile', '/system-owner/schools'),
      _SettingsLink('institution_structure', '/system-owner/schools'),
      _SettingsLink('admin_console', '/school-admin'),
      _SettingsLink('staff_accounts', '/school-admin/staff-accounts'),
      _SettingsLink('data_import', '/import'),
      _SettingsLink('onboarding', '/onboarding'),
    ]),
    _SettingsSection('academic', Icons.school_outlined, [
      _SettingsLink('academic_structure', '/academic-master'),
      _SettingsLink('timetable_engine', '/academics/timetable-engine'),
      _SettingsLink('examination_setup', '/academics/examinations'),
    ]),
    _SettingsSection('finance', Icons.payments_outlined, [
      _SettingsLink('fee_structures', '/finance/invoices'),
      _SettingsLink('payment_gateway', '/finance/payments'),
    ]),
    _SettingsSection('attendance', Icons.fact_check_outlined, [
      _SettingsLink('attendance_register', '/academics/attendance/register'),
    ]),
    _SettingsSection('boarding', Icons.night_shelter_outlined, [
      _SettingsLink('boarding_ops', '/head-boarding'),
    ]),
    _SettingsSection('transport', Icons.directions_bus_outlined, [
      _SettingsLink('fleet_routes', '/head-driver'),
    ]),
    _SettingsSection('health', Icons.health_and_safety_outlined, [
      _SettingsLink('clinic_ops', '/school-nurse'),
    ]),
    _SettingsSection('communication', Icons.campaign_outlined, [
      _SettingsLink('communication_center', '/communication-center'),
    ]),
    _SettingsSection('security', Icons.shield_outlined, [
      _SettingsLink('workflow_policy', '/workflow/policy-settings'),
      _SettingsLink('compliance_center', '/audit'),
    ]),
    _SettingsSection('system', Icons.settings_suggest_outlined, [
      _SettingsLink('workflow_automation', '/workflow/policy-settings'),
      _SettingsLink('automation_rules', '/automation'),
    ]),
    _SettingsSection('branding', Icons.palette_outlined, [
      _SettingsLink('school_brand_colors', '/system-owner/schools'),
      _SettingsLink('document_branding', '/system-owner/schools'),
      _SettingsLink('school_profile', '/system-owner/schools'),
    ]),
    _SettingsSection('institution', Icons.domain_outlined, [
      _SettingsLink('institution_monitoring', '/school-admin'),
      _SettingsLink('service_health', '/ops/health'),
      _SettingsLink('api_docs', AppEnv.resolveApiPath('/api/docs')),
    ]),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isPlatformAdmin = ref.watch(authSessionProvider)?.roles.contains(UserRole.superAdmin) ?? false;
    final sections = isPlatformAdmin
        ? _allSections
        : _allSections.where((s) => !_platformOnlySectionIds.contains(s.id)).toList();

    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.settingsCenterTitle,
      subtitle: isPlatformAdmin ? l10n.soSchoolControlPanelSubtitle : l10n.setPlatformManagedSchoolsHint,
      showBack: true,
      child: ListView.separated(
        itemCount: sections.length + (isPlatformAdmin ? 0 : 1),
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
        itemBuilder: (context, index) {
          if (!isPlatformAdmin && index == 0) {
            return ErpSectionCard(
              title: l10n.setPlatformManagedSchoolsTitle,
              child: Text(
                l10n.setPlatformManagedSchoolsHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          }
          final sectionIndex = isPlatformAdmin ? index : index - 1;
          final section = sections[sectionIndex];
          return ErpSectionCard(
            title: localizedSettingsSectionTitle(l10n, section.id),
            child: FedenaModuleGrid(
              modules: section.links
                  .map(
                    (l) => (
                      label: localizedSettingsLinkTitle(l10n, l.id),
                      icon: section.icon,
                      route: l.route,
                      subtitle: localizedSettingsLinkSubtitle(l10n, l.id),
                    ),
                  )
                  .toList(),
              onModuleTap: (route) {
                if (route.startsWith('http://') || route.startsWith('https://')) {
                  _showExternalDocLink(context, route);
                  return;
                }
                if (route.startsWith('/api/') || route.startsWith('/health/') || route == '/metrics') {
                  _showExternalDocLink(context, Uri.base.resolve(route).toString());
                  return;
                }
                context.go(route);
              },
            ),
          );
        },
      ),
    );
  }
}

class _SettingsSection {
  const _SettingsSection(this.id, this.icon, this.links);
  final String id;
  final IconData icon;
  final List<_SettingsLink> links;
}

class _SettingsLink {
  const _SettingsLink(this.id, this.route);
  final String id;
  final String route;
}

void _showExternalDocLink(BuildContext context, String url) {
  final l10n = context.l10n;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.setApiDocsDialogTitle),
      content: SelectableText(url),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: url));
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.setApiDocsCopied)));
          },
          child: Text(l10n.setCopyUrl),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.setClose)),
      ],
    ),
  );
}
