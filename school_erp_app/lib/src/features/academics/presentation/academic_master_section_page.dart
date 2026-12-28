import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/academic_master_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/config/academic_master_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Workspace page for an Academic Master module area.
class AcademicMasterSectionPage extends StatelessWidget {
  const AcademicMasterSectionPage({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final module = AcademicMasterModules.all.firstWhere((m) => m.id == moduleId);
    final fnCount = academicMasterFunctionCount(moduleId);
    final quickLinks = academicMasterQuickLinks(moduleId);

    return ErpPageScaffold(
      title: localizedAcademicMasterModuleTitle(l10n, moduleId),
      subtitle: localizedAcademicMasterModuleSubtitle(l10n, moduleId),
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
              borderRadius: SisTheme.radiusLg,
              border: Border.all(color: context.sisBorder),
            ),
            child: Row(
              children: [
                Icon(module.icon, size: 32, color: context.sisPrimary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.amSectionWorkspaceTitle,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.sisTextSecondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.amSectionWorkspaceDesc,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.sisTextPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.amFunctionsTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.sisTextPrimary,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 1; i <= fnCount; i++)
                Chip(
                  avatar: Icon(Icons.check_circle_outline, size: 16, color: context.sisPrimary),
                  label: Text(localizedAcademicMasterFunction(l10n, moduleId, i)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.amQuickLinksTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.sisTextPrimary,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...quickLinks.map(
            (link) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: SisModuleListTile(
                label: localizedAcademicMasterQuickLinkLabel(l10n, link.labelKey),
                subtitle: localizedAcademicMasterQuickLinkLabel(l10n, link.subtitleKey),
                icon: _quickLinkIcon(moduleId, link.route),
                color: SisTheme.primary,
                onTap: () => context.go(link.route),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _quickLinkIcon(String moduleId, String route) {
    return switch (route) {
      '/students/directory' => Icons.groups_outlined,
      '/academics/pending-admissions' => Icons.how_to_reg_outlined,
      '/academics/subjects' => Icons.subject_outlined,
      '/academics/classes' => Icons.class_outlined,
      '/academics/timetable' => Icons.schedule_outlined,
      '/academics/exams' => Icons.quiz_outlined,
      '/academics/attendance/register' => Icons.fact_check_outlined,
      '/academics/attendance' => Icons.summarize_outlined,
      '/dashboard' => Icons.space_dashboard_outlined,
      _ => Icons.menu_book_outlined,
    };
  }
}
