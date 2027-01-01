import 'dart:async';

import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';

class ParentProvisionResult {
  const ParentProvisionResult({
    required this.status,
    this.parentUserId,
    this.email,
    this.temporaryPassword,
    this.relationship,
    this.message,
  });

  final String status;
  final String? parentUserId;
  final String? email;
  final String? temporaryPassword;
  final String? relationship;
  final String? message;

  Map<String, dynamic> toJson() => {
        'status': status,
        if (parentUserId != null) 'parentUserId': parentUserId,
        if (email != null) 'email': email,
        if (temporaryPassword != null) 'temporaryPassword': temporaryPassword,
        if (relationship != null) 'relationship': relationship,
        if (message != null) 'message': message,
      };

  bool get linkedOrCreated => status == 'linked' || status == 'created';
}

class ParentContactCandidate {
  const ParentContactCandidate({
    required this.relationship,
    this.email,
    this.phone,
    this.firstName,
    this.lastName,
  });

  final String relationship;
  final String? email;
  final String? phone;
  final String? firstName;
  final String? lastName;

  String get displayName {
    final parts = [firstName, lastName].whereType<String>().where((p) => p.trim().isNotEmpty);
    if (parts.isNotEmpty) return parts.join(' ').trim();
    return relationship;
  }
}

/// Creates or links parent portal accounts from student admission guardian data.
class ParentProvisioningService {
  ParentProvisioningService({
    required UserRepository users,
    required SchoolUserProvisioningService provisioning,
    required StudentRepository students,
    MessageDeliveryService? messageDelivery,
  })  : _users = users,
        _provisioning = provisioning,
        _students = students,
        _messageDelivery = messageDelivery;

  final UserRepository _users;
  final SchoolUserProvisioningService _provisioning;
  final StudentRepository _students;
  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  ParentContactCandidate? resolvePrimaryContact(StudentRegistration student) {
    final fatherDeceased = student.fatherLivingStatus.trim().toUpperCase() == 'DECEASED';
    final motherDeceased = student.motherLivingStatus.trim().toUpperCase() == 'DECEASED';
    final primary = (student.primaryContact ?? '').trim().toUpperCase();
    final ordered = <String>[
      if (primary == 'FATHER' || primary == 'MOTHER' || primary == 'GUARDIAN') primary,
      'FATHER',
      'MOTHER',
      'GUARDIAN',
    ];
    final seen = <String>{};
    for (final rel in ordered) {
      if (!seen.add(rel)) continue;
      if (rel == 'FATHER' && fatherDeceased) continue;
      if (rel == 'MOTHER' && motherDeceased) continue;
      final candidate = _contactForRelationship(student, rel);
      if (candidate != null && _hasUsableEmail(candidate.email)) return candidate;
    }
    return null;
  }

  Future<ParentProvisionResult> ensureParentForStudent(StudentRegistration student) async {
    final contact = resolvePrimaryContact(student);
    if (contact == null) {
      return ParentProvisionResult(
        status: 'skipped_no_email',
        message: 'No parent or guardian email on the admission record',
      );
    }

    final email = contact.email!.trim().toLowerCase();
    final existing = await _users.findByEmail(email);

    if (existing != null) {
      if (!existing.roleCodes.contains('parent')) {
        await _users.assignRole(existing.id, 'parent');
      }
      await _students.linkParentToStudent(
        parentUserId: existing.id,
        studentId: student.id,
        relationship: contact.relationship,
        phone: contact.phone,
      );
      return ParentProvisionResult(
        status: 'linked',
        parentUserId: existing.id,
        email: email,
        relationship: contact.relationship,
        message: 'Linked to existing parent account',
      );
    }

    final fullName = contact.displayName == contact.relationship
        ? 'Parent of ${student.fullName}'
        : contact.displayName;

    final provisioned = await _provisioning.provision(
      schoolId: student.schoolId,
      email: email,
      fullName: fullName,
      roleCode: 'parent',
    );

    await _students.linkParentToStudent(
      parentUserId: provisioned['userId'] as String,
      studentId: student.id,
      relationship: contact.relationship,
      phone: contact.phone,
    );

    final result = ParentProvisionResult(
      status: 'created',
      parentUserId: provisioned['userId'] as String,
      email: email,
      temporaryPassword: provisioned['temporaryPassword'] as String?,
      relationship: contact.relationship,
      message: 'Parent portal account created',
    );
    unawaited(_notifyParentAccountCreated(student: student, result: result));
    return result;
  }

  Future<void> _notifyParentAccountCreated({
    required StudentRegistration student,
    required ParentProvisionResult result,
  }) async {
    final delivery = _messageDelivery;
    final email = result.email;
    if (delivery == null || email == null || email.isEmpty) return;
    final password = result.temporaryPassword;
    final body = StringBuffer()
      ..writeln('Dear parent/guardian,')
      ..writeln()
      ..writeln('A parent portal account has been created for ${student.fullName} (${student.admissionNo}).')
      ..writeln()
      ..writeln('Sign in with:')
      ..writeln('  Guardian email: $email')
      ..writeln('  Or student admission number: ${student.admissionNo}');
    if (password != null && password.isNotEmpty) {
      body
        ..writeln('  Temporary password: $password')
        ..writeln()
        ..writeln('Please change your password after first login.');
    }
    body
      ..writeln()
      ..writeln('— School ERP');
    await delivery.send(
      schoolId: student.schoolId,
      channel: 'EMAIL',
      recipient: email,
      subject: 'Parent portal access — ${student.fullName}',
      body: body.toString(),
    );
  }

  ParentContactCandidate? _contactForRelationship(StudentRegistration student, String relationship) {
    return switch (relationship) {
      'FATHER' => ParentContactCandidate(
          relationship: 'FATHER',
          email: student.fatherEmail,
          phone: student.fatherPhone,
          firstName: student.fatherFirstName,
          lastName: student.fatherLastName,
        ),
      'MOTHER' => ParentContactCandidate(
          relationship: 'MOTHER',
          email: student.motherEmail,
          phone: student.motherPhone,
          firstName: student.motherFirstName,
          lastName: student.motherLastName,
        ),
      _ => ParentContactCandidate(
          relationship: student.guardianRelation?.trim().isNotEmpty == true
              ? student.guardianRelation!.trim().toUpperCase()
              : 'GUARDIAN',
          email: student.guardianEmail,
          phone: student.guardianPhone,
          firstName: student.guardianFirstName,
          lastName: student.guardianLastName,
        ),
    };
  }

  bool _hasUsableEmail(String? email) {
    if (email == null || email.trim().isEmpty) return false;
    return email.contains('@') && email.contains('.');
  }
}
