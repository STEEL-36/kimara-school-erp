import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/role_aliases.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Shows active academic unit; optional LOWER ↔ SECONDARY switch (not multi-school).
class AcademicUnitBadge extends ConsumerWidget {
  const AcademicUnitBadge({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    if (session == null || !DeploymentConfig.singleInstitution) {
      return const SizedBox.shrink();
    }
    if (!session.roles.any(isAcademicUnitScopedRole)) {
      return const SizedBox.shrink();
    }

    final unit = ref.watch(activeAcademicUnitProvider);
    final label = ref.watch(academicUnitLabelProvider);
    final scheme = Theme.of(context).colorScheme;
    final canSwitch = session.canSwitchAcademicUnit;

    Widget chip({required String chipLabel, IconData? icon}) {
      return Chip(
        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
        avatar: Icon(
          icon ?? (unit == 'SECONDARY' ? Icons.school_outlined : Icons.child_care_outlined),
          size: compact ? 16 : 18,
          color: scheme.primary,
        ),
        label: Text(chipLabel, style: Theme.of(context).textTheme.labelMedium),
        backgroundColor: scheme.primaryContainer.withValues(alpha: 0.35),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      );
    }

    if (!canSwitch) {
      if (unit == null || unit.isEmpty || label.isEmpty) return const SizedBox.shrink();
      return Tooltip(message: '${context.l10n.academicUnit}: $label', child: chip(chipLabel: compact ? unit : label));
    }

    final displayUnit = unit ?? 'LOWER';
    final displayLabel = unit == null
        ? context.l10n.selectUnit
        : (compact ? displayUnit : (label.isNotEmpty ? label : displayUnit));

    return PopupMenuButton<String>(
      tooltip: context.l10n.switchAcademicUnit,
      onSelected: (value) async {
        try {
          await switchActiveAcademicUnit(ref, value);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.couldNotSwitchUnit('$e'))),
            );
          }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'LOWER', child: Text(context.l10n.lowerSchool)),
        PopupMenuItem(value: 'SECONDARY', child: Text(context.l10n.secondarySchool)),
      ],
      child: chip(
        chipLabel: displayLabel,
        icon: displayUnit == 'SECONDARY' ? Icons.school_outlined : Icons.child_care_outlined,
      ),
    );
  }
}
