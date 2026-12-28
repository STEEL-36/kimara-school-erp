import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/config/modules/module_tab_config.dart';
import 'package:school_erp_app/src/core/auth/module_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/presentation/erp_module_hub_page.dart';

/// Opens a module hub on one tab (Fedena sub-menu target).
class ModuleSectionPage extends ConsumerWidget {
  const ModuleSectionPage({super.key, required this.config, required this.tabIndex});

  final ModuleHubConfig config;
  final int tabIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(authSessionProvider)?.roles ?? {};
    final manage = config.summaryEndpoint == '/api/v1/notifications/summary'
        ? ModuleAccess.canManageNotifications(roles)
        : ModuleAccess.canManage(config, roles);

    return ErpModuleHubPage(
      config: config,
      initialTabIndex: tabIndex,
      enableCrud: manage,
    );
  }
}
