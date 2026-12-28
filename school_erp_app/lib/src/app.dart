import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/config/router/app_router.dart';
import 'package:school_erp_app/src/core/l10n/locale_provider.dart';
import 'package:school_erp_app/src/features/search/presentation/global_search_palette.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/features/white_label/widgets/branding_favicon_listener.dart';
import 'package:school_erp_app/src/shared/widgets/route_transition_shell.dart';
import 'package:school_erp_app/src/theme/theme_mode_provider.dart';

class SchoolErpApp extends ConsumerWidget {
  const SchoolErpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final title = ref.watch(brandedAppTitleProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: title,
      debugShowCheckedModeBanner: false,
      theme: ref.watch(brandedLightThemeProvider),
      darkTheme: ref.watch(brandedDarkThemeProvider),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => BrandingFaviconListener(
        child: Consumer(
          builder: (context, ref, _) => GlobalSearchPaletteHost(
            child: ResponsiveBreakpoints.builder(
              child: RouteTransitionShell(child: child),
              breakpoints: const [
                Breakpoint(start: 0, end: 599, name: MOBILE),
                Breakpoint(start: 600, end: 1023, name: TABLET),
                Breakpoint(start: 1024, end: 1920, name: DESKTOP),
                Breakpoint(start: 1921, end: double.infinity, name: '4K'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
