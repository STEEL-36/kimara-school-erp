import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/domain/school_structure.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Shows active school structure and enabled modules on dashboards.
class SchoolStructureBanner extends ConsumerWidget {
  const SchoolStructureBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final structure = ref.watch(schoolStructureProvider);
    final branding = ref.watch(schoolBrandingProvider);
    final schoolName = ref.watch(brandedSchoolDisplayNameProvider);
    final deployment = ref.watch(schoolDeploymentInfoProvider);
    final modules = ref.watch(schoolEnabledModuleCodesProvider);
    final levels = ref.watch(enabledAcademicLevelsProvider);

    if (structure == null && modules.isEmpty && branding == null && schoolName.isEmpty) {
      return const SizedBox.shrink();
    }

    final enabledLabels = _enabledFeatureLabels(structure, modules);
    final subtitle = [
      schoolName.isNotEmpty ? schoolName : structure?.structureTypeLabel,
      if (deployment != null) deployment.deploymentTypeLabel,
      if (branding?.domain.isNotEmpty == true) branding!.domain,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return ErpSectionCard(
      title: context.l10n.schoolStructure,
      subtitle: subtitle.isEmpty ? context.l10n.configuredInstitution : subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (levels.isNotEmpty) ...[
            Text(context.l10n.academicLevelsCount(levels.length), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: levels.take(8).map((l) => Chip(label: Text(l.className), visualDensity: VisualDensity.compact)).toList(),
            ),
            if (levels.length > 8)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(context.l10n.moreCount(levels.length - 8), style: Theme.of(context).textTheme.bodySmall),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (enabledLabels.isNotEmpty) ...[
            Text(context.l10n.enabledModules, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: enabledLabels.map((l) => Chip(label: Text(l), visualDensity: VisualDensity.compact)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<String> _enabledFeatureLabels(SchoolStructure? structure, Set<String> modules) {
    final labels = <String>[];
    if (structure?.boardingEnabled == true || modules.contains('boarding')) labels.add('Boarding');
    if (structure?.healthEnabled == true || modules.contains('health')) labels.add('Health');
    if (structure?.securityEnabled == true || modules.contains('security')) labels.add('Security');
    if (structure?.transportEnabled == true || modules.contains('transport')) labels.add('Transport');
    if (structure?.disciplineEnabled == true || modules.contains('discipline')) labels.add('Discipline');
    if (structure?.libraryEnabled == true || modules.contains('library')) labels.add('Library');
    return labels;
  }
}
