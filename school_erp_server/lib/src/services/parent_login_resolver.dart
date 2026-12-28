import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';

/// Resolves parent/staff login identifiers to user accounts.
abstract final class ParentLoginResolver {
  static bool looksLikeEmail(String value) {
    final trimmed = value.trim();
    return trimmed.contains('@') && trimmed.contains('.');
  }

  static Future<AuthUser?> resolveUser({
    required UserRepository users,
    required StudentRepository students,
    required String identifier,
  }) async {
    final trimmed = identifier.trim();
    if (trimmed.isEmpty) return null;

    if (looksLikeEmail(trimmed)) {
      return users.findByEmail(trimmed);
    }

    final parentUserId = await students.findParentUserIdByAdmissionNo(trimmed);
    if (parentUserId == null || parentUserId.isEmpty) return null;
    return users.findById(parentUserId);
  }
}
