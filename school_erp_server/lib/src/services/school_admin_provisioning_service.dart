import 'dart:math';

import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/auth/password_policy.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';

import 'package:school_erp_server/src/services/message_delivery_service.dart';

/// Creates the first school administrator when a tenant is onboarded.
class SchoolAdminProvisioningService {
  SchoolAdminProvisioningService({
    required UserRepository users,
    required UserSchoolMembershipRepository memberships,
  })  : _users = users,
        _memberships = memberships;

  final UserRepository _users;
  final UserSchoolMembershipRepository _memberships;
  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  static const schoolAdminRoleCode = 'administration';

  Future<void> validateForNewSchool({
    required String email,
    String? temporaryPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw ArgumentError('School administrator email is required');
    }
    final existing = await _users.findByEmail(normalizedEmail);
    if (existing != null) {
      throw ArgumentError(
        'A user with this email already exists. Use a different administrator email, '
        'or sign in with that account if the school was already created.',
      );
    }
    final password = (temporaryPassword ?? '').trim();
    if (password.isEmpty) return;
    final policy = PasswordPolicy.validate(password);
    if (!policy.valid) {
      throw ArgumentError('Temporary password does not meet policy: ${policy.errors.join(' ')}');
    }
  }

  Future<Map<String, dynamic>> provision({
    required String schoolId,
    required String email,
    required String fullName,
    String? temporaryPassword,
    String? phone,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw ArgumentError('School administrator email is required');
    }
    final name = fullName.trim();
    if (name.isEmpty) throw ArgumentError('School administrator full name is required');

    final existing = await _users.findByEmail(normalizedEmail);
    if (existing != null) {
      throw ArgumentError('A user with this email already exists');
    }

    var password = (temporaryPassword ?? '').trim();
    if (password.isEmpty) {
      password = _generateTemporaryPassword();
    } else {
      final policy = PasswordPolicy.validate(password);
      if (!policy.valid) {
        throw ArgumentError('Temporary password does not meet policy: ${policy.errors.join(' ')}');
      }
    }

    final userId = 'usr-${DateTime.now().millisecondsSinceEpoch}';
    final hash = PasswordHasher.hash(password);
    await _users.createUser(
      id: userId,
      email: normalizedEmail,
      fullName: name,
      passwordHash: hash,
      mustChangePassword: true,
    );
    await _users.assignRole(userId, schoolAdminRoleCode);
    await _memberships.addMembership(userId: userId, schoolId: schoolId);

    await _sendCredentialsEmail(
      schoolId: schoolId,
      email: normalizedEmail,
      fullName: name,
      password: password,
      roleLabel: 'school administrator',
    );
    await _sendCredentialsSms(
      schoolId: schoolId,
      userId: userId,
      phone: phone,
      email: normalizedEmail,
      fullName: name,
      password: password,
      roleCode: schoolAdminRoleCode,
    );

    return {
      'userId': userId,
      'email': normalizedEmail,
      'fullName': name,
      'role': schoolAdminRoleCode,
      if ((phone ?? '').trim().isNotEmpty) 'phone': phone!.trim(),
      'mustChangePassword': true,
      'temporaryPassword': password,
    };
  }

  /// School administrator linked to this tenant (role `administration`).
  Future<Map<String, dynamic>?> getSchoolAdministrator(String schoolId) async {
    final userIds = await _memberships.userIdsForSchool(schoolId);
    for (final userId in userIds) {
      final user = await _users.findById(userId);
      if (user == null) continue;
      if (!user.roleCodes.contains(schoolAdminRoleCode)) continue;
      return {
        'userId': user.id,
        'email': user.email,
        'fullName': user.fullName,
        'role': schoolAdminRoleCode,
        'mustChangePassword': user.mustChangePassword,
      };
    }
    return null;
  }

  /// Platform owner: issue a new temporary password; admin must change it on next login.
  Future<Map<String, dynamic>> resetSchoolAdministratorPassword(
    String schoolId, {
    String? temporaryPassword,
  }) async {
    final admin = await getSchoolAdministrator(schoolId);
    if (admin == null) {
      throw StateError('No school administrator is linked to this school');
    }

    var password = (temporaryPassword ?? '').trim();
    if (password.isEmpty) {
      password = _generateTemporaryPassword();
    } else {
      final policy = PasswordPolicy.validate(password);
      if (!policy.valid) {
        throw ArgumentError('Temporary password does not meet policy: ${policy.errors.join(' ')}');
      }
    }

    final userId = admin['userId'] as String;
    final updated = await _users.updatePasswordHash(
      userId,
      PasswordHasher.hash(password),
      clearMustChangePassword: false,
    );
    if (!updated) throw StateError('Could not reset administrator password');

    await _sendCredentialsEmail(
      schoolId: schoolId,
      email: admin['email'] as String,
      fullName: admin['fullName'] as String,
      password: password,
      roleLabel: 'school administrator',
    );

    return {
      'userId': userId,
      'email': admin['email'],
      'fullName': admin['fullName'],
      'role': schoolAdminRoleCode,
      'mustChangePassword': true,
      'temporaryPassword': password,
      'message':
          'Temporary password set. Share it securely — the administrator must choose a new password on next login.',
    };
  }

  String _generateTemporaryPassword() {
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghjkmnpqrstuvwxyz';
    const digits = '23456789';
    final random = Random.secure();
    final chars = <String>[
      upper[random.nextInt(upper.length)],
      lower[random.nextInt(lower.length)],
      digits[random.nextInt(digits.length)],
    ];
    const all = upper + lower + digits;
    while (chars.length < PasswordPolicy.minLength + 4) {
      chars.add(all[random.nextInt(all.length)]);
    }
    chars.shuffle(random);
    return chars.join();
  }

  Future<void> _sendCredentialsEmail({
    required String schoolId,
    required String email,
    required String fullName,
    required String password,
    required String roleLabel,
  }) async {
    final delivery = _messageDelivery;
    if (delivery == null) return;
    await delivery.send(
      schoolId: schoolId,
      channel: 'EMAIL',
      recipient: email,
      subject: 'Your School ERP account',
      body:
          'Hello $fullName,\n\n'
          'A $roleLabel account has been created for you.\n\n'
          'Temporary password: $password\n\n'
          'Sign in and change your password immediately.',
    );
  }

  Future<void> _sendCredentialsSms({
    required String schoolId,
    required String userId,
    required String? phone,
    required String email,
    required String fullName,
    required String password,
    required String roleCode,
  }) async {
    final delivery = _messageDelivery;
    final cleanPhone = (phone ?? '').trim();
    if (delivery == null || cleanPhone.isEmpty) return;
    try {
      await delivery.send(
        schoolId: schoolId,
        channel: 'SMS',
        recipient: cleanPhone,
        subject: 'School ERP Admin Credentials',
        body:
            'School ERP account ($fullName): Role: $roleCode | Email: $email | '
            'Temp Password: $password. Sign in & change password.',
        data: {'smsType': 'transactional', 'idempotencyKey': 'admin-creds-$userId'},
      );
    } catch (_) {}
  }
}
