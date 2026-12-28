import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';

final studentDetailProvider = FutureProvider.family<StudentDetail, String>((ref, studentId) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.primaryRoleCode ?? UserRole.parent.name;
  return ref.watch(studentRepositoryProvider).getStudent(id: studentId, roleHeader: role);
});

final pendingAssignmentsProvider =
    FutureProvider.family<List<StudentDetail>, StudentAssignmentArea>((ref, area) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.primaryRoleCode ?? UserRole.administration.name;
  return ref.watch(studentRepositoryProvider).listPendingAssignments(area: area, roleHeader: role);
});

final studentRegistrationForEditProvider =
    FutureProvider.family<StudentRegistration, String>((ref, studentId) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.primaryRoleCode ?? UserRole.administration.name;
  return ref.watch(studentRepositoryProvider).getStudentRegistration(id: studentId, roleHeader: role);
});

final studentDocumentBytesProvider = FutureProvider.family<Uint8List?, String>(
  (ref, documentId) async {
    if (documentId.isEmpty) return null;
    final doc = await ref.watch(studentRepositoryProvider).getDocument(documentId);
    final content = doc['fileContent'] as String?;
    if (content == null || content.isEmpty) return null;
    return base64Decode(content);
  },
);
