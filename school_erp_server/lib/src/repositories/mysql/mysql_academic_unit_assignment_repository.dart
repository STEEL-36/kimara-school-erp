import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';

class MysqlAcademicUnitAssignmentRepository implements AcademicUnitAssignmentRepository {
  MysqlAcademicUnitAssignmentRepository(this._db);

  final MysqlDatabase _db;

  @override
  Future<List<String>> unitsForUser(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT academic_unit FROM user_academic_unit_assignments
      WHERE user_id = :userId AND status = 'ACTIVE'
      ORDER BY academic_unit
      ''',
      {'userId': userId},
    );
    return result.rows
        .map((r) => r.assoc()['academic_unit']?.toString() ?? '')
        .where((u) => u.isNotEmpty)
        .toList();
  }

  @override
  Future<void> assign({required String userId, required String academicUnit}) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO user_academic_unit_assignments (user_id, academic_unit, status)
      VALUES (:userId, :unit, 'ACTIVE')
      ON DUPLICATE KEY UPDATE status = 'ACTIVE', assigned_at = NOW()
      ''',
      {'userId': userId, 'unit': academicUnit},
    );
  }

  @override
  Future<void> remove({required String userId, required String academicUnit}) async {
    final conn = await _db.connection();
    await conn.execute(
      'DELETE FROM user_academic_unit_assignments WHERE user_id = :userId AND academic_unit = :unit',
      {'userId': userId, 'unit': academicUnit},
    );
  }
}
