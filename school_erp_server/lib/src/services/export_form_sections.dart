import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Builds complete export sections mirroring HR and student enrollment forms.
class ExportFormSections {
  static const emptyValue = '-';

  static FormPdfField field(String label, Object? value) {
    final text = value?.toString().trim() ?? '';
    return FormPdfField(label, text.isEmpty ? emptyValue : text);
  }

  static List<FormPdfField> fields(List<FormPdfField> items) => items;

  static String? pick(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  static List<FormPdfSection> employeeSections(
    Map<String, dynamic> e, {
    List<Map<String, dynamic>> documents = const [],
    bool includeWorkflowNotes = false,
  }) {
    final profile = e['profile'] is Map ? Map<String, dynamic>.from(e['profile'] as Map) : <String, dynamic>{};
    final summary = e['summaryCard'] is Map ? Map<String, dynamic>.from(e['summaryCard'] as Map) : <String, dynamic>{};
    final payroll = profile['payrollInfo'] is Map
        ? Map<String, dynamic>.from(profile['payrollInfo'] as Map)
        : <String, dynamic>{};
    final medical = profile['medicalInfo'] is Map
        ? Map<String, dynamic>.from(profile['medicalInfo'] as Map)
        : <String, dynamic>{};
    final academic = profile['academicInfo'] is Map
        ? Map<String, dynamic>.from(profile['academicInfo'] as Map)
        : <String, dynamic>{};
    final attendance = profile['attendanceInfo'] is Map
        ? Map<String, dynamic>.from(profile['attendanceInfo'] as Map)
        : <String, dynamic>{};
    final leaveStored = profile['leaveBalances'] is Map
        ? Map<String, dynamic>.from(profile['leaveBalances'] as Map)
        : <String, dynamic>{};
    final qualifications = (profile['qualifications'] as List? ?? [])
        .whereType<Map>()
        .map((q) => Map<String, dynamic>.from(q))
        .toList();
    final additionalRoles = (profile['additionalRoles'] as List? ?? []).map((r) => r.toString()).join(', ');
    final staffType = profile['staffType']?.toString() ?? '';
    final isTeaching = staffType == 'TEACHING';

    String leaveDays(String key) {
      final row = leaveStored[key];
      if (row is Map && row['entitled'] != null) return '${row['entitled']} days';
      final apiList = e['leaveBalances'];
      if (apiList is List) {
        for (final item in apiList) {
          if (item is Map && item['leaveType']?.toString().toUpperCase() == key.toUpperCase()) {
            return '${item['entitled']} entitled / ${item['used']} used / ${item['remaining']} remaining';
          }
        }
      }
      return emptyValue;
    }

    final sections = <FormPdfSection>[
      FormPdfSection(
        title: 'Basic information',
        fields: fields([
          field('Employee number', summary['employeeNumber'] ?? e['employeeNumber']),
          field('First name', e['firstName']),
          field('Middle name', e['middleName']),
          field('Last name', e['lastName']),
          field('Full name', summary['name'] ?? e['fullName']),
          field('Gender', e['gender']),
          field('Date of birth', e['dateOfBirth']),
          field('Nationality', profile['nationality']),
          field('Marital status', profile['maritalStatus']),
          field('National ID (NIDA)', e['nationalId']),
          field('Voter ID', profile['voterIdNumber']),
          field('Driving licence', profile['drivingLicenseNumber']),
          field('Passport number', profile['passportNumber']),
          field('TIN', e['tinNumber']),
        ]),
      ),
      FormPdfSection(
        title: 'Contact & address',
        fields: fields([
          field('Phone', summary['phone'] ?? e['phone']),
          field('Alternate phone', profile['altPhone']),
          field('Email', summary['email'] ?? e['email']),
          field('Address', e['address']),
          field('Region', profile['region']),
          field('District', profile['district']),
          field('Ward', profile['ward']),
          field('Emergency contact name', profile['emergencyContactName'] ?? e['emergencyContact']),
          field('Emergency contact phone', profile['emergencyContactPhone']),
          field('Emergency contact relationship', profile['emergencyContactRelationship']),
        ]),
      ),
      FormPdfSection(
        title: 'Employment',
        fields: fields([
          field('Staff type', _labelStaffType(staffType)),
          field('Department', summary['department'] ?? e['departmentName'] ?? e['departmentId']),
          field('Designation / position', summary['position'] ?? profile['designation'] ?? e['roleId']),
          field('System role', profile['systemRole'] ?? e['roleId']),
          field('Employment type', _labelEmploymentType(e['employmentType'])),
          field('Status', _labelStatus(summary['status'] ?? e['status'])),
          field('Hire date', summary['dateHired'] ?? e['hireDate']),
          field('Probation start', profile['probationStartDate']),
          field('Probation end', profile['probationEndDate']),
          field('Contract end', profile['contractEndDate']),
          field('Basic salary (TZS)', summary['currentSalary'] ?? e['basicSalary']),
        ]),
      ),
      FormPdfSection(
        title: 'System access',
        fields: fields([
          field('Username', profile['username']),
          field('Account status', profile['accountStatus']),
          field('Additional roles', additionalRoles),
          field('Last login', profile['lastLogin']),
          field('Linked user ID', e['userId']),
        ]),
      ),
      FormPdfSection(
        title: 'Payroll & statutory',
        fields: fields([
          field('Bank name', payroll['bankName']),
          field('Account name', payroll['accountName']),
          field('Account number', payroll['accountNumber']),
          field('Branch', payroll['branch']),
          field('Mobile money number', payroll['mobileMoneyNumber']),
          field('NSSF number', e['nssfNumber']),
          field('Pension number', e['pensionNumber']),
          field('PAYE number', payroll['payeNumber']),
        ]),
      ),
      FormPdfSection(
        title: 'Leave entitlements',
        fields: fields([
          field('Annual leave', leaveDays('annual')),
          field('Sick leave', leaveDays('sick')),
          field('Maternity leave', leaveDays('maternity')),
          field('Compassionate leave', leaveDays('compassion')),
        ]),
      ),
      if (isTeaching || academic.isNotEmpty)
        FormPdfSection(
          title: 'Academic & teaching',
          fields: fields([
            field('Teaching level', pick(academic, ['teachingLevel'])),
            field(
              'Professional registration',
              pick(academic, ['professionalRegistrationNumber', 'professionalRegistration']),
            ),
            field('Teaching licence', pick(academic, ['teachingLicenseNumber', 'teachingLicense'])),
            field(
              'Qualified subjects count',
              pick(academic, ['qualifiedSubjectCount', 'subjectCount']),
            ),
            field('Subjects assigned', pick(academic, ['subjectsAssigned', 'subjectsQualified'])),
            field('Classes assigned', pick(academic, ['classesAssigned', 'classesTaught'])),
            field(
              'Teaching experience (years)',
              pick(academic, ['teachingExperienceYears', 'yearsOfExperience']),
            ),
          ]),
        ),
      if (qualifications.isNotEmpty)
        FormPdfSection(
          title: 'Qualifications on file',
          checklist: qualifications
              .map(
                (q) =>
                    '${q['qualification'] ?? q['title'] ?? 'Qualification'} - ${q['institution'] ?? q['issuer'] ?? ''} (${q['year'] ?? q['yearAwarded'] ?? ''})',
              )
              .toList(),
        ),
      FormPdfSection(
        title: 'Medical information',
        fields: fields([
          field('Blood group', medical['bloodGroup']),
          field('Allergies', medical['allergies']),
          field('Chronic conditions', medical['chronicConditions']),
          field('Medical notes', medical['medicalNotes']),
        ]),
      ),
      FormPdfSection(
        title: 'Attendance & security',
        fields: fields([
          field('Check-in method', attendance['checkInMethod']),
          field('RFID card number', attendance['rfidCardNumber']),
          field('Fingerprint ID', attendance['fingerprintId']),
        ]),
      ),
      FormPdfSection(
        title: 'Documents on file',
        checklist: documents.isEmpty
            ? const ['No documents uploaded']
            : documents
                .map(
                  (d) =>
                      '${_employeeDocumentLabel(d['documentType']?.toString() ?? '')} - ${d['fileName'] ?? 'Uploaded'}',
                )
                .toList(),
      ),
    ];

    final loans = (e['loans'] as List? ?? []).whereType<Map>().map((l) => Map<String, dynamic>.from(l)).toList();
    if (loans.isNotEmpty) {
      sections.add(
        FormPdfSection(
          title: 'Staff loans',
          fields: loans
              .map(
                (l) => field(
                  l['loanType']?.toString() ?? 'Loan',
                  '${l['amount'] ?? ''} TZS - ${l['status'] ?? ''}',
                ),
              )
              .toList(),
        ),
      );
    }

    final promotions =
        (e['promotionHistory'] as List? ?? []).whereType<Map>().map((p) => Map<String, dynamic>.from(p)).toList();
    if (promotions.isNotEmpty) {
      sections.add(
        FormPdfSection(
          title: 'Promotion history',
          fields: promotions
              .map(
                (p) => field(
                  p['effectiveDate']?.toString() ?? 'Promotion',
                  '${p['fromRole'] ?? ''} to ${p['toRole'] ?? ''}',
                ),
              )
              .toList(),
        ),
      );
    }

    if (includeWorkflowNotes) {
      sections.add(
        FormPdfSection(
          title: 'Onboarding workflow',
          fields: fields([
            field('HR record', 'CREATED'),
            field('Documents on file', documents.isNotEmpty ? 'SUBMITTED' : 'PENDING'),
            field('System account', _labelAccountStatus(profile['accountStatus'])),
            field('Payroll setup', _payrollReady(e, payroll) ? 'READY' : 'PENDING'),
            if (isTeaching)
              field('Teaching qualifications', _teachingReady(academic, qualifications) ? 'RECORDED' : 'PENDING'),
          ]),
        ),
      );
      sections.add(
        FormPdfSection(
          title: 'Next steps',
          notes: [
            '1. HR verifies identity documents and employment contract.',
            '2. Administration provisions system login and role access.',
            '3. Finance confirms payroll bank details and statutory numbers.',
            if (isTeaching) '4. Academic office validates teaching qualifications and subject assignments.',
            '5. Employee completes induction and department orientation.',
            '',
            'This document confirms that the employee enrollment application has been received.',
            'Official onboarding is complete after HR, administration, and finance sign-off.',
          ],
        ),
      );
    }

    return sections;
  }

  static List<FormPdfSection> studentSections(
    StudentRegistration s,
    List<Map<String, dynamic>> documents, {
    bool includeWorkflowNotes = true,
  }) {
    final feeLines = s.assignedFeeCharges
        .map((c) => '${c['name'] ?? c['chargeName'] ?? 'Fee'}: ${c['amount'] ?? c['amountDue'] ?? ''} TZS')
        .toList();

    final sections = <FormPdfSection>[
      FormPdfSection(
        title: 'Admission details',
        fields: fields([
          field('Admission number', s.admissionNo),
          field('Admission date', s.admissionDate),
          field('Academic year', s.academicYear),
          field('Academic unit', s.academicUnit),
          field('Division', s.division),
          field('Class', s.className),
          field('Stream', s.streamName),
          field('Student type', _labelStudentType(s.studentType)),
          field('Boarding status', s.boardingStatus),
          field('Admission type', _labelTransfer(s.transferStatus)),
          field('Status', _labelStudentStatus(s.studentStatus)),
        ]),
      ),
      FormPdfSection(
        title: 'Student information',
        fields: fields([
          field('First name', s.firstName),
          field('Middle name', s.middleName),
          field('Last name', s.lastName),
          field('Full name', s.fullName),
          field('Gender', s.gender),
          field('Date of birth', s.dateOfBirth),
          field('Nationality', s.nationality),
          field('NIDA number', s.nidaNumber),
          field('Birth certificate no.', s.birthCertificateNo),
          field('Religion', s.religion),
          field('Blood group', s.bloodGroup),
          field('Phone', s.phone),
          field('Email', s.email),
          field('Address', s.address),
          field('Region', s.region),
          field('District', s.district),
          field('Ward', s.ward),
          field('Previous school', s.previousSchool),
          field('Previous school headmaster phone', s.previousSchoolHeadmasterPhone),
        ]),
      ),
      FormPdfSection(
        title: 'Father / guardian (father)',
        fields: fields([
          field('Full name', _personName(s.fatherFirstName, s.fatherMiddleName, s.fatherLastName)),
          field('Living status', s.fatherLivingStatus),
          field('NIDA', s.fatherNida),
          field('Phone', s.fatherPhone),
          field('Email', s.fatherEmail),
          field('Occupation', s.fatherOccupation),
        ]),
      ),
      FormPdfSection(
        title: 'Mother',
        fields: fields([
          field('Full name', _personName(s.motherFirstName, s.motherMiddleName, s.motherLastName)),
          field('Living status', s.motherLivingStatus),
          field('NIDA', s.motherNida),
          field('Phone', s.motherPhone),
          field('Email', s.motherEmail),
          field('Occupation', s.motherOccupation),
        ]),
      ),
      FormPdfSection(
        title: 'Guardian',
        fields: fields([
          field('Full name', _personName(s.guardianFirstName, s.guardianMiddleName, s.guardianLastName)),
          field('Relationship', s.guardianRelation),
          field('NIDA', s.guardianNida),
          field('Phone', s.guardianPhone),
          field('Email', s.guardianEmail),
        ]),
      ),
      FormPdfSection(
        title: 'Primary & emergency contact',
        fields: fields([
          field('Primary contact', _labelPrimaryContact(s.primaryContact)),
          field('Emergency contact name', s.emergencyContactName),
          field('Emergency contact phone', s.emergencyContactPhone),
          field('Emergency contact relationship', s.emergencyContactRelation),
        ]),
      ),
      FormPdfSection(
        title: 'Health & medical',
        fields: fields([
          field('Health notes', s.healthNotes),
          field('Medical report on file', s.medicalDocumentFileName),
          field('Clinic card on file', s.clinicCardFileName),
        ]),
      ),
      FormPdfSection(
        title: 'Transport',
        fields: fields([
          field('Transport required', s.transportRequired ? 'Yes' : 'No'),
          field('Preferred route', s.route),
          field('Preferred pickup point', s.pickupPoint),
          field('Assigned route', s.assignedTransportRoute),
          field('Assigned vehicle', s.assignedTransportVehicle),
          field('Assigned driver', s.assignedTransportDriver),
          field('Assigned pickup point', s.assignedTransportPickupPoint),
          field('Transport approval', s.transportApprovalStatus),
          field('Transport approved by', s.transportApprovedBy),
          field('Transport approved at', s.transportApprovedAt),
        ]),
      ),
      FormPdfSection(
        title: 'Boarding',
        fields: fields([
          field('Boarding approval', s.boardingApprovalStatus),
          field('Assigned dormitory', s.assignedDormitory),
          field('Assigned room', s.assignedRoom),
          field('Assigned bed', s.assignedBed),
          field('Boarding approved by', s.boardingApprovedBy),
          field('Boarding approved at', s.boardingApprovedAt),
        ]),
      ),
      FormPdfSection(
        title: 'Finance & fees',
        fields: fields([
          field('Finance approval', s.financeApprovalStatus),
          field('Finance approved by', s.financeApprovedBy),
          field('Finance approved at', s.financeApprovedAt),
        ]),
      ),
      if (feeLines.isNotEmpty)
        FormPdfSection(title: 'Assigned fee charges', checklist: feeLines)
      else
        FormPdfSection(
          title: 'Assigned fee charges',
          fields: fields([field('Fee structure', emptyValue)]),
        ),
      FormPdfSection(
        title: 'Documents submitted',
        checklist: documents.isEmpty
            ? const ['No documents on file']
            : documents
                .map(
                  (d) =>
                      '${_studentDocumentLabel(d['documentType']?.toString() ?? '')} - ${d['fileName'] ?? 'Uploaded'}',
                )
                .toList(),
      ),
      FormPdfSection(
        title: 'Enrollment workflow',
        fields: fields([
          field('Academic approval', s.academicApprovalStatus),
          field('Academic approved by', s.academicApprovedBy),
          field('Academic approved at', s.academicApprovedAt),
          field('Transport assignment', s.transportApprovalStatus),
          field('Boarding assignment', s.boardingApprovalStatus),
          field('Finance / fees', s.financeApprovalStatus),
        ]),
      ),
    ];

    if (includeWorkflowNotes) {
      sections.add(
        FormPdfSection(
          title: 'Next steps',
          notes: [
            '1. Academic office reviews class placement and approves admission.',
            if (s.transportRequired) '2. Transport office assigns route, vehicle, and pickup point.',
            if (s.studentType == 'BOARDING') '3. Boarding office assigns dormitory, room, and bed.',
            '4. Accounts office assigns fee structure and confirms enrollment.',
            '',
            'This document confirms that the admission application has been received.',
            'Official enrollment is complete after all departmental approvals.',
          ],
        ),
      );
    }

    return sections;
  }

  static String _personName(String? first, String? middle, String? last) {
    return [first, middle, last].where((p) => p != null && p.trim().isNotEmpty).join(' ').trim();
  }

  static bool _payrollReady(Map<String, dynamic> e, Map<String, dynamic> payroll) {
    final salary = e['basicSalary'];
    final bank = payroll['bankName'] ?? payroll['accountNumber'];
    return (salary != null && '$salary'.trim().isNotEmpty) || (bank != null && '$bank'.trim().isNotEmpty);
  }

  static bool _teachingReady(Map<String, dynamic> academic, List<Map<String, dynamic>> qualifications) {
    if (qualifications.isNotEmpty) return true;
    return pick(academic, ['subjectsAssigned', 'subjectsQualified', 'qualifiedSubjectCount']) != null;
  }

  static String _labelStaffType(String? type) => switch (type) {
        'TEACHING' => 'Teaching staff',
        'NON_TEACHING' => 'Non-teaching staff',
        _ => type ?? emptyValue,
      };

  static String _labelEmploymentType(Object? type) => switch (type?.toString().toUpperCase()) {
        'PERMANENT' => 'Permanent',
        'CONTRACT' => 'Contract',
        'PART_TIME' => 'Part-time',
        'INTERN' => 'Intern',
        _ => type?.toString() ?? emptyValue,
      };

  static String _labelStatus(Object? status) => switch (status?.toString().toUpperCase()) {
        'ACTIVE' => 'Active',
        'ON_LEAVE' => 'On leave',
        'SUSPENDED' => 'Suspended',
        'TERMINATED' => 'Terminated',
        _ => status?.toString() ?? emptyValue,
      };

  static String _labelAccountStatus(Object? status) => switch (status?.toString().toUpperCase()) {
        'ACTIVE' => 'Active',
        'PENDING' => 'Pending provisioning',
        'DISABLED' => 'Disabled',
        _ => status?.toString().isNotEmpty == true ? status.toString() : 'PENDING',
      };

  static String _labelStudentType(String? type) => switch (type) {
        'BOARDING' => 'Boarding',
        'DAY_SCHOLAR' => 'Day scholar',
        _ => type ?? emptyValue,
      };

  static String _labelTransfer(String? status) => switch (status) {
        'NOT_APPLICABLE' => 'New admission',
        'PENDING' => 'Transfer (pending)',
        'APPROVED' => 'Transfer (approved)',
        'REJECTED' => 'Transfer (rejected)',
        _ => status ?? emptyValue,
      };

  static String _labelStudentStatus(String? status) => switch (status) {
        'PENDING_APPROVAL' => 'Pending approval',
        'ACTIVE' => 'Active',
        _ => status ?? emptyValue,
      };

  static String _labelPrimaryContact(String? contact) => switch (contact) {
        'FATHER' => 'Father',
        'MOTHER' => 'Mother',
        'GUARDIAN' => 'Guardian',
        _ => contact ?? emptyValue,
      };

  static String _employeeDocumentLabel(String type) => switch (type) {
        'PASSPORT_PHOTO' => 'Passport photo',
        'EMPLOYMENT_CONTRACT' => 'Employment contract',
        'ACADEMIC_CERTIFICATE' => 'Academic certificate',
        _ => type.isEmpty ? 'Document' : type,
      };

  static String _studentDocumentLabel(String type) => switch (type) {
        'PASSPORT_PHOTO' => 'Student passport photo',
        'BIRTH_CERTIFICATE' => 'Birth certificate',
        'FATHER_ID' => 'Father passport / NIDA',
        'MOTHER_ID' => 'Mother passport / NIDA',
        'GUARDIAN_ID' => 'Guardian passport / NIDA',
        'TRANSFER_LETTER' => 'Transfer letter',
        'MEDICAL_REPORT' => 'Medical report',
        'CLINIC_CARD' => 'Clinic card',
        _ => type.isEmpty ? 'Document' : type,
      };
}
