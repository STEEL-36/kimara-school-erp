import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_hub_page.dart';

/// Subject teacher area root: teachers land on the dashboard; others see the module hub.
class SubjectTeacherHomePage extends ConsumerStatefulWidget {
  const SubjectTeacherHomePage({super.key});

  @override
  ConsumerState<SubjectTeacherHomePage> createState() => _SubjectTeacherHomePageState();
}

class _SubjectTeacherHomePageState extends ConsumerState<SubjectTeacherHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _redirectIfNeeded());
  }

  void _redirectIfNeeded() {
    if (!mounted) return;
    final session = ref.read(authSessionProvider);
    if (session != null && isSubjectTeacherOnly(session.roles)) {
      context.go('/subject-teacher/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (session != null && isSubjectTeacherOnly(session.roles)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const SubjectTeacherHubPage();
  }
}
