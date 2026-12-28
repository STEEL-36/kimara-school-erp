import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_hub_page.dart';

/// HR area root: HR officers land on the dashboard tab; others see the module hub.
class HrHomePage extends ConsumerStatefulWidget {
  const HrHomePage({super.key});

  @override
  ConsumerState<HrHomePage> createState() => _HrHomePageState();
}

class _HrHomePageState extends ConsumerState<HrHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfNeeded());
  }

  void _redirectIfNeeded() {
    if (!mounted) return;
    final session = ref.read(authSessionProvider);
    if (session != null && isHrOfficerOnly(session.roles)) {
      context.go('/hr/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (session != null && isHrOfficerOnly(session.roles)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const HrHubPage();
  }
}
