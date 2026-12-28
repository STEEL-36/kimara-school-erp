import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/config/security_config.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';

/// Campus hierarchy within a school tenant.
class CampusRepository {
  CampusRepository(this._env);

  final DotEnv _env;

  Future<List<Map<String, dynamic>>> listForSchool(String schoolId) async {
    if (!SecurityConfig.useMysql(_env)) {
      return [
        {'id': 'main', 'schoolId': schoolId, 'name': 'Main Campus', 'isMain': true},
      ];
    }
    try {
      final conn = await MysqlDatabase.shared(_env).connection();
      final result = await conn.execute(
        'SELECT id, school_id, name, code, address, is_main FROM campuses WHERE school_id = :schoolId ORDER BY is_main DESC, name',
        {'schoolId': schoolId},
      );
      if (result.rows.isEmpty) {
        return [
          {'id': 'main-$schoolId', 'schoolId': schoolId, 'name': 'Main Campus', 'isMain': true},
        ];
      }
      return [
        for (final row in result.rows)
          {
            'id': row.assoc()['id'],
            'schoolId': row.assoc()['school_id'],
            'name': row.assoc()['name'],
            'code': row.assoc()['code'],
            'address': row.assoc()['address'],
            'isMain': row.assoc()['is_main'] == 1,
          },
      ];
    } catch (_) {
      return [
        {'id': 'main-$schoolId', 'schoolId': schoolId, 'name': 'Main Campus', 'isMain': true},
      ];
    }
  }
}
