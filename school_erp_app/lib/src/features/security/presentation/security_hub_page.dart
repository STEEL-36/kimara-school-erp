import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/head_security/presentation/head_security_hub_page.dart';
import 'package:school_erp_app/src/features/security_guard/presentation/security_guard_hub_page.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';

class SecurityHubPage extends ConsumerWidget {
  const SecurityHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(authSessionProvider)?.roles ?? {};
    final isHeadSecurity = roles.contains(UserRole.headSecurity) &&
        !roles.contains(UserRole.administration) &&
        !roles.contains(UserRole.superAdmin);
    if (isHeadSecurity) {
      return const HeadSecurityHubPage();
    }
    final isSecurityGuard = roles.contains(UserRole.securityGuard) &&
        !roles.contains(UserRole.administration) &&
        !roles.contains(UserRole.superAdmin) &&
        !roles.contains(UserRole.headSecurity);
    if (isSecurityGuard) {
      return const SecurityGuardHubPage();
    }
    return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.security);
  }
}
