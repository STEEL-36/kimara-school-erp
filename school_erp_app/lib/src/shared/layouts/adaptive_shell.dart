import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/core/navigation/school_module_visibility.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/navigation/shell_navigation.dart' hide extraModuleAccessForRoles;
import 'package:school_erp_app/src/shared/widgets/erp_breadcrumbs.dart';
import 'package:school_erp_app/src/shared/widgets/erp_sidebar.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_support_banner.dart';
import 'package:school_erp_app/src/shared/widgets/erp_connection_banner.dart';
import 'package:school_erp_app/src/shared/widgets/shell_chrome.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final path = GoRouterState.of(context).uri.path;
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;

    var navigation = session != null
        ? shellNavigationForSession(session)
        : const ShellNavigation(primary: [], sections: []);
    final enabledModules = ref.watch(schoolEnabledModuleCodesProvider);
    final dedicatedRole = session != null ? primaryDedicatedStaffRole(session.roles) : null;
    // School module toggles apply to shared hubs only — not dedicated role workspaces.
    if (enabledModules.isNotEmpty && dedicatedRole == null) {
      navigation = filterShellNavigation(navigation, enabledModules);
    }

    void navigate(String route) {
      if (route == '__more__') {
        showShellMoreSheet(
          context,
          navigation: navigation,
          currentPath: path,
          onNavigate: (r) => context.go(r),
        );
        return;
      }
      context.go(route);
    }

    Future<void> signOut() async {
      await signOutSession(ref);
      if (context.mounted) context.go('/login');
    }

    if (isMobile) {
      final selectedIndex = navigation.primary.isEmpty ? 0 : shellSelectedIndex(navigation, path);
      return Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShellMobileChrome(
              userName: session?.fullName,
              onSignOut: signOut,
              onOpenModules: () => showShellMoreSheet(
                context,
                navigation: navigation,
                currentPath: path,
                onNavigate: navigate,
                onSignOut: signOut,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ErpConnectionBanner(),
                  const HeadmasterSupportBanner(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: ErpBreadcrumbs(path: path),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: navigation.primary.isEmpty
            ? null
            : NavigationBar(
          selectedIndex: selectedIndex.clamp(0, navigation.primary.length - 1),
          onDestinationSelected: (index) {
            final item = navigation.primary[index];
            if (item.route == '__more__') {
              showShellMoreSheet(
                context,
                navigation: navigation,
                currentPath: path,
                onNavigate: navigate,
                onSignOut: signOut,
              );
            } else {
              navigate(item.route);
            }
          },
          destinations: [
            for (final item in navigation.primary)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      );
    }

    final sidebarCompact = isTablet;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpSidebar(
          navigation: navigation,
          currentPath: path,
          onNavigate: navigate,
          onSignOut: signOut,
          compact: sidebarCompact,
          userName: session?.fullName,
          userEmail: session?.email,
        ),
        Expanded(
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShellTopChrome(compact: sidebarCompact),
                const ErpConnectionBanner(),
                const HeadmasterSupportBanner(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(sidebarCompact ? 16 : 24, 0, 24, 0),
                          child: ErpBreadcrumbs(path: path),
                        ),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
