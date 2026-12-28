import 'package:school_erp_server/src/config/security_config.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:dotenv/dotenv.dart';

/// Historical weekly KPI trends from MySQL (no synthetic data).
class AnalyticsTrendsRepository {
  AnalyticsTrendsRepository(this._env);

  final DotEnv _env;

  bool get _enabled => SecurityConfig.useMysql(_env);

  Future<List<Map<String, dynamic>>> enrollmentWeekly(String schoolId) async {
    if (!_enabled) return [];
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT DATE_FORMAT(MIN(created_at), '%d/%m') AS label, COUNT(*) AS value
      FROM students
      WHERE school_id = :schoolId AND created_at >= DATE_SUB(NOW(), INTERVAL 6 WEEK)
      GROUP BY YEARWEEK(created_at)
      ORDER BY YEARWEEK(created_at)
      LIMIT 6
      ''',
      {'schoolId': schoolId},
    );
    return _mapRows(result);
  }

  Future<List<Map<String, dynamic>>> feeCollectionWeekly(String schoolId) async {
    if (!_enabled) return [];
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT DATE_FORMAT(MIN(p.paid_at), '%d/%m') AS label, COALESCE(SUM(p.amount), 0) AS value
      FROM payments p
      JOIN invoices i ON i.id = p.invoice_id
      JOIN students s ON s.id = i.student_id
      WHERE s.school_id = :schoolId AND p.paid_at >= DATE_SUB(NOW(), INTERVAL 6 WEEK)
      GROUP BY YEARWEEK(p.paid_at)
      ORDER BY YEARWEEK(p.paid_at)
      LIMIT 6
      ''',
      {'schoolId': schoolId},
    );
    return _mapRows(result);
  }

  Future<List<Map<String, dynamic>>> attendanceWeekly(String schoolId) async {
    if (!_enabled) return [];
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT DATE_FORMAT(MIN(ar.school_date), '%d/%m') AS label,
             ROUND(100.0 * SUM(CASE WHEN ar.status IN ('PRESENT', 'LATE') THEN 1 ELSE 0 END)
                   / NULLIF(COUNT(*), 0), 1) AS value
      FROM attendance_records ar
      JOIN students s ON s.id = ar.student_id
      WHERE s.school_id = :schoolId AND ar.school_date >= DATE_SUB(CURDATE(), INTERVAL 6 WEEK)
      GROUP BY YEARWEEK(ar.school_date)
      ORDER BY YEARWEEK(ar.school_date)
      LIMIT 6
      ''',
      {'schoolId': schoolId},
    );
    return _mapRows(result);
  }

  Future<List<Map<String, dynamic>>> academicPerformanceWeekly(String schoolId) async {
    if (!_enabled) return [];
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT DATE_FORMAT(MIN(ar.created_at), '%d/%m') AS label,
             ROUND(AVG(
               CASE WHEN je.score IS NOT NULL AND je.max_score > 0
                    THEN 100.0 * je.score / je.max_score ELSE NULL END
             ), 1) AS value
      FROM academic_records ar
      CROSS JOIN JSON_TABLE(
        ar.payload_json, '\$.entries[*]'
        COLUMNS (
          score DECIMAL(10, 2) PATH '\$.score',
          max_score DECIMAL(10, 2) PATH '\$.maxScore'
        )
      ) AS je
      WHERE ar.school_id = :schoolId
        AND ar.record_type = 'MARK_SHEET'
        AND ar.created_at >= DATE_SUB(NOW(), INTERVAL 6 WEEK)
      GROUP BY YEARWEEK(ar.created_at)
      ORDER BY YEARWEEK(ar.created_at)
      LIMIT 6
      ''',
      {'schoolId': schoolId},
    );
    return _mapRows(result);
  }

  Future<double?> enrollmentGrowthPercent(String schoolId) async {
    if (!_enabled) return null;
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT
        SUM(CASE WHEN created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) AS current_month,
        SUM(CASE WHEN created_at >= DATE_SUB(NOW(), INTERVAL 60 DAY)
                  AND created_at < DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) AS prior_month
      FROM students WHERE school_id = :schoolId
      ''',
      {'schoolId': schoolId},
    );
    if (result.rows.isEmpty) return null;
    final row = result.rows.first.assoc();
    final current = _asInt(row['current_month']);
    final prior = _asInt(row['prior_month']);
    if (prior == 0) return current > 0 ? 100.0 : 0.0;
    return double.parse((((current - prior) / prior) * 100).toStringAsFixed(1));
  }

  List<Map<String, dynamic>> _mapRows(dynamic result) {
    return [
      for (final row in result.rows)
        {
          'label': row.assoc()['label']?.toString() ?? '',
          'value': _asNum(row.assoc()['value']),
        },
    ];
  }

  int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }

  num _asNum(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse('$v') ?? 0;
  }
}
