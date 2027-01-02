import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/rodsms_client.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';

class ParentProvisionResult {
  const ParentProvisionResult({
    required this.status,
    this.parentUserId,
    this.email,
    this.phone,
    this.admissionNo,
    this.temporaryPassword,
    this.relationship,
    this.message,
  });

  final String status;
  final String? parentUserId;
  final String? email;
  final String? phone;
  final String? admissionNo;
  final String? temporaryPassword;
  final String? relationship;
  final String? message;

  Map<String, dynamic> toJson() => {
        'status': status,
        if (parentUserId != null) 'parentUserId': parentUserId,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (admissionNo != null) 'admissionNo': admissionNo,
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

  static const _syntheticDomain = '@parent.kimara.local';

  final UserRepository _users;
  final SchoolUserProvisioningService _provisioning;
  final StudentRepository _students;
  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  ParentContactCandidate? resolvePrimaryContact(StudentRegistration student) {
    final ordered = _orderedLivingCandidates(student);
    // Prefer living primary contact with usable email, else fall back to living contact with phone.
    for (final candidate in ordered) {
      if (_hasUsableEmail(candidate.email)) return candidate;
    }
    for (final candidate in ordered) {
      if (_hasUsablePhone(candidate.phone)) return candidate;
    }
    return null;
  }

  List<ParentContactCandidate> _orderedLivingCandidates(StudentRegistration student) {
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
    final out = <ParentContactCandidate>[];
    for (final rel in ordered) {
      if (!seen.add(rel)) continue;
      if (rel == 'FATHER' && fatherDeceased) continue;
      if (rel == 'MOTHER' && motherDeceased) continue;
      final candidate = _contactForRelationship(student, rel);
      if (candidate != null) out.add(candidate);
    }
    return out;
  }

  Future<ParentProvisionResult> ensureParentForStudent(StudentRegistration student) async {
    final contact = resolvePrimaryContact(student);
    if (contact == null) {
      return ParentProvisionResult(
        status: 'skipped_no_email',
        admissionNo: student.admissionNo,
        message: 'No parent or guardian email or phone on the admission record',
      );
    }

    final realEmail = _hasUsableEmail(contact.email) ? contact.email!.trim().toLowerCase() : null;
    final cleanPhone = _hasUsablePhone(contact.phone) ? contact.phone!.trim() : null;
    final phoneDigits = cleanPhone != null ? RodSmsClient.normalizeRecipient(cleanPhone) : '';
    final email = realEmail ?? 'parent.$phoneDigits$_syntheticDomain';
    final existing = await _users.findByEmail(email);

    if (existing != null) {
      if (!existing.roleCodes.contains('parent')) {
        await _users.assignRole(existing.id, 'parent');
      }
      await _students.linkParentToStudent(
        parentUserId: existing.id,
        studentId: student.id,
        relationship: contact.relationship,
        phone: cleanPhone,
      );
      final linkedResult = ParentProvisionResult(
        status: 'linked',
        parentUserId: existing.id,
        email: realEmail,
        phone: cleanPhone,
        admissionNo: student.admissionNo,
        relationship: contact.relationship,
        message: 'Linked to existing parent account',
      );
      await _notifyParentAccountCreated(student: student, contact: contact, result: linkedResult);
      return linkedResult;
    }

    final fullName = contact.displayName == contact.relationship
        ? 'Parent of ${student.fullName}'
        : contact.displayName;

    // Dispatch parent-tailored Email & SMS (with admission number) directly below rather than
    // generic role credentials from SchoolUserProvisioningService.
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
      phone: cleanPhone,
    );

    final result = ParentProvisionResult(
      status: 'created',
      parentUserId: provisioned['userId'] as String,
      email: realEmail,
      phone: cleanPhone,
      admissionNo: student.admissionNo,
      temporaryPassword: provisioned['temporaryPassword'] as String?,
      relationship: contact.relationship,
      message: 'Parent portal account created',
    );
    await _notifyParentAccountCreated(student: student, contact: contact, result: result);
    return result;
  }

  Future<void> _notifyParentAccountCreated({
    required StudentRegistration student,
    required ParentContactCandidate contact,
    required ParentProvisionResult result,
  }) async {
    final delivery = _messageDelivery;
    if (delivery == null) return;
    final password = result.temporaryPassword;
    final phone = (contact.phone ?? '').trim();

    if (_hasUsablePhone(phone)) {
      final smsText = (password != null && password.isNotEmpty)
          ? 'School ERP Parent (${student.fullName}): Role: parent | Admission No (Login): ${student.admissionNo} | Temp Password: $password. Sign in & change password.'
          : 'School ERP Parent: ${student.fullName} linked. Sign in with Admission No: ${student.admissionNo} and your existing password.';
      try {
        await delivery.send(
          schoolId: student.schoolId,
          channel: 'SMS',
          recipient: phone,
          subject: 'Parent Portal Access — ${student.admissionNo}',
          body: smsText,
          data: {
            'smsType': 'transactional',
            'idempotencyKey': 'parent-creds-${student.id}-${result.parentUserId ?? 'u'}',
            'admissionNo': student.admissionNo,
          },
        );
      } catch (_) {}
    }

    final realEmail = result.email;
    if (_hasUsableEmail(realEmail) && !realEmail!.endsWith(_syntheticDomain)) {
      final body = StringBuffer()
        ..writeln('Dear parent/guardian,')
        ..writeln()
        ..writeln('A parent portal account has been linked for ${student.fullName} (${student.admissionNo}).')
        ..writeln()
        ..writeln('Sign in with:')
        ..writeln('  Student admission number: ${student.admissionNo}')
        ..writeln('  Or guardian email: $realEmail');
      if (password != null && password.isNotEmpty) {
        body
          ..writeln('  Temporary password: $password')
          ..writeln()
          ..writeln('Please change your password after first login.');
      }
      body
        ..writeln()
        ..writeln('— School ERP');
      try {
        await delivery.send(
          schoolId: student.schoolId,
          channel: 'EMAIL',
          recipient: realEmail,
          subject: 'Parent portal access — ${student.fullName}',
          body: body.toString(),
        );
      } catch (_) {}
    }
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

  bool _hasUsablePhone(String? phone) {
    if (phone == null) return false;
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 9;
  }
}
