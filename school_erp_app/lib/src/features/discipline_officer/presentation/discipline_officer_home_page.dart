import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_hub_page.dart';

/// Discipline officer area root: officers land on the dashboard; others see the module hub.
class DisciplineOfficerHomePage extends ConsumerStatefulWidget {
  const DisciplineOfficerHomePage({super.key});

  @override
  ConsumerState<DisciplineOfficerHomePage> createState() => _DisciplineOfficerHomePageState();
}

class _DisciplineOfficerHomePageState extends ConsumerState<DisciplineOfficerHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfNeeded());
  }

  void _redirectIfNeeded() {
    if (!mounted) return;
    final session = ref.read(authSessionProvider);
    if (session != null && isDisciplineOfficerOnly(session.roles)) {
      context.go('/discipline-officer/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (session != null && isDisciplineOfficerOnly(session.roles)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const DisciplineOfficerHubPage();
  }
}
