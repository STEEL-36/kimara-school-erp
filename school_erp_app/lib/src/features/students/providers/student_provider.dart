import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student.dart';

final studentsProvider = FutureProvider<List<Student>>((ref) async {
  final session = ref.watch(authSessionProvider);
  final role = session?.primaryRoleCode ?? UserRole.parent.name;
  final repo = ref.watch(studentRepositoryProvider);
  final all = await repo.listStudents(roleHeader: role);
  final unit = ref.watch(activeAcademicUnitProvider);
  if (unit == null || unit.isEmpty) return all;
  return all.where((s) => classNameBelongsToAcademicUnit(s.className, unit)).toList();
});
