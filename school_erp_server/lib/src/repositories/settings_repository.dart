import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class SettingsRepository {
  Future<String?> get(String key);
  Future<void> upsert({
    required String key,
    required String value,
  });
}

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> _settings = {};

  @override
  Future<String?> get(String key) async => _settings[key];

  @override
  Future<void> upsert({
    required String key,
    required String value,
  }) async {
    _settings[key] = value;
  }
}

class MysqlSettingsRepository implements SettingsRepository {
  MysqlSettingsRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<String?> get(String key) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT setting_value
      FROM system_settings
      WHERE setting_key = :key
      LIMIT 1
      ''',
      {'key': key},
    );
    if (result.rows.isEmpty) return null;
    return result.rows.first.assoc()['setting_value'];
  }

  @override
  Future<void> upsert({
    required String key,
    required String value,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO system_settings (setting_key, setting_value, updated_at)
      VALUES (:key, :value, NOW())
      ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value), updated_at = NOW()
      ''',
      {
        'key': key,
        'value': value,
      },
    );
  }
}
