import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_360_repository.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';

final student360Provider = FutureProvider.family<Student360Snapshot, String>((ref, studentId) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.primaryRoleCode ?? UserRole.administration.name;
  final detail = await ref.watch(studentDetailProvider(studentId).future);
  final repo = ref.watch(student360RepositoryProvider);
  return repo.load(
    studentId: studentId,
    studentName: detail.fullName,
    roleHeader: role,
    className: detail.className,
    streamName: detail.streamName,
  );
});
