import 'package:school_erp_server/src/auth/mysql_mfa_repository.dart';
import 'package:school_erp_server/src/auth/totp_util.dart';

/// MFA enrollment/verification (persistent when [repository] is provided).
class MfaService {
  MfaService({
    MysqlMfaRepository? repository,
    bool enforcePrivilegedMfa = false,
  })  : _repository = repository,
        _enforcePrivilegedMfa = enforcePrivilegedMfa;

  static const privilegedRoles = {
    'superAdmin',
    'chiefAccountant',
    'administration',
    'headmaster',
  };

  final MysqlMfaRepository? _repository;
  final bool _enforcePrivilegedMfa;
  final Map<String, _MfaEnrollment> _memory = {};

  bool isPolicyRequiredForRoles(Iterable<String> roleCodes) =>
      roleCodes.any(privilegedRoles.contains);

  Future<Map<String, dynamic>> policyStatus({
    required String userId,
    required Iterable<String> roleCodes,
  }) async {
    final policyRole = isPolicyRequiredForRoles(roleCodes);
    final enrollment = await _load(userId);
    final enabled = enrollment?.verified == true;
    return {
      'userId': userId,
      'mfaEnabled': enabled,
      'mfaPolicyRequired': policyRole,
      'enforcePrivilegedMfa': _enforcePrivilegedMfa && policyRole,
      'mfaEnrollmentRecommended': policyRole && !enabled,
    };
  }

  Future<Map<String, dynamic>> status(String userId) async {
    final enrollment = await _load(userId);
    return {
      'userId': userId,
      'enabled': enrollment?.verified == true,
      'method': enrollment?.method ?? 'totp',
      'pendingEnrollment': enrollment != null && enrollment.verified != true,
    };
  }

  Future<Map<String, dynamic>> beginEnrollment({required String userId, String method = 'totp'}) async {
    final secret = generateTotpSecret();
    final enrollment = _MfaEnrollment(method: method, secret: secret, verified: false);
    await _save(userId, enrollment);
    return {
      'userId': userId,
      'method': method,
      'secret': secret,
      'otpauthUrl': totpProvisioningUri(secret: secret, accountName: userId),
      'message': 'Scan with an authenticator app, then POST /api/v1/auth/mfa/verify with a code.',
    };
  }

  Future<Map<String, dynamic>> verify({
    required String userId,
    required String code,
  }) async {
    final enrollment = await _load(userId);
    if (enrollment == null) {
      return {'error': 'MFA enrollment not started'};
    }
    final valid = verifyTotpCode(secret: enrollment.secret, code: code);
    if (!valid) {
      return {'error': 'Invalid verification code'};
    }
    enrollment.verified = true;
    await _save(userId, enrollment);
    return {'status': 'verified', 'enabled': true};
  }

  Future<Map<String, dynamic>> challenge(String userId) async {
    final enrollment = await _load(userId);
    if (enrollment?.verified != true) {
      return {'required': false};
    }
    return {
      'required': true,
      'method': 'totp',
      'message': 'Submit code to POST /api/v1/auth/mfa/verify',
    };
  }

  Future<bool> isSatisfied(String userId, String? code) async {
    final enrollment = await _load(userId);
    if (enrollment?.verified != true) return true;
    if (code == null || code.isEmpty) return false;
    final result = await verify(userId: userId, code: code);
    return result.containsKey('status');
  }

  Future<_MfaEnrollment?> _load(String userId) async {
    final repo = _repository;
    if (repo != null) {
      final row = await repo.getEnrollment(userId);
      if (row == null) return null;
      return _MfaEnrollment(
        method: row['method'] as String,
        secret: row['secret'] as String,
        verified: row['verified'] as bool,
      );
    }
    return _memory[userId];
  }

  Future<void> _save(String userId, _MfaEnrollment enrollment) async {
    final repo = _repository;
    if (repo != null) {
      await repo.upsertEnrollment(
        userId: userId,
        method: enrollment.method,
        secret: enrollment.secret,
        verified: enrollment.verified,
      );
      return;
    }
    _memory[userId] = enrollment;
  }
}

class _MfaEnrollment {
  _MfaEnrollment({required this.method, required this.secret, required this.verified});
  final String method;
  final String secret;
  bool verified;
}
