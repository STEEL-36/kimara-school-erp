import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:uuid/uuid.dart';

abstract class FeeAdjustmentsRepository {
  Future<List<Map<String, dynamic>>> list(String schoolId, {String? studentId});

  Future<Map<String, dynamic>> save({
    required String schoolId,
    required String studentId,
    required String type,
    required double amountTzs,
    required String reason,
    String status = 'ACTIVE',
  });

  Future<Map<String, dynamic>> decide({
    required String schoolId,
    required String adjustmentId,
    required bool approve,
    String? reason,
  });

  Future<double> totalForStudent(String studentId);

  void reset();
}

class InMemoryFeeAdjustmentsRepository implements FeeAdjustmentsRepository {
  InMemoryFeeAdjustmentsRepository._();
  static final shared = InMemoryFeeAdjustmentsRepository._();

  static final _adjustments = <Map<String, dynamic>>[];

  @override
  void reset() => _adjustments.clear();

  @override
  Future<double> totalForStudent(String studentId) async {
    var total = 0.0;
    for (final adj in _adjustments) {
      if (adj['studentId'] == studentId && adj['status'] == 'ACTIVE') {
        total += (adj['amountTzs'] as num?)?.toDouble() ?? 0;
      }
    }
    return total;
  }

  @override
  Future<List<Map<String, dynamic>>> list(String schoolId, {String? studentId}) async {
    return _adjustments.where((a) {
      if (a['schoolId'] != schoolId) return false;
      if (studentId != null && studentId.isNotEmpty && a['studentId'] != studentId) return false;
      return true;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> decide({
    required String schoolId,
    required String adjustmentId,
    required bool approve,
    String? reason,
  }) async {
    final idx = _adjustments.indexWhere((a) => a['schoolId'] == schoolId && a['id'] == adjustmentId);
    if (idx < 0) throw StateError('Fee adjustment not found');
    final nextStatus = approve ? 'ACTIVE' : 'REJECTED';
    final existingReason = '${_adjustments[idx]['reason'] ?? ''}';
    final updated = {
      ..._adjustments[idx],
      'status': nextStatus,
      if (!approve && reason != null && reason.trim().isNotEmpty)
        'reason': '$existingReason [Rejected: ${reason.trim()}]',
    };
    _adjustments[idx] = updated;
    return updated;
  }

  @override
  Future<Map<String, dynamic>> save({
    required String schoolId,
    required String studentId,
    required String type,
    required double amountTzs,
    required String reason,
    String status = 'ACTIVE',
  }) async {
    final record = {
      'id': 'adj-${DateTime.now().millisecondsSinceEpoch}',
      'schoolId': schoolId,
      'studentId': studentId,
      'type': type,
      'amountTzs': amountTzs,
      'reason': reason,
      'status': status,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _adjustments.insert(0, record);
    return record;
  }
}

class MysqlFeeAdjustmentsRepository implements FeeAdjustmentsRepository {
  MysqlFeeAdjustmentsRepository(this._db);

  final MysqlDatabase _db;
  static const _uuid = Uuid();

  @override
  void reset() {}

  @override
  Future<double> totalForStudent(String studentId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT COALESCE(SUM(amount_tzs), 0) AS total
      FROM fee_adjustments
      WHERE student_id = :studentId AND status = 'ACTIVE'
      ''',
      {'studentId': studentId},
    );
    return double.tryParse('${result.rows.first.assoc()['total']}') ?? 0;
  }

  @override
  Future<List<Map<String, dynamic>>> list(String schoolId, {String? studentId}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      studentId != null && studentId.isNotEmpty
          ? '''
      SELECT id, school_id AS schoolId, student_id AS studentId, adjustment_type AS type,
             amount_tzs AS amountTzs, reason, status, created_at AS createdAt
      FROM fee_adjustments
      WHERE school_id = :schoolId AND student_id = :studentId
      ORDER BY created_at DESC
      '''
          : '''
      SELECT id, school_id AS schoolId, student_id AS studentId, adjustment_type AS type,
             amount_tzs AS amountTzs, reason, status, created_at AS createdAt
      FROM fee_adjustments
      WHERE school_id = :schoolId
      ORDER BY created_at DESC
      ''',
      {
        'schoolId': schoolId,
        if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
      },
    );
    return result.rows.map((row) {
      final data = Map<String, dynamic>.from(row.assoc());
      data['amountTzs'] = double.tryParse('${data['amountTzs']}') ?? 0;
      data['createdAt'] = data['createdAt']?.toString();
      return data;
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> decide({
    required String schoolId,
    required String adjustmentId,
    required bool approve,
    String? reason,
  }) async {
    final conn = await _db.connection();
    final nextStatus = approve ? 'ACTIVE' : 'REJECTED';
    await conn.execute(
      '''
      UPDATE fee_adjustments
      SET status = :status
      WHERE id = :id AND school_id = :schoolId
      ''',
      {'id': adjustmentId, 'schoolId': schoolId, 'status': nextStatus},
    );
    final rows = await list(schoolId);
    final updated = rows.where((r) => r['id'] == adjustmentId).firstOrNull;
    if (updated == null) throw StateError('Fee adjustment not found');
    return updated;
  }

  @override
  Future<Map<String, dynamic>> save({
    required String schoolId,
    required String studentId,
    required String type,
    required double amountTzs,
    required String reason,
    String status = 'ACTIVE',
  }) async {
    final id = 'adj-${_uuid.v4()}';
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO fee_adjustments (id, school_id, student_id, adjustment_type, amount_tzs, reason, status, created_at)
      VALUES (:id, :schoolId, :studentId, :type, :amount, :reason, :status, NOW())
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'studentId': studentId,
        'type': type,
        'amount': amountTzs.toStringAsFixed(2),
        'reason': reason,
        'status': status,
      },
    );
    return {
      'id': id,
      'schoolId': schoolId,
      'studentId': studentId,
      'type': type,
      'amountTzs': amountTzs,
      'reason': reason,
      'status': status,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}

FeeAdjustmentsRepository buildFeeAdjustmentsRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlFeeAdjustmentsRepository(MysqlDatabase.shared(env));
  }
  return InMemoryFeeAdjustmentsRepository.shared;
}
