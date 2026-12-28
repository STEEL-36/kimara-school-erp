import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_hub_page.dart';

/// Class teacher area root: teachers land on the dashboard; others see the module hub.
class ClassTeacherHomePage extends ConsumerStatefulWidget {
  const ClassTeacherHomePage({super.key});

  @override
  ConsumerState<ClassTeacherHomePage> createState() => _ClassTeacherHomePageState();
}

class _ClassTeacherHomePageState extends ConsumerState<ClassTeacherHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfNeeded());
  }

  void _redirectIfNeeded() {
    if (!mounted) return;
    final session = ref.read(authSessionProvider);
    if (session != null && isClassTeacherOnly(session.roles)) {
      context.go('/class-teacher/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (session != null && isClassTeacherOnly(session.roles)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const ClassTeacherHubPage();
  }
}
