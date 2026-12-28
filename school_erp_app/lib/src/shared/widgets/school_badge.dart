import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Active school chip with optional switcher (multi-school deployment).
class SchoolBadge extends ConsumerWidget {
  const SchoolBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (DeploymentConfig.singleInstitution) return const SizedBox.shrink();

    final session = ref.watch(authSessionProvider);
    if (session == null) return const SizedBox.shrink();

    // Platform chrome is KIMARA — only show a school chip when the user is
    // actively working inside a school tenant (not on platform-owner views).
    final activeSchoolId = session.activeSchoolId.trim();
    final schoolIds = session.schoolIds.where((id) => id.isNotEmpty).toList();
    if (activeSchoolId.isEmpty || schoolIds.isEmpty) {
      return const SizedBox.shrink();
    }

    final schoolName = ref.watch(selectedSchoolNameProvider).trim();
    if (schoolName.isEmpty ||
        schoolName == DeploymentConfig.systemName ||
        schoolName == DeploymentConfig.systemShortName) {
      return const SizedBox.shrink();
    }

    final schoolNamesAsync = ref.watch(accessibleSchoolNamesProvider);
    final schoolNames = schoolNamesAsync.valueOrNull ?? const <String, String>{};
    final scheme = Theme.of(context).colorScheme;
    final canSwitch = session.canSwitchSchool;

    Widget chip({required String label}) {
      return Chip(
        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
        avatar: Icon(Icons.domain_outlined, size: compact ? 16 : 18, color: scheme.primary),
        label: Text(
          compact ? _shortLabel(label) : label,
          style: Theme.of(context).textTheme.labelMedium,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: scheme.secondaryContainer.withValues(alpha: 0.35),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      );
    }

    if (!canSwitch || schoolIds.length < 2) {
      return Tooltip(
        message: 'Active school: $schoolName',
        child: chip(label: schoolName),
      );
    }

    return PopupMenuButton<String>(
      tooltip: context.l10n.switchSchool,
      onSelected: (schoolId) async {
        try {
          await switchActiveSchool(ref, schoolId);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.couldNotSwitchSchool('$e'))),
            );
          }
        }
      },
      itemBuilder: (_) => [
        for (final schoolId in schoolIds)
          PopupMenuItem<String>(
            value: schoolId,
            child: Text(schoolNames[schoolId] ?? schoolId),
          ),
      ],
      child: chip(label: schoolName),
    );
  }

  String _shortLabel(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length <= 2) return name;
    return words.take(2).join(' ');
  }
}
