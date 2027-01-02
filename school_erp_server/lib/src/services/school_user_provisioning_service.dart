import 'dart:math';

import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/auth/password_policy.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';

import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';

/// Creates school-scoped login accounts with optional temporary passwords.
class SchoolUserProvisioningService {
  SchoolUserProvisioningService({
    required UserRepository users,
    required UserSchoolMembershipRepository memberships,
    AcademicUnitAssignmentRepository? unitAssignments,
  })  : _users = users,
        _memberships = memberships,
        _unitAssignments = unitAssignments;

  final UserRepository _users;
  final UserSchoolMembershipRepository _memberships;
  final AcademicUnitAssignmentRepository? _unitAssignments;
  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  Future<void> validateNewAccount({
    required String email,
    String? temporaryPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) throw ArgumentError('Email is required');
    if (await _users.findByEmail(normalizedEmail) != null) {
      throw ArgumentError('A user with this email already exists');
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
    required String roleCode,
    String? temporaryPassword,
    String? phone,
    List<String>? roles,
  }) async {
    await validateNewAccount(email: email, temporaryPassword: temporaryPassword);

    final normalizedEmail = email.trim().toLowerCase();
    final name = fullName.trim();
    if (name.isEmpty) throw ArgumentError('Full name is required');
    if (roleCode.trim().isEmpty) throw ArgumentError('Role is required');

    var password = (temporaryPassword ?? '').trim();
    if (password.isEmpty) password = _generateTemporaryPassword();

    final userId = 'usr-${DateTime.now().millisecondsSinceEpoch}';
    await _users.createUser(
      id: userId,
      email: normalizedEmail,
      fullName: name,
      passwordHash: PasswordHasher.hash(password),
      mustChangePassword: true,
    );
    await _users.assignRole(userId, roleCode);
    await _memberships.addMembership(userId: userId, schoolId: schoolId);
    await _assignAcademicUnitIfNeeded(userId, roleCode);

    final effectiveRoles = (roles != null && roles.isNotEmpty) ? roles : [roleCode];
    final roleDisplay = effectiveRoles.join(', ');

    await _sendCredentialsEmail(
      schoolId: schoolId,
      email: normalizedEmail,
      fullName: name,
      password: password,
      roleCode: roleDisplay,
    );

    final cleanPhone = (phone ?? '').trim();
    Map<String, dynamic>? smsDelivery;
    if (cleanPhone.isNotEmpty) {
      smsDelivery = await sendCredentialsSms(
        schoolId: schoolId,
        userId: userId,
        phone: cleanPhone,
        email: normalizedEmail,
        fullName: name,
        password: password,
        roleCode: roleDisplay,
      );
    }

    return {
      'userId': userId,
      'email': normalizedEmail,
      'fullName': name,
      'role': roleCode,
      if (cleanPhone.isNotEmpty) 'phone': cleanPhone,
      'mustChangePassword': true,
      'temporaryPassword': password,
      if (smsDelivery != null) 'smsDelivery': smsDelivery,
    };
  }

  /// Sends staff login credentials (email, temporary password, role) via SMS.
  Future<Map<String, dynamic>?> sendCredentialsSms({
    required String schoolId,
    required String userId,
    required String phone,
    required String email,
    required String fullName,
    required String password,
    required String roleCode,
  }) async {
    final delivery = _messageDelivery;
    final cleanPhone = phone.trim();
    if (delivery == null || cleanPhone.isEmpty) return null;
    try {
      return await delivery.send(
        schoolId: schoolId,
        channel: 'SMS',
        recipient: cleanPhone,
        subject: 'School ERP Credentials',
        body:
            'School ERP account ($fullName): Role: $roleCode | Email: $email | '
            'Temp Password: $password. Sign in & change password.',
        data: {
          'smsType': 'transactional',
          'idempotencyKey': 'staff-creds-$userId',
          'role': roleCode,
        },
      );
    } catch (e) {
      return {'status': 'FAILED', 'provider': 'sms', 'error': '$e'};
    }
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

  Future<void> _assignAcademicUnitIfNeeded(String userId, String roleCode) async {
    final units = _unitAssignments;
    if (units == null) return;
    final code = roleCode.toLowerCase();
    final isAcademic = code.contains('headmaster') ||
        code.contains('academicmaster') ||
        code.contains('teacher') ||
        code == 'classteacher' ||
        code == 'subjectteacher' ||
        code == 'academicstaff';
    if (!isAcademic) return;
    final unit = code.contains('secondary') ? 'SECONDARY' : 'LOWER';
    await units.assign(userId: userId, academicUnit: unit);
  }

  Future<void> _sendCredentialsEmail({
    required String schoolId,
    required String email,
    required String fullName,
    required String password,
    required String roleCode,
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
          'An account with role "$roleCode" has been created for you.\n\n'
          'Temporary password: $password\n\n'
          'Sign in and change your password immediately.',
    );
  }
}
