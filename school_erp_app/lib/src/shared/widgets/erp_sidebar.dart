import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/nav_label_l10n.dart';
import 'package:school_erp_app/src/core/navigation/favorites_provider.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';
import 'package:school_erp_app/src/shared/navigation/shell_navigation.dart';
import 'package:school_erp_app/src/features/search/presentation/global_search_palette.dart';
import 'package:school_erp_app/src/shared/widgets/branded_school_logo.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Light/dark task-based sidebar (PowerSchool Enhanced UI pattern).
class ErpSidebar extends ConsumerWidget {
  const ErpSidebar({
    super.key,
    required this.navigation,
    required this.currentPath,
    required this.onNavigate,
    required this.onSignOut,
    this.compact = false,
    this.userName,
    this.userEmail,
  });

  final ShellNavigation navigation;
  final String currentPath;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSignOut;
  final bool compact;
  final String? userName;
  final String? userEmail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = compact ? 72.0 : 268.0;
    final favorites = ref.watch(favoritesProvider);
    final primaryItems = navigation.primary.where((item) => item.route != '__more__').toList();
    final primaryRoutes = primaryItems.map((item) => item.route).toSet();
    final hasMore = navigation.primary.any((item) => item.route == '__more__');

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: context.sisSidebarBackground,
        border: Border(right: BorderSide(color: context.sisSidebarBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(compact ? 12 : 20, 20, compact ? 12 : 20, 12),
            child: compact
                ? const Center(child: BrandedSchoolLogo(size: 36, showName: false))
                : const BrandedSchoolLogo(size: 40, showWordmark: true, showName: false),
          ),
          if (!compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: OutlinedButton.icon(
                onPressed: () => showGlobalSearchPalette(context, ref),
                icon: const Icon(Icons.search, size: 18),
                label: Text(context.l10n.search),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Center(
                child: IconButton(
                  tooltip: context.l10n.searchShortcut,
                  onPressed: () => showGlobalSearchPalette(context, ref),
                  icon: const Icon(Icons.search),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                if (!compact && favorites.isNotEmpty) ...[
                  _SectionLabel(context.l10n.navFavorites),
                  for (final route in favorites)
                    _FavoriteTile(
                      route: route,
                      selected: currentPath.startsWith(route),
                      onTap: () => onNavigate(route),
                      compact: compact,
                    ),
                ],
                if (primaryItems.isNotEmpty) ...[
                  if (!compact && navigation.sections.isNotEmpty) _SectionLabel(context.l10n.navWorkspace),
                  for (final item in primaryItems)
                    _NavTile(
                      item: item,
                      selected: _isSelected(currentPath, item.route),
                      compact: compact,
                      onTap: () => onNavigate(item.route),
                    ),
                  if (hasMore && compact)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: SisTheme.radiusSm,
                        child: InkWell(
                          onTap: () => showShellMoreSheet(
                            context,
                            navigation: navigation,
                            currentPath: currentPath,
                            onNavigate: onNavigate,
                            onSignOut: () async => onSignOut(),
                          ),
                          borderRadius: SisTheme.radiusSm,
                          hoverColor: context.sisHoverFill,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Center(
                              child: Icon(Icons.apps_outlined, color: context.sisSidebarText, size: 22),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (navigation.sections.isNotEmpty) const SizedBox(height: 4),
                ],
                for (final section in navigation.sections) ...[
                  if (!compact) _SectionLabel(section.label),
                  for (final item in section.items)
                    if (!primaryRoutes.contains(item.route))
                      _NavTile(
                        item: item,
                        selected: _isSelected(currentPath, item.route),
                        compact: compact,
                        onTap: () => onNavigate(item.route),
                      ),
                ],
              ],
            ),
          ),
          if (!compact)
            Padding(
              padding: AppSpacing.pageCompact,
              child: _UserFooter(
                name: userName ?? context.l10n.user,
                email: userEmail ?? '',
                onSignOut: onSignOut,
              ),
            ),
        ],
      ),
    );
  }

  static bool _isSelected(String path, String route) {
    if (route == '__more__') return false;
    if (path == route) return true;
    if (path.startsWith('$route/')) return true;
    return false;
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 6),
      child: Text(
        localizedSectionLabel(context.l10n, label).toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: context.sisTextSecondary,
              fontSize: 11,
            ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.route,
    required this.selected,
    required this.onTap,
    required this.compact,
  });

  final String route;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    SisNavEntry? entry;
    for (final e in sisNavigationCatalog) {
      if (route.startsWith(e.route)) {
        entry = e;
        break;
      }
    }
    return _NavTile(
      item: ShellNavItem(
        label: entry?.label ?? 'Favorite',
        icon: entry?.icon ?? Icons.star_outline,
        selectedIcon: entry?.icon ?? Icons.star,
        route: route,
      ),
      selected: selected,
      compact: compact,
      onTap: onTap,
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final ShellNavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? context.sisHighlightFill : Colors.transparent;
    final iconColor = selected ? context.sisSidebarAccent : context.sisSidebarText;
    final labelColor = selected ? context.sisSidebarTextActive : context.sisSidebarText;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: bg,
        borderRadius: SisTheme.radiusSm,
        child: InkWell(
          onTap: onTap,
          borderRadius: SisTheme.radiusSm,
          hoverColor: context.sisHoverFill,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12, vertical: 10),
            child: compact
                ? Center(child: Icon(selected ? item.selectedIcon : item.icon, color: iconColor, size: 22))
                : Row(
                    children: [
                      Icon(selected ? item.selectedIcon : item.icon, color: iconColor, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localizedNavLabel(context.l10n, item.label),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: labelColor,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _UserFooter extends StatelessWidget {
  const _UserFooter({required this.name, required this.email, required this.onSignOut});

  final String name;
  final String email;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.sisHoverFill,
        borderRadius: SisTheme.radiusMd,
        border: Border.all(color: context.sisBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: context.sisPrimaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: context.sisOnPrimaryContainer,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.sisTextPrimary,
                      ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.sisTextSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.signOut,
            onPressed: onSignOut,
            icon: Icon(Icons.logout, size: 18, color: context.sisTextSecondary),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

void showShellMoreSheet(
  BuildContext context, {
  required ShellNavigation navigation,
  required String currentPath,
  required ValueChanged<String> onNavigate,
  Future<void> Function()? onSignOut,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, controller) {
          return ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Text(context.l10n.allModules, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              for (final section in navigation.sections) ...[
                Text(
                  localizedSectionLabel(ctx.l10n, section.label),
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: Theme.of(ctx).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final item in section.items)
                  ListTile(
                    leading: Icon(item.icon, color: Theme.of(ctx).colorScheme.primary),
                    title: Text(localizedNavLabel(ctx.l10n, item.label)),
                    selected: currentPath.startsWith(item.route),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    onTap: () {
                      Navigator.pop(ctx);
                      onNavigate(item.route);
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (onSignOut != null) ...[
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(ctx.l10n.signOut),
                  onTap: () {
                    Navigator.pop(ctx);
                    onSignOut();
                  },
                ),
              ],
            ],
          );
        },
      );
    },
  );
}
