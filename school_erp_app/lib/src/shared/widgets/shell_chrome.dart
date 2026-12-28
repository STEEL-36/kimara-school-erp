import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/responsive/erp_breakpoints.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/notification_center_drawer.dart';
import 'package:school_erp_app/src/features/search/presentation/global_search_field.dart';
import 'package:school_erp_app/src/features/search/presentation/global_search_palette.dart';
import 'package:school_erp_app/src/shared/widgets/academic_unit_badge.dart';
import 'package:school_erp_app/src/shared/widgets/school_badge.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';
import 'package:school_erp_app/src/shared/widgets/language_picker.dart';
import 'package:school_erp_app/src/shared/widgets/theme_mode_toggle.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Top chrome: global search + notifications (desktop / tablet).
class ShellTopChrome extends ConsumerWidget {
  const ShellTopChrome({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      elevation: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(compact ? 12 : 20, 8, compact ? 12 : 20, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4))),
        ),
        child: Row(
          children: [
            const BrandedLogoMark(size: 32),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: compact
                  ? _MobileSearchTrigger(
                      onTap: () => _openSearch(context, ref),
                    )
                  : const GlobalSearchField(compact: false),
            ),
            const SizedBox(width: AppSpacing.sm),
            const LanguagePicker(compact: true),
            const SizedBox(width: AppSpacing.sm),
            const ThemeModeToggle(),
            const SizedBox(width: AppSpacing.sm),
            SchoolBadge(compact: compact),
            const SizedBox(width: AppSpacing.sm),
            AcademicUnitBadge(compact: compact),
            const SizedBox(width: AppSpacing.sm),
            NotificationBellButton(
              onPressed: () => showNotificationDrawer(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact search + account + bell row for mobile shell.
class ShellMobileChrome extends ConsumerWidget {
  const ShellMobileChrome({
    super.key,
    this.userName,
    this.onSignOut,
    this.onOpenModules,
  });

  final String? userName;
  final Future<void> Function()? onSignOut;
  final VoidCallback? onOpenModules;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          const BrandedLogoMark(size: 28),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: _MobileSearchTrigger(onTap: () => _openSearch(context, ref))),
          const ThemeModeToggle(),
          const SchoolBadge(compact: true),
          const AcademicUnitBadge(compact: true),
          if (onOpenModules != null)
            IconButton(
              tooltip: context.l10n.allModules,
              onPressed: onOpenModules,
              icon: const Icon(Icons.apps_outlined),
            ),
          PopupMenuButton<String>(
            tooltip: context.l10n.account,
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (value) async {
              if (value == 'signout' && onSignOut != null) await onSignOut!();
            },
            itemBuilder: (ctx) => [
              if (userName != null && userName!.isNotEmpty)
                PopupMenuItem(enabled: false, child: Text(userName!)),
              PopupMenuItem(value: 'signout', child: Text(context.l10n.signOut)),
            ],
          ),
          NotificationBellButton(onPressed: () => showNotificationDrawer(context, ref)),
        ],
      ),
    );
  }
}

void _openSearch(BuildContext context, WidgetRef ref) {
  if (ErpBreakpoints.isMobile(context)) {
    showGlobalSearchSheet(context);
  } else {
    showGlobalSearchPalette(context, ref);
  }
}

class _MobileSearchTrigger extends StatelessWidget {
  const _MobileSearchTrigger({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: context.l10n.searchErp,
      child: Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.searchErp,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (!ErpBreakpoints.isMobile(context))
                  Text(ErpBreakpoints.searchShortcutLabel(), style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
