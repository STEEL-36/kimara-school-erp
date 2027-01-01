import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/student_document.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/object_storage_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';
import 'package:school_erp_server/src/utils/tanzanian_nida.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/student_summary.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_admission_export.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';

class StudentAdmissionOutcome {
  const StudentAdmissionOutcome({required this.student, this.parentAccount});

  final StudentRegistration student;
  final ParentProvisionResult? parentAccount;
}

class StudentService {
  StudentService(this._repository);

  final StudentRepository _repository;
  ParentProvisioningService? _parentProvisioning;
  SchoolBrandingService? _brandingService;
  SchoolConfigRepository? _schoolConfig;
  ObjectStorageService? _objectStorage;

  void bindParentProvisioning(ParentProvisioningService service) => _parentProvisioning = service;
  void bindBrandingService(SchoolBrandingService service) => _brandingService = service;
  void bindSchoolConfig(SchoolConfigRepository service) => _schoolConfig = service;
  void bindObjectStorage(ObjectStorageService service) => _objectStorage = service;

  Future<List<StudentSummary>> listStudents({String? schoolId}) =>
      _repository.listStudents(schoolId: schoolId);

  Future<List<StudentSummary>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  }) =>
      _repository.searchStudents(schoolId: schoolId, query: query, limit: limit);

  Future<StudentRegistration?> getStudentInSchool(String id, {required String schoolId}) async {
    final student = await _repository.getStudent(id);
    if (student == null) return null;
    if (student.schoolId != schoolId) return null;
    return student;
  }

  Future<List<StudentSummary>> listStudentsForParent(String parentUserId) =>
      _repository.listStudentsForParent(parentUserId);

  Future<StudentRegistration> createStudent(Map<String, dynamic> body) async {
    final outcome = await admitStudent(body);
    return outcome.student;
  }

  Future<StudentAdmissionOutcome> admitStudent(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'std-${DateTime.now().millisecondsSinceEpoch}';
    final base = StudentRegistration.fromJson({...body, 'id': id});
    if (base.admissionNo.isEmpty) throw ArgumentError('admissionNo is required');
    if (base.firstName.isEmpty || base.lastName.isEmpty) {
      throw ArgumentError('firstName and lastName are required');
    }
    if (base.className.isEmpty) throw ArgumentError('className is required');
    if (base.streamName.isEmpty) throw ArgumentError('streamName is required');
    if (base.academicYear.isEmpty) throw ArgumentError('academicYear is required');
    if (base.dateOfBirth == null || base.dateOfBirth!.isEmpty) {
      throw ArgumentError('dateOfBirth is required');
    }
    if (base.gender.isEmpty) throw ArgumentError('gender is required');
    if (base.nationality == null || base.nationality!.trim().isEmpty || base.nationality == 'Other') {
      throw ArgumentError('nationality is required');
    }
    final isTransfer = base.transferStatus != null &&
        base.transferStatus!.isNotEmpty &&
        base.transferStatus != 'NOT_APPLICABLE';
    if (isTransfer && (base.previousSchool == null || base.previousSchool!.trim().isEmpty)) {
      throw ArgumentError('previousSchool is required for transfer students');
    }
    _validateNidaFields(base);
    _validateParentLivingRules(base);
    final canonicalClass = await _validateSchoolStructureFit(
      schoolId: base.schoolId,
      className: base.className,
      studentType: base.studentType,
      transportRequired: base.transportRequired,
    );

    final registration = StudentRegistration.fromJson({
      ..._normalizeNidaInJson(base.toJson()),
      if (canonicalClass != null) 'className': canonicalClass,
      'fatherLivingStatus': _normalizeLivingStatus(base.fatherLivingStatus),
      'motherLivingStatus': _normalizeLivingStatus(base.motherLivingStatus),
      'primaryContact': _resolveLivingPrimaryContact(base),
      'studentStatus': 'PENDING_APPROVAL',
      'academicApprovalStatus': 'PENDING',
      'transportApprovalStatus': base.transportRequired ? 'PENDING' : 'NOT_APPLICABLE',
      'boardingApprovalStatus': base.studentType == 'BOARDING' ? 'PENDING' : 'NOT_APPLICABLE',
      'financeApprovalStatus': 'PENDING',
    });
    final created = await _repository.createStudent(registration);
    final parentAccount = await _ensureParentAccount(created);
    return StudentAdmissionOutcome(student: created, parentAccount: parentAccount);
  }

  /// Creates and immediately auto-enrolls a student from a completed batch upload
  /// across academics, parent portal, transport/boarding (when applicable), and finance.
  Future<StudentAdmissionOutcome> enrollBatchStudent(
    Map<String, dynamic> body, {
    required String schoolId,
    required String approvedBy,
    List<Map<String, dynamic>> feeCharges = const [],
  }) async {
    final id = body['id'] as String? ?? 'std-${DateTime.now().millisecondsSinceEpoch}';
    final base = StudentRegistration.fromJson({...body, 'id': id, 'schoolId': schoolId});
    if (base.admissionNo.isEmpty) throw ArgumentError('admissionNo is required');
    if (base.firstName.isEmpty || base.lastName.isEmpty) {
      throw ArgumentError('firstName and lastName are required');
    }
    if (base.className.isEmpty) throw ArgumentError('className is required');
    if (base.streamName.isEmpty) throw ArgumentError('streamName is required');
    if (base.academicYear.isEmpty) throw ArgumentError('academicYear is required');
    if (base.dateOfBirth == null || base.dateOfBirth!.isEmpty) {
      throw ArgumentError('dateOfBirth is required');
    }
    if (base.gender.isEmpty) throw ArgumentError('gender is required');
    if (base.nationality == null || base.nationality!.trim().isEmpty || base.nationality == 'Other') {
      throw ArgumentError('nationality is required');
    }
    final isTransfer = base.transferStatus != null &&
        base.transferStatus!.isNotEmpty &&
        base.transferStatus != 'NOT_APPLICABLE';
    if (isTransfer && (base.previousSchool == null || base.previousSchool!.trim().isEmpty)) {
      throw ArgumentError('previousSchool is required for transfer students');
    }
    final canonicalClass = await _validateSchoolStructureFit(
      schoolId: schoolId,
      className: base.className,
      studentType: base.studentType,
      transportRequired: base.transportRequired,
    );
    _validateNidaFields(base);
    _validateParentLivingRules(base);

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final isBoarding = base.studentType == 'BOARDING';
    final isDayTransport = !isBoarding && base.transportRequired;
    final normalizedFees = feeCharges.isNotEmpty ? _normalizeFeeCharges(feeCharges) : const <Map<String, dynamic>>[];

    final effectiveClass = canonicalClass ?? base.className;
    final inferredUnit = (body['academicUnit'] as String? ?? '').trim().isNotEmpty
        ? (body['academicUnit'] as String).trim().toUpperCase()
        : _inferAcademicUnit(effectiveClass);
    final inferredDivision = (body['division'] as String? ?? '').trim().isNotEmpty
        ? (body['division'] as String).trim().toUpperCase()
        : _inferDivision(effectiveClass);

    final registration = StudentRegistration.fromJson({
      ..._normalizeNidaInJson(base.toJson()),
      'className': effectiveClass,
      'schoolId': schoolId,
      'academicUnit': inferredUnit,
      'division': inferredDivision,
      'boardingStatus': isBoarding ? 'BOARDING' : 'DAY',
      'fatherLivingStatus': _normalizeLivingStatus(base.fatherLivingStatus),
      'motherLivingStatus': _normalizeLivingStatus(base.motherLivingStatus),
      'primaryContact': _resolveLivingPrimaryContact(base),
      'studentStatus': 'ACTIVE',
      'academicApprovalStatus': 'ACCEPTED',
      'academicApprovedBy': approvedBy,
      'academicApprovedAt': nowIso,
      'transportApprovalStatus': isDayTransport ? 'ACCEPTED' : 'NOT_APPLICABLE',
      if (isDayTransport) ...{
        'assignedTransportRoute': (base.assignedTransportRoute ?? base.route ?? '').trim().isNotEmpty
            ? (base.assignedTransportRoute ?? base.route)
            : 'DEFAULT_ROUTE',
        'assignedTransportPickupPoint': base.assignedTransportPickupPoint ?? base.pickupPoint,
        'assignedTransportVehicle': (base.assignedTransportVehicle ?? '').trim().isNotEmpty
            ? base.assignedTransportVehicle
            : 'PENDING_VEHICLE',
        'assignedTransportDriver': (base.assignedTransportDriver ?? '').trim().isNotEmpty
            ? base.assignedTransportDriver
            : 'ASSIGNED_BY_BATCH',
        'transportApprovedBy': approvedBy,
        'transportApprovedAt': nowIso,
      },
      'boardingApprovalStatus': isBoarding ? 'ACCEPTED' : 'NOT_APPLICABLE',
      if (isBoarding) ...{
        'assignedDormitory': (base.assignedDormitory ?? '').trim().isNotEmpty
            ? base.assignedDormitory
            : 'General Boarding',
        if ((base.assignedMatron ?? '').trim().isNotEmpty) 'assignedMatron': base.assignedMatron,
        'assignedRoom': (base.assignedRoom ?? '').trim().isNotEmpty ? base.assignedRoom : 'TBD',
        'assignedBed': (base.assignedBed ?? '').trim().isNotEmpty ? base.assignedBed : 'TBD',
        'boardingApprovedBy': approvedBy,
        'boardingApprovedAt': nowIso,
      },
      'financeApprovalStatus': 'ACCEPTED',
      'financeApprovedBy': approvedBy,
      'financeApprovedAt': nowIso,
      'assignedFeeCharges': normalizedFees,
    });
    final created = await _repository.createStudent(registration);
    final parentAccount = await _ensureParentAccount(created);
    return StudentAdmissionOutcome(student: created, parentAccount: parentAccount);
  }

  Future<String?> _validateSchoolStructureFit({
    required String schoolId,
    required String className,
    required String studentType,
    required bool transportRequired,
  }) async {
    final config = _schoolConfig;
    if (config == null || schoolId.isEmpty) return null;
    SchoolStructure? structure;
    try {
      structure = await config.getSchoolStructure(schoolId);
      if (structure == null) {
        final school = await config.getSchool(schoolId);
        if (school != null) {
          structure = SchoolStructure.fromType(
            id: 'cfg-$schoolId',
            schoolId: schoolId,
            type: school.structureType,
            boardingEnabled: true,
            transportEnabled: true,
            createdAt: DateTime.now().toUtc().toIso8601String(),
          );
        }
      }
      final configuredClasses = await config.listClasses(schoolId);
      final allowedClasses = <String>[
        for (final c in configuredClasses)
          if (c.isActive && c.className.trim().isNotEmpty) c.className.trim(),
        if (configuredClasses.isEmpty && structure != null)
          ...SchoolStructureCatalog.enabledLevelNames(structure),
      ];
      if (structure != null && !structure.boardingEnabled && studentType == 'BOARDING') {
        throw ArgumentError('Boarding admission is not enabled for this school');
      }
      if (structure != null && !structure.transportEnabled && transportRequired) {
        throw ArgumentError('School transport is not enabled for this school');
      }
      if (allowedClasses.isNotEmpty) {
        final normTarget = _normClass(className);
        for (final allowed in allowedClasses) {
          if (_normClass(allowed) == normTarget) return allowed;
        }
        throw ArgumentError(
          'Class "$className" does not belong to this school\'s configured level (${allowedClasses.join(', ')})',
        );
      }
    } on ArgumentError {
      rethrow;
    } catch (_) {}
    return null;
  }

  static String _normClass(String raw) => raw
      .trim()
      .toLowerCase()
      .replaceAll('standard 1', 'standard i')
      .replaceAll('standard 2', 'standard ii')
      .replaceAll('standard 3', 'standard iii')
      .replaceAll('standard 4', 'standard iv')
      .replaceAll('standard 5', 'standard v')
      .replaceAll('standard 6', 'standard vi')
      .replaceAll('standard 7', 'standard vii')
      .replaceAll('form 1', 'form i')
      .replaceAll('form 2', 'form ii')
      .replaceAll('form 3', 'form iii')
      .replaceAll('form 4', 'form iv')
      .replaceAll('form 5', 'form v')
      .replaceAll('form 6', 'form vi')
      .replaceAll(RegExp(r'\s+'), ' ');

  static String _inferAcademicUnit(String className) {
    final lower = className.toLowerCase();
    if (lower.contains('form') || lower.contains('secondary') || lower.contains('o-level') || lower.contains('a-level')) {
      return 'SECONDARY';
    }
    return 'LOWER';
  }

  static String _inferDivision(String className) {
    final lower = className.toLowerCase();
    if (lower.contains('pre') || lower.contains('nursery') || lower.contains('baby') || lower.contains('kg')) {
      return 'PRE_PRIMARY';
    }
    if (lower.contains('form 5') || lower.contains('form 6') || lower.contains('form v') || lower.contains('a-level')) {
      return 'A_LEVEL';
    }
    if (lower.contains('form')) {
      return 'SECONDARY';
    }
    return 'PRIMARY';
  }

  Future<ParentProvisionResult?> _ensureParentAccount(StudentRegistration student) async {
    final provisioning = _parentProvisioning;
    if (provisioning == null) return null;
    return provisioning.ensureParentForStudent(student);
  }

  Future<StudentRegistration?> getStudent(String id) => _repository.getStudent(id);

  Future<List<Map<String, dynamic>>> listStudentSummaries({String? schoolId}) async {
    final summaries = await listStudents(schoolId: schoolId);
    if (schoolId == null || schoolId.isEmpty) {
      return summaries.map((s) => s.toJson()).toList();
    }
    final photos = await _repository.mapPassportPhotoDocumentIds(schoolId);
    return summaries
        .map(
          (s) => {
            ...s.toJson(),
            if (photos.containsKey(s.id)) 'passportPhotoDocumentId': photos[s.id],
          },
        )
        .toList();
  }

  Future<Map<String, dynamic>> exportAdmissionConfirmation(String studentId, {String? schoolName}) async {
    final student = await _requireStudent(studentId);
    final docs = await _repository.listDocuments(studentId);
    final docMaps = docs
        .map((d) {
          final json = d.toJson();
          json.remove('fileContent');
          return json;
        })
        .toList();
    final ctx = _brandingService != null && student.schoolId.isNotEmpty
        ? await _brandingService!.buildDocumentExportContext(student.schoolId, fallbackName: schoolName ?? Institution.genericSchoolFallback)
        : null;
    return StudentAdmissionExport().exportConfirmation(
      student: student,
      documents: docMaps,
      letterhead: ctx?.letterhead ?? ExportLetterhead.defaults(schoolName: schoolName ?? Institution.genericSchoolFallback),
      documentBranding: ctx?.documents,
    );
  }

  Future<Map<String, dynamic>> studentDetailJson(StudentRegistration student) async {
    final docs = await _repository.listDocuments(student.id);
    StudentDocument? passport;
    for (final d in docs) {
      if (d.documentType == 'PASSPORT_PHOTO') {
        passport = d;
        break;
      }
    }
    return {
      ...student.toJson(),
      if (passport != null) 'passportPhotoDocumentId': passport.id,
      'documents': docs.map((d) {
        final json = d.toJson();
        json.remove('fileContent');
        return json;
      }).toList(),
    };
  }

  Future<StudentDocument?> getDocument(String id) => _repository.getDocument(id);

  Future<Map<String, dynamic>> uploadDocument(Map<String, dynamic> body) async {
    final content = body['fileContent'] as String?;
    final fileName = body['fileName'] as String? ?? 'document';
    final schoolId = body['schoolId'] as String? ?? '';
    final studentId = body['studentId'] as String? ?? '';
    final documentType = body['documentType'] as String? ?? 'OTHER';
    if (content != null && content.length > 7 * 1024 * 1024) {
      throw StateError('File too large (max 5 MB)');
    }
    StoredObjectMetadata? storedMeta;
    if (content != null && content.trim().isNotEmpty && _objectStorage != null) {
      storedMeta = await _objectStorage!.storeDocument(
        schoolId: schoolId.isEmpty ? 'default' : schoolId,
        objectKey: 'students/$studentId/${DateTime.now().millisecondsSinceEpoch}_$fileName',
        base64Content: content,
        fileName: fileName,
        mimeType: body['mimeType'] as String?,
      );
    }
    final resolvedUrl = storedMeta != null && storedMeta.provider != 'INLINE'
        ? '${storedMeta.provider.toLowerCase()}://${storedMeta.objectKey}'
        : (body['fileUrl'] as String? ?? '');
    final doc = StudentDocument(
      id: body['id'] as String? ?? 'sdoc-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      studentId: studentId,
      documentType: documentType,
      fileName: fileName,
      fileUrl: resolvedUrl,
      version: int.tryParse('${body['version']}') ?? 1,
      uploadedAt: DateTime.now().toUtc().toIso8601String(),
      mimeType: storedMeta?.contentType ?? body['mimeType'] as String?,
      fileContent: storedMeta != null && storedMeta.provider != 'INLINE' ? null : content,
    );
    final saved = await _repository.saveDocument(doc);
    await _syncRegistrationFileName(saved);
    final json = saved.toJson();
    json.remove('fileContent');
    if (storedMeta != null) json['storage'] = storedMeta.toJson();
    return json;
  }

  Future<void> _syncRegistrationFileName(StudentDocument doc) async {
    final student = await _repository.getStudent(doc.studentId);
    if (student == null) return;
    final field = switch (doc.documentType) {
      'PASSPORT_PHOTO' => 'passportPhotoFileName',
      'BIRTH_CERTIFICATE' => 'birthCertificateFileName',
      'MEDICAL_REPORT' => 'medicalDocumentFileName',
      'CLINIC_CARD' => 'clinicCardFileName',
      'FATHER_ID' => 'fatherPassportFileName',
      'MOTHER_ID' => 'motherPassportFileName',
      'GUARDIAN_ID' => 'guardianPassportFileName',
      _ => null,
    };
    if (field == null) return;
    await _repository.saveStudent(
      StudentRegistration.fromJson({
        ...student.toJson(),
        field: doc.fileName,
      }),
    );
  }

  Future<StudentRegistration> updateStudent(String studentId, Map<String, dynamic> body) async {
    final current = await _requireStudent(studentId);
    if (body['firstName'] != null && (body['firstName'] as String).isEmpty) {
      throw ArgumentError('firstName cannot be empty');
    }
    if (body['lastName'] != null && (body['lastName'] as String).isEmpty) {
      throw ArgumentError('lastName cannot be empty');
    }
    _validateNidaFieldsInBody(body);

    final merged = StudentRegistration.fromJson({
      ..._normalizeNidaInJson({
        ...current.toJson(),
        ...body,
      }),
      'id': studentId,
      'schoolId': current.schoolId,
      // Approval workflow fields are only changed through assignment endpoints.
      'academicApprovalStatus': current.academicApprovalStatus,
      'academicApprovedBy': current.academicApprovedBy,
      'academicApprovedAt': current.academicApprovedAt,
      'transportApprovedBy': current.transportApprovedBy,
      'transportApprovedAt': current.transportApprovedAt,
      'assignedTransportRoute': current.assignedTransportRoute,
      'assignedTransportVehicle': current.assignedTransportVehicle,
      'assignedTransportDriver': current.assignedTransportDriver,
      'assignedTransportPickupPoint': current.assignedTransportPickupPoint,
      'boardingApprovedBy': current.boardingApprovedBy,
      'boardingApprovedAt': current.boardingApprovedAt,
      'assignedDormitory': current.assignedDormitory,
      'assignedRoom': current.assignedRoom,
      'assignedBed': current.assignedBed,
      'financeApprovalStatus': current.financeApprovalStatus,
      'financeApprovedBy': current.financeApprovedBy,
      'financeApprovedAt': current.financeApprovedAt,
      'assignedFeeCharges': current.assignedFeeCharges,
    });
    _validateParentLivingRules(merged);

    var boarding = current.boardingApprovalStatus;
    var transport = current.transportApprovalStatus;
    if (merged.studentType == 'BOARDING' && boarding == 'NOT_APPLICABLE') {
      boarding = 'PENDING';
    } else if (merged.studentType == 'DAY_SCHOLAR') {
      boarding = 'NOT_APPLICABLE';
    }
    if (merged.transportRequired && transport == 'NOT_APPLICABLE') {
      transport = 'PENDING';
    } else if (!merged.transportRequired) {
      transport = 'NOT_APPLICABLE';
    }

    final manualStatuses = {
      'ACTIVE',
      'PROMOTED',
      'GRADUATED',
      'ALUMNI',
      'SUSPENDED',
      'TRANSFERRED',
      'DECEASED',
    };
    final requestedStatus = body['studentStatus'] as String?;
    final studentStatus = requestedStatus != null && manualStatuses.contains(requestedStatus)
        ? requestedStatus
        : _computeStatus(
            academic: merged.academicApprovalStatus,
            transport: transport,
            boarding: boarding,
            finance: current.financeApprovalStatus,
          );

    final updated = StudentRegistration.fromJson({
      ...merged.toJson(),
      'fatherLivingStatus': _normalizeLivingStatus(merged.fatherLivingStatus),
      'motherLivingStatus': _normalizeLivingStatus(merged.motherLivingStatus),
      'primaryContact': _resolveLivingPrimaryContact(merged),
      'boardingApprovalStatus': boarding,
      'transportApprovalStatus': transport,
      'studentStatus': studentStatus,
    });
    final saved = await _repository.saveStudent(updated);
    await _ensureParentAccount(saved);
    return saved;
  }

  static String _normalizeLivingStatus(String? raw) {
    return (raw ?? '').trim().toUpperCase() == 'DECEASED' ? 'DECEASED' : 'ALIVE';
  }

  static void _validateParentLivingRules(StudentRegistration student) {
    final fatherStatus = _normalizeLivingStatus(student.fatherLivingStatus);
    final motherStatus = _normalizeLivingStatus(student.motherLivingStatus);
    final explicitPrimary = (student.primaryContact ?? '').trim().toUpperCase();

    if (explicitPrimary == 'FATHER' && fatherStatus == 'DECEASED') {
      throw ArgumentError(
        'Primary contact cannot be FATHER when father is marked DECEASED (choose MOTHER or GUARDIAN)',
      );
    }
    if (explicitPrimary == 'MOTHER' && motherStatus == 'DECEASED') {
      throw ArgumentError(
        'Primary contact cannot be MOTHER when mother is marked DECEASED (choose FATHER or GUARDIAN)',
      );
    }
    if (fatherStatus == 'DECEASED' && motherStatus == 'DECEASED') {
      final hasGuardianName = (student.guardianFirstName ?? '').trim().isNotEmpty ||
          (student.guardianLastName ?? '').trim().isNotEmpty;
      final hasGuardianPhone = (student.guardianPhone ?? '').trim().isNotEmpty;
      if (!hasGuardianName || !hasGuardianPhone) {
        throw ArgumentError(
          'Guardian name and phone number are required when both parents are deceased',
        );
      }
    }
  }

  static String _resolveLivingPrimaryContact(StudentRegistration student) {
    final fatherAlive = _normalizeLivingStatus(student.fatherLivingStatus) == 'ALIVE';
    final motherAlive = _normalizeLivingStatus(student.motherLivingStatus) == 'ALIVE';
    final explicit = (student.primaryContact ?? '').trim().toUpperCase();
    if (explicit == 'FATHER' && fatherAlive) return 'FATHER';
    if (explicit == 'MOTHER' && motherAlive) return 'MOTHER';
    if (explicit == 'GUARDIAN') return 'GUARDIAN';

    if (fatherAlive &&
        ((student.fatherPhone ?? '').trim().isNotEmpty ||
            (student.fatherEmail ?? '').trim().isNotEmpty)) {
      return 'FATHER';
    }
    if (motherAlive &&
        ((student.motherPhone ?? '').trim().isNotEmpty ||
            (student.motherEmail ?? '').trim().isNotEmpty)) {
      return 'MOTHER';
    }
    if ((student.guardianPhone ?? '').trim().isNotEmpty ||
        (student.guardianEmail ?? '').trim().isNotEmpty ||
        (student.guardianFirstName ?? '').trim().isNotEmpty) {
      return 'GUARDIAN';
    }
    if (fatherAlive) return 'FATHER';
    if (motherAlive) return 'MOTHER';
    return 'GUARDIAN';
  }

  Future<List<StudentRegistration>> listPendingAssignments(String area, {String? schoolId}) async {
    return switch (area) {
      'academic' => _repository.listPendingAcademicAssignments(schoolId: schoolId),
      'transport' => _repository.listPendingTransportAssignments(schoolId: schoolId),
      'boarding' => _repository.listPendingBoardingAssignments(schoolId: schoolId),
      'boarding-dormitory' => _repository.listPendingBoardingDormitoryAssignments(schoolId: schoolId),
      'boarding-bed' => _repository.listPendingBoardingBedAssignments(schoolId: schoolId),
      'finance' => _repository.listPendingFinanceAssignments(schoolId: schoolId),
      _ => throw ArgumentError('Invalid assignment area: $area'),
    };
  }

  Future<StudentRegistration> assignAcademic({
    required String studentId,
    required String className,
    required String streamName,
    required String approvedBy,
  }) async {
    final current = await _requireStudent(studentId);
    if (current.academicApprovalStatus != 'PENDING') {
      throw StateError('Academic assignment already completed');
    }
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'className': className,
      'streamName': streamName,
      'academicApprovalStatus': 'ACCEPTED',
      'academicApprovedBy': approvedBy,
      'academicApprovedAt': DateTime.now().toUtc().toIso8601String(),
      'studentStatus': _computeStatus(
        academic: 'ACCEPTED',
        transport: current.transportApprovalStatus,
        boarding: current.boardingApprovalStatus,
        finance: current.financeApprovalStatus,
      ),
    });
    return _repository.saveStudent(updated);
  }

  Future<StudentRegistration> assignTransport({
    required String studentId,
    required String route,
    required String vehicle,
    required String driver,
    String? pickupPoint,
    required String approvedBy,
  }) async {
    final current = await _requireStudent(studentId);
    if (current.academicApprovalStatus != 'ACCEPTED') {
      throw StateError('Academic approval required before transport assignment');
    }
    if (current.studentType != 'DAY_SCHOLAR') {
      throw StateError('Transport assignment applies to day scholars only');
    }
    if (!current.transportRequired) {
      throw StateError('Student does not require school transport');
    }
    if (current.transportApprovalStatus != 'PENDING') {
      throw StateError('Transport assignment not pending');
    }
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'route': route,
      'pickupPoint': pickupPoint ?? current.pickupPoint,
      'assignedTransportRoute': route,
      'assignedTransportVehicle': vehicle,
      'assignedTransportDriver': driver,
      'assignedTransportPickupPoint': pickupPoint ?? current.pickupPoint,
      'transportApprovalStatus': 'ACCEPTED',
      'transportApprovedBy': approvedBy,
      'transportApprovedAt': DateTime.now().toUtc().toIso8601String(),
      'studentStatus': _computeStatus(
        academic: current.academicApprovalStatus,
        transport: 'ACCEPTED',
        boarding: current.boardingApprovalStatus,
        finance: current.financeApprovalStatus,
      ),
    });
    return _repository.saveStudent(updated);
  }

  Future<StudentRegistration> assignBoardingDormitory({
    required String studentId,
    required String dormitory,
    required String approvedBy,
  }) async {
    final current = await _requireStudent(studentId);
    if (current.academicApprovalStatus != 'ACCEPTED') {
      throw StateError('Academic approval required before boarding assignment');
    }
    if (current.studentType != 'BOARDING') {
      throw StateError('Student is not a boarding student');
    }
    if (current.boardingApprovalStatus != 'PENDING') {
      throw StateError('Boarding dormitory assignment not pending');
    }
    if (dormitory.isEmpty) throw ArgumentError('dormitory is required');
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'assignedDormitory': dormitory,
      'boardingApprovalStatus': 'DORMITORY_ASSIGNED',
      'studentStatus': _computeStatus(
        academic: current.academicApprovalStatus,
        transport: current.transportApprovalStatus,
        boarding: 'DORMITORY_ASSIGNED',
        finance: current.financeApprovalStatus,
      ),
    });
    return _repository.saveStudent(updated);
  }

  Future<StudentRegistration> assignBoardingBed({
    required String studentId,
    required String room,
    required String bed,
    required String approvedBy,
  }) async {
    final current = await _requireStudent(studentId);
    if (current.academicApprovalStatus != 'ACCEPTED') {
      throw StateError('Academic approval required before boarding bed assignment');
    }
    if (current.boardingApprovalStatus != 'DORMITORY_ASSIGNED') {
      throw StateError('Boarding bed assignment not pending');
    }
    if (current.assignedDormitory == null || current.assignedDormitory!.isEmpty) {
      throw StateError('Dormitory must be assigned by head matron first');
    }
    if (room.isEmpty || bed.isEmpty) throw ArgumentError('room and bed are required');
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'assignedRoom': room,
      'assignedBed': bed,
      'boardingApprovalStatus': 'ACCEPTED',
      'boardingApprovedBy': approvedBy,
      'boardingApprovedAt': DateTime.now().toUtc().toIso8601String(),
      'studentStatus': _computeStatus(
        academic: current.academicApprovalStatus,
        transport: current.transportApprovalStatus,
        boarding: 'ACCEPTED',
        finance: current.financeApprovalStatus,
      ),
    });
    return _repository.saveStudent(updated);
  }

  Future<StudentRegistration> assignFinance({
    required String studentId,
    required List<Map<String, dynamic>> feeCharges,
    required String approvedBy,
    String? bankControlNumber,
  }) async {
    final current = await _requireStudent(studentId);
    if (!current.departmentsReadyForFinance) {
      throw StateError('Academic, transport, and boarding steps must be completed before fee assignment');
    }
    if (current.financeApprovalStatus != 'PENDING') {
      throw StateError('Finance assignment already completed');
    }
    if (feeCharges.isEmpty) {
      throw ArgumentError('At least one fee charge is required');
    }
    final normalized = _normalizeFeeCharges(feeCharges);
    final trimmedCtrl = bankControlNumber?.trim();
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      if (trimmedCtrl != null && trimmedCtrl.isNotEmpty) 'bankControlNumber': trimmedCtrl,
      'assignedFeeCharges': normalized,
      'financeApprovalStatus': 'ACCEPTED',
      'financeApprovedBy': approvedBy,
      'financeApprovedAt': DateTime.now().toUtc().toIso8601String(),
      'studentStatus': _computeStatus(
        academic: current.academicApprovalStatus,
        transport: current.transportApprovalStatus,
        boarding: current.boardingApprovalStatus,
        finance: 'ACCEPTED',
      ),
    });
    final saved = await _repository.saveStudent(updated);
    await _ensureParentAccount(saved);
    return saved;
  }

  /// Chief Accountant assigns or updates a student's permanent bank control number.
  Future<StudentRegistration> assignStudentControlNumber({
    required String studentId,
    required String schoolId,
    required String bankControlNumber,
  }) async {
    final trimmedCtrl = bankControlNumber.trim();
    if (trimmedCtrl.isEmpty) {
      throw ArgumentError('bankControlNumber is required');
    }
    final current = await _requireStudent(studentId);
    if (schoolId.isNotEmpty && current.schoolId.isNotEmpty && current.schoolId != schoolId) {
      throw StateError('Student not found in active school');
    }
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'bankControlNumber': trimmedCtrl,
    });
    return _repository.saveStudent(updated);
  }

  List<Map<String, dynamic>> _normalizeFeeCharges(List<Map<String, dynamic>> raw) {
    final result = <Map<String, dynamic>>[];
    for (var i = 0; i < raw.length; i++) {
      final charge = Map<String, dynamic>.from(raw[i]);
      final label = (charge['label'] as String? ?? '').trim();
      if (label.isEmpty) throw ArgumentError('Each fee charge requires a label');
      final chargeType = (charge['chargeType'] as String? ?? 'ONE_TIME').toUpperCase();
      if (!{'INSTALLMENT', 'TERM', 'ONE_TIME'}.contains(chargeType)) {
        throw ArgumentError('Invalid chargeType: $chargeType');
      }
      final installmentsRaw = charge['installments'] as List<dynamic>? ?? [];
      if (installmentsRaw.isEmpty) throw ArgumentError('Each fee charge requires at least one installment');
      final installments = <Map<String, dynamic>>[];
      var total = 0.0;
      for (var j = 0; j < installmentsRaw.length; j++) {
        final inst = Map<String, dynamic>.from(installmentsRaw[j] as Map);
        final amount = (inst['amount'] as num?)?.toDouble() ?? 0;
        if (amount <= 0) throw ArgumentError('Installment amounts must be greater than zero');
        total += amount;
        installments.add({
          'label': (inst['label'] as String? ?? '$label ${j + 1}').trim(),
          'amount': amount,
          'dueDate': inst['dueDate'] as String? ?? DateTime.now().toUtc().toIso8601String().substring(0, 10),
        });
      }
      result.add({
        'id': charge['id'] as String? ?? 'fee-charge-$i-${DateTime.now().millisecondsSinceEpoch}',
        'label': label,
        'chargeType': chargeType,
        'termLabel': charge['termLabel'] as String?,
        'feeStructureId': charge['feeStructureId'] as String?,
        'totalAmount': (charge['totalAmount'] as num?)?.toDouble() ?? total,
        'installments': installments,
      });
    }
    return result;
  }

  /// Legacy single-step boarding assignment (admin override).
  Future<StudentRegistration> assignBoarding({
    required String studentId,
    required String dormitory,
    required String room,
    required String bed,
    required String approvedBy,
  }) async {
    final current = await _requireStudent(studentId);
    if (current.academicApprovalStatus != 'ACCEPTED') {
      throw StateError('Academic approval required before boarding assignment');
    }
    if (current.studentType != 'BOARDING') {
      throw StateError('Student is not a boarding student');
    }
    if (current.boardingApprovalStatus != 'PENDING') {
      throw StateError('Boarding assignment not pending');
    }
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'assignedDormitory': dormitory,
      'assignedRoom': room,
      'assignedBed': bed,
      'boardingApprovalStatus': 'ACCEPTED',
      'boardingApprovedBy': approvedBy,
      'boardingApprovedAt': DateTime.now().toUtc().toIso8601String(),
      'studentStatus': _computeStatus(
        academic: current.academicApprovalStatus,
        transport: current.transportApprovalStatus,
        boarding: 'ACCEPTED',
        finance: current.financeApprovalStatus,
      ),
    });
    return _repository.saveStudent(updated);
  }

  Future<StudentRegistration> transferStudent({
    required String studentId,
    required String className,
    required String streamName,
    required String transferredBy,
    String? division,
    String? academicUnit,
    String reason = 'CLASS_TRANSFER',
  }) async {
    final current = await _requireStudent(studentId);
    if (className.isEmpty) throw ArgumentError('className is required');
    await _repository.recordMovement(
      studentId: studentId,
      fromClass: current.className,
      fromStream: current.streamName,
      toClass: className,
      toStream: streamName,
      reason: reason,
      transferredBy: transferredBy,
      fromDivision: current.division,
      toDivision: division ?? current.division,
      fromAcademicUnit: current.academicUnit,
      toAcademicUnit: academicUnit ?? current.academicUnit,
    );
    final updated = StudentRegistration.fromJson({
      ...current.toJson(),
      'className': className,
      'streamName': streamName,
      if (division != null) 'division': division,
      if (academicUnit != null) 'academicUnit': academicUnit,
      'transferStatus': 'TRANSFERRED',
    });
    return _repository.saveStudent(updated);
  }

  Future<List<Map<String, dynamic>>> listMovementHistory(String studentId) =>
      _repository.listMovementHistory(studentId);

  Future<List<StudentRegistration>> bulkAssignAcademic({
    required List<Map<String, dynamic>> assignments,
    required String approvedBy,
  }) async {
    final results = <StudentRegistration>[];
    for (final item in assignments) {
      final studentId = item['studentId'] as String? ?? '';
      final className = item['className'] as String? ?? '';
      final streamName = item['streamName'] as String? ?? '';
      if (studentId.isEmpty) continue;
      final current = await _repository.getStudent(studentId);
      if (current == null) continue;
      if (current.academicApprovalStatus != 'PENDING') continue;
      final transport = current.transportApprovalStatus;
      final boarding = current.boardingApprovalStatus;
      final updated = StudentRegistration.fromJson({
        ...current.toJson(),
        'className': className,
        'streamName': streamName,
        'academicApprovalStatus': 'ACCEPTED',
        'academicApprovedBy': approvedBy,
        'academicApprovedAt': DateTime.now().toUtc().toIso8601String(),
        'studentStatus': _computeStatus(
          academic: 'ACCEPTED',
          transport: transport,
          boarding: boarding,
          finance: current.financeApprovalStatus,
        ),
      });
      results.add(await _repository.saveStudent(updated));
    }
    return results;
  }

  Future<StudentRegistration> _requireStudent(String id) async {
    final student = await _repository.getStudent(id);
    if (student == null) throw StateError('Student not found');
    return student;
  }

  String _computeStatus({
    required String academic,
    required String transport,
    required String boarding,
    required String finance,
  }) {
    if (academic != 'ACCEPTED') return 'PENDING_APPROVAL';
    if (transport == 'PENDING') return 'PENDING_APPROVAL';
    if (boarding == 'PENDING' || boarding == 'DORMITORY_ASSIGNED') return 'PENDING_APPROVAL';
    if (finance != 'ACCEPTED') return 'PENDING_APPROVAL';
    return 'ACTIVE';
  }

  static const _nidaFields = ['nidaNumber', 'fatherNida', 'motherNida', 'guardianNida'];

  void _validateNidaFields(StudentRegistration student) {
    TanzanianNida.assertValidField('nidaNumber', student.nidaNumber);
    TanzanianNida.assertValidField('fatherNida', student.fatherNida);
    TanzanianNida.assertValidField('motherNida', student.motherNida);
    TanzanianNida.assertValidField('guardianNida', student.guardianNida);
  }

  void _validateNidaFieldsInBody(Map<String, dynamic> body) {
    for (final field in _nidaFields) {
      if (body.containsKey(field)) {
        TanzanianNida.assertValidField(field, body[field] as String?);
      }
    }
  }

  Map<String, dynamic> _normalizeNidaInJson(Map<String, dynamic> json) {
    final normalized = Map<String, dynamic>.from(json);
    for (final field in _nidaFields) {
      final value = normalized[field];
      if (value is String && value.trim().isNotEmpty) {
        normalized[field] = TanzanianNida.normalize(value);
      }
    }
    return normalized;
  }
}
