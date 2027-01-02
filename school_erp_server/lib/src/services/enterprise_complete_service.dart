import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/simple_pdf.dart';

/// Complete enterprise ERP service for Admissions CRM, Alumni & QR Certificates,
/// LMS Virtual/Forum/Lesson Plans, PTM, Counseling/IEP, Cashless Wallet POS,
/// General Store & Facilities, Guardian Pickups/Consents, Financial Statements/Budgets,
/// Staff Leave ESS, Student Portal Aggregation, and Custom Ad-Hoc Reports.
class EnterpriseCompleteService {
  EnterpriseCompleteService({MysqlDatabase? db, ExportService? exportService})
      : _db = db,
        _export = exportService ?? ExportService();

  final MysqlDatabase? _db;
  final ExportService _export;

  final List<Map<String, dynamic>> _admissions = [];
  final List<Map<String, dynamic>> _alumni = [];
  final List<Map<String, dynamic>> _certificates = [];
  final List<Map<String, dynamic>> _virtualSessions = [];
  final List<Map<String, dynamic>> _forumPosts = [];
  final List<Map<String, dynamic>> _lessonPlans = [];
  final List<Map<String, dynamic>> _ptmSlots = [];
  final List<Map<String, dynamic>> _counseling = [];
  final List<Map<String, dynamic>> _wallets = [];
  final List<Map<String, dynamic>> _walletTxns = [];
  final List<Map<String, dynamic>> _storeItems = [];
  final List<Map<String, dynamic>> _storeReqs = [];
  final List<Map<String, dynamic>> _tickets = [];
  final List<Map<String, dynamic>> _pickups = [];
  final List<Map<String, dynamic>> _consents = [];
  final List<Map<String, dynamic>> _budgets = [];
  final List<Map<String, dynamic>> _pettyCashVouchers = [];
  final List<Map<String, dynamic>> _bankReconciliations = [];
  final List<Map<String, dynamic>> _fiscalPeriods = [];
  final List<Map<String, dynamic>> _inMemoryGlEntries = [];
  final List<Map<String, dynamic>> _staffLeaves = [];
  List<Map<String, dynamic>> Function(String schoolId)? _hrEmployeeProvider;
  Future<Map<String, dynamic>> Function(String schoolId, String actorId, Map<String, dynamic> body)? _poCreator;
  int _seq = 0;

  void bindHrEmployeeProvider(List<Map<String, dynamic>> Function(String schoolId)? provider) {
    _hrEmployeeProvider = provider;
  }

  void bindPoCreator(Future<Map<String, dynamic>> Function(String schoolId, String actorId, Map<String, dynamic> body)? creator) {
    _poCreator = creator;
  }

  /// Registers GL entries when running in memory mode (tests / non-DB environments).
  void recordInMemoryGlEntry(Map<String, dynamic> entry) => _inMemoryGlEntries.add(entry);

  String _nextId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${++_seq}';
  double _d(dynamic v, [double fb = 0]) =>
      v is num ? v.toDouble() : (double.tryParse('${v ?? ''}'.trim()) ?? fb);
  int _i(dynamic v, [int fb = 0]) =>
      v is num ? v.toInt() : (int.tryParse('${v ?? ''}'.trim()) ?? double.tryParse('${v ?? ''}')?.toInt() ?? fb);

  // ── 1. Public Online Admissions & CRM Funnel ───────────────────────────────

  Future<Map<String, dynamic>> submitPublicApplication(String schoolId, Map<String, dynamic> body) async {
    final name = '${body['applicantName'] ?? body['fullName'] ?? ''}'.trim();
    final classApplied = '${body['classApplied'] ?? 'Standard I'}'.trim();
    final guardianName = '${body['guardianName'] ?? ''}'.trim();
    final guardianPhone = '${body['guardianPhone'] ?? ''}'.trim();
    if (name.isEmpty || guardianName.isEmpty || guardianPhone.isEmpty) {
      throw ArgumentError('applicantName, guardianName, and guardianPhone are required');
    }
    final code = 'ADM-${100000 + Random.secure().nextInt(899999)}';
    final docs = body['documents'] is List ? body['documents'] : const <dynamic>[];
    final record = {
      'id': _nextId('adm'),
      'schoolId': schoolId,
      'trackingCode': code,
      'applicantName': name,
      'gender': '${body['gender'] ?? 'UNSPECIFIED'}'.toUpperCase(),
      'dateOfBirth': '${body['dateOfBirth'] ?? ''}',
      'classApplied': classApplied,
      'guardianName': guardianName,
      'guardianPhone': guardianPhone,
      'guardianEmail': '${body['guardianEmail'] ?? ''}'.trim(),
      'stage': 'APPLIED',
      'interviewAt': null,
      'entranceScore': null,
      'notes': '${body['notes'] ?? ''}'.trim(),
      'documents': docs,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO admissions_applications
          (id, school_id, tracking_code, applicant_name, gender, date_of_birth, class_applied,
           guardian_name, guardian_phone, guardian_email, stage, notes, documents_json)
        VALUES (:id, :schoolId, :code, :name, :gender, :dob, :cls, :gName, :gPhone, :gEmail, :stage, :notes, :docs)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'code': code,
          'name': name,
          'gender': record['gender'],
          'dob': record['dateOfBirth'],
          'cls': classApplied,
          'gName': guardianName,
          'gPhone': guardianPhone,
          'gEmail': record['guardianEmail'],
          'stage': 'APPLIED',
          'notes': record['notes'],
          'docs': jsonEncode(docs),
        },
      );
    } else {
      _admissions.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>?> lookupPublicApplication(String trackingCode) async {
    final code = trackingCode.trim().toUpperCase();
    if (code.isEmpty) return null;
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM admissions_applications WHERE tracking_code = :code LIMIT 1',
        {'code': code},
      );
      if (res.rows.isEmpty) return null;
      return _normalize(res.rows.first.assoc());
    }
    for (final a in _admissions) {
      if ('${a['trackingCode']}'.toUpperCase() == code) return a;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> listApplications(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM admissions_applications WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _admissions.where((a) => a['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> advanceApplication(String schoolId, String id, Map<String, dynamic> body) async {
    final stage = '${body['stage'] ?? 'INTERVIEW'}'.trim().toUpperCase();
    const validStages = {'INQUIRY', 'APPLIED', 'INTERVIEW', 'WAITLISTED', 'OFFERED', 'ENROLLED', 'REJECTED'};
    if (!validStages.contains(stage)) {
      throw ArgumentError('Invalid admission stage: $stage');
    }
    final interviewAt = body['interviewAt']?.toString().trim();
    final score = body['entranceScore'] != null ? _d(body['entranceScore']) : null;
    final notes = body['notes']?.toString().trim();

    if (_db != null) {
      await _db.execute(
        '''
        UPDATE admissions_applications
        SET stage = :stage,
            interview_at = COALESCE(:interviewAt, interview_at),
            entrance_score = COALESCE(:score, entrance_score),
            notes = COALESCE(:notes, notes)
        WHERE id = :id AND school_id = :schoolId
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'stage': stage,
          'interviewAt': (interviewAt?.isNotEmpty ?? false) ? interviewAt : null,
          'score': score,
          'notes': (notes?.isNotEmpty ?? false) ? notes : null,
        },
      );
      final res = await _db.execute(
        'SELECT * FROM admissions_applications WHERE id = :id LIMIT 1',
        {'id': id},
      );
      if (res.rows.isEmpty) throw StateError('Application not found');
      return _normalize(res.rows.first.assoc());
    }
    final idx = _admissions.indexWhere((a) => a['id'] == id && a['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Application not found');
    _admissions[idx] = {
      ..._admissions[idx],
      'stage': stage,
      if (interviewAt != null && interviewAt.isNotEmpty) 'interviewAt': interviewAt,
      if (score != null) 'entranceScore': score,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };
    return _admissions[idx];
  }

  // ── 2. Alumni & Verifiable QR Transcripts/Certificates ─────────────────────

  Future<List<Map<String, dynamic>>> listAlumni(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM alumni_profiles WHERE school_id = :schoolId ORDER BY graduation_year DESC, full_name ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _alumni.where((a) => a['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createAlumni(String schoolId, Map<String, dynamic> body) async {
    final fullName = '${body['fullName'] ?? ''}'.trim();
    if (fullName.isEmpty) throw ArgumentError('fullName is required');
    final record = {
      'id': _nextId('alm'),
      'schoolId': schoolId,
      'studentId': body['studentId'],
      'fullName': fullName,
      'graduationYear': '${body['graduationYear'] ?? DateTime.now().year}',
      'cohort': '${body['cohort'] ?? 'Form IV'}',
      'email': '${body['email'] ?? ''}',
      'phone': '${body['phone'] ?? ''}',
      'currentInstitution': '${body['currentInstitution'] ?? ''}',
      'occupation': '${body['occupation'] ?? ''}',
      'notes': '${body['notes'] ?? ''}',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO alumni_profiles
          (id, school_id, student_id, full_name, graduation_year, cohort, email, phone, current_institution, occupation, notes)
        VALUES (:id, :schoolId, :sid, :name, :gyear, :cohort, :email, :phone, :inst, :occ, :notes)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'sid': record['studentId'],
          'name': fullName,
          'gyear': record['graduationYear'],
          'cohort': record['cohort'],
          'email': record['email'],
          'phone': record['phone'],
          'inst': record['currentInstitution'],
          'occ': record['occupation'],
          'notes': record['notes'],
        },
      );
    } else {
      _alumni.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listCertificates(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM verifiable_documents WHERE school_id = :schoolId ORDER BY issued_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _certificates.where((c) => c['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> issueCertificate(String schoolId, String actorId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final studentName = '${body['studentName'] ?? ''}'.trim();
    if (studentId.isEmpty || studentName.isEmpty) {
      throw ArgumentError('studentId and studentName are required');
    }
    final docType = '${body['documentType'] ?? 'LEAVING_CERTIFICATE'}'.trim().toUpperCase();
    final academicYear = '${body['academicYear'] ?? DateTime.now().year}'.trim();
    final title = '${body['title'] ?? '$docType ($academicYear)'}'.trim();
    final summary = body['summary'] is Map ? Map<String, dynamic>.from(body['summary'] as Map) : <String, dynamic>{
      'gpa': body['gpa'] ?? '3.6',
      'division': body['division'] ?? 'Division I',
      'conduct': body['conduct'] ?? 'Exemplary',
    };
    final verifyCode = 'CERT-${100000 + Random.secure().nextInt(899999)}';
    final checksum = sha256
        .convert(utf8.encode('$schoolId|$verifyCode|$studentId|$studentName|$docType|$academicYear'))
        .toString();

    final record = {
      'id': _nextId('cert'),
      'schoolId': schoolId,
      'verifyCode': verifyCode,
      'documentType': docType,
      'studentId': studentId,
      'studentName': studentName,
      'academicYear': academicYear,
      'title': title,
      'summary': summary,
      'checksum': checksum,
      'status': 'VALID',
      'issuedBy': actorId,
      'issuedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO verifiable_documents
          (id, school_id, verify_code, document_type, student_id, student_name, academic_year, title, summary_json, checksum, status, issued_by)
        VALUES (:id, :schoolId, :code, :type, :sid, :sname, :year, :title, :summary, :checksum, 'VALID', :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'code': verifyCode,
          'type': docType,
          'sid': studentId,
          'sname': studentName,
          'year': academicYear,
          'title': title,
          'summary': jsonEncode(summary),
          'checksum': checksum,
          'actor': actorId,
        },
      );
    } else {
      _certificates.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>?> verifyDocumentByCode(String verifyCode) async {
    final code = verifyCode.trim().toUpperCase();
    if (code.isEmpty) return null;
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM verifiable_documents WHERE verify_code = :code LIMIT 1',
        {'code': code},
      );
      if (res.rows.isEmpty) return null;
      return _normalize(res.rows.first.assoc());
    }
    for (final c in _certificates) {
      if ('${c['verifyCode']}'.toUpperCase() == code) return c;
    }
    return null;
  }

  Future<List<int>> buildCertificatePdf(String schoolId, String certId) async {
    Map<String, dynamic>? cert;
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM verifiable_documents WHERE id = :id AND school_id = :schoolId LIMIT 1',
        {'id': certId, 'schoolId': schoolId},
      );
      if (res.rows.isNotEmpty) cert = _normalize(res.rows.first.assoc());
    } else {
      cert = _certificates.where((c) => c['id'] == certId && c['schoolId'] == schoolId).firstOrNull;
    }
    if (cert == null) throw StateError('Certificate not found');
    final summary = cert['summary'] is Map ? Map<String, dynamic>.from(cert['summary'] as Map) : const <String, dynamic>{};
    return SimplePdf(
      title: '${cert['title'] ?? 'Official School Certificate'}',
      lines: [
        'Verification Code: ${cert['verifyCode']}',
        'Document Type: ${cert['documentType']}',
        'Student Name: ${cert['studentName']}',
        'Student ID: ${cert['studentId']}',
        'Academic Year: ${cert['academicYear']}',
        'Status: ${cert['status']}',
        for (final e in summary.entries) '${e.key}: ${e.value}',
        'Verify Online: /verify-document?code=${cert['verifyCode']}',
        'Checksum (SHA-256): ${cert['checksum']}',
      ],
    ).build();
  }

  // ── 3. LMS Virtual Classrooms, Forums & Lesson Plans ──────────────────────

  Future<List<Map<String, dynamic>>> listVirtualSessions(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_virtual_sessions WHERE school_id = :schoolId ORDER BY scheduled_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _virtualSessions.where((v) => v['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createVirtualSession(String schoolId, String hostName, Map<String, dynamic> body) async {
    final title = '${body['title'] ?? ''}'.trim();
    final url = '${body['meetingUrl'] ?? ''}'.trim();
    if (title.isEmpty || url.isEmpty) throw ArgumentError('title and meetingUrl are required');
    final record = {
      'id': _nextId('vsess'),
      'schoolId': schoolId,
      'className': '${body['className'] ?? 'Standard III'}',
      'subjectName': '${body['subjectName'] ?? 'Mathematics'}',
      'title': title,
      'provider': '${body['provider'] ?? 'MEET'}'.toUpperCase(),
      'meetingUrl': url,
      'scheduledAt': '${body['scheduledAt'] ?? DateTime.now().add(const Duration(hours: 2)).toIso8601String()}',
      'hostName': hostName,
      'status': 'SCHEDULED',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_virtual_sessions
          (id, school_id, class_name, subject_name, title, provider, meeting_url, scheduled_at, host_name, status)
        VALUES (:id, :schoolId, :cls, :subj, :title, :prov, :url, :sched, :host, 'SCHEDULED')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'title': title,
          'prov': record['provider'],
          'url': url,
          'sched': record['scheduledAt'],
          'host': hostName,
        },
      );
    } else {
      _virtualSessions.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listForumPosts(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_forum_posts WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _forumPosts.where((p) => p['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createForumPost(
    String schoolId,
    String authorId,
    String authorName,
    String authorRole,
    Map<String, dynamic> body,
  ) async {
    final title = '${body['title'] ?? 'Discussion'}'.trim();
    final content = '${body['body'] ?? ''}'.trim();
    if (content.isEmpty) throw ArgumentError('body is required');
    final record = {
      'id': _nextId('fpost'),
      'schoolId': schoolId,
      'className': '${body['className'] ?? 'Standard III'}',
      'subjectName': '${body['subjectName'] ?? 'General'}',
      'title': title,
      'body': content,
      'authorId': authorId,
      'authorName': authorName,
      'authorRole': authorRole,
      'parentPostId': body['parentPostId'],
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_forum_posts
          (id, school_id, class_name, subject_name, title, body, author_id, author_name, author_role, parent_post_id)
        VALUES (:id, :schoolId, :cls, :subj, :title, :body, :aid, :aname, :arole, :parent)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'title': title,
          'body': content,
          'aid': authorId,
          'aname': authorName,
          'arole': authorRole,
          'parent': body['parentPostId'],
        },
      );
    } else {
      _forumPosts.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listLessonPlans(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_lesson_plans WHERE school_id = :schoolId ORDER BY week_number ASC, class_name ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _lessonPlans.where((l) => l['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> upsertLessonPlan(String schoolId, String teacherId, Map<String, dynamic> body) async {
    final topic = '${body['topic'] ?? ''}'.trim();
    if (topic.isEmpty) throw ArgumentError('topic is required');
    final id = '${body['id'] ?? ''}'.trim().isNotEmpty ? '${body['id']}'.trim() : _nextId('lplan');
    final record = {
      'id': id,
      'schoolId': schoolId,
      'className': '${body['className'] ?? 'Standard III'}',
      'subjectName': '${body['subjectName'] ?? 'Mathematics'}',
      'weekNumber': _i(body['weekNumber'], 1),
      'topic': topic,
      'objectives': '${body['objectives'] ?? ''}',
      'status': '${body['status'] ?? 'PLANNED'}'.toUpperCase(),
      'teacherId': teacherId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_lesson_plans
          (id, school_id, class_name, subject_name, week_number, topic, objectives, status, teacher_id)
        VALUES (:id, :schoolId, :cls, :subj, :week, :topic, :obj, :status, :tid)
        ON DUPLICATE KEY UPDATE
          topic = VALUES(topic),
          objectives = VALUES(objectives),
          status = VALUES(status)
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'week': record['weekNumber'],
          'topic': topic,
          'obj': record['objectives'],
          'status': record['status'],
          'tid': teacherId,
        },
      );
    } else {
      _lessonPlans.removeWhere((e) => e['id'] == id);
      _lessonPlans.add(record);
    }
    return record;
  }

  // ── 4. Parent-Teacher Meetings (PTM) & Counseling/IEP ──────────────────────

  Future<List<Map<String, dynamic>>> listPtmSlots(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM ptm_slots WHERE school_id = :schoolId ORDER BY slot_date ASC, start_time ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _ptmSlots.where((s) => s['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createPtmSlot(String schoolId, String teacherId, String teacherName, Map<String, dynamic> body) async {
    final slotDate = '${body['slotDate'] ?? ''}'.trim();
    final startTime = '${body['startTime'] ?? '09:00'}'.trim();
    final endTime = '${body['endTime'] ?? '09:20'}'.trim();
    if (slotDate.isEmpty) throw ArgumentError('slotDate is required');
    final record = {
      'id': _nextId('ptm'),
      'schoolId': schoolId,
      'teacherId': '${body['teacherId'] ?? teacherId}',
      'teacherName': '${body['teacherName'] ?? teacherName}',
      'slotDate': slotDate,
      'startTime': startTime,
      'endTime': endTime,
      'locationOrLink': '${body['locationOrLink'] ?? 'Academic Block Room 2'}',
      'status': 'OPEN',
      'studentId': null,
      'parentId': null,
      'notes': null,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO ptm_slots (id, school_id, teacher_id, teacher_name, slot_date, start_time, end_time, location_or_link, status)
        VALUES (:id, :schoolId, :tid, :tname, :sdate, :stime, :etime, :loc, 'OPEN')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'tid': record['teacherId'],
          'tname': record['teacherName'],
          'sdate': slotDate,
          'stime': startTime,
          'etime': endTime,
          'loc': record['locationOrLink'],
        },
      );
    } else {
      _ptmSlots.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> bookPtmSlot(String schoolId, String parentId, Map<String, dynamic> body) async {
    final slotId = '${body['slotId'] ?? ''}'.trim();
    final studentId = '${body['studentId'] ?? ''}'.trim();
    if (slotId.isEmpty || studentId.isEmpty) throw ArgumentError('slotId and studentId are required');
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE ptm_slots
        SET status = 'BOOKED', student_id = :sid, parent_id = :pid, notes = :notes
        WHERE id = :id AND school_id = :schoolId AND status = 'OPEN'
        ''',
        {'id': slotId, 'schoolId': schoolId, 'sid': studentId, 'pid': parentId, 'notes': '${body['notes'] ?? ''}'},
      );
      final res = await _db.execute('SELECT * FROM ptm_slots WHERE id = :id LIMIT 1', {'id': slotId});
      if (res.rows.isEmpty) throw StateError('PTM slot not found');
      return _normalize(res.rows.first.assoc());
    }
    final idx = _ptmSlots.indexWhere((s) => s['id'] == slotId && s['schoolId'] == schoolId);
    if (idx < 0) throw StateError('PTM slot not found');
    if (_ptmSlots[idx]['status'] != 'OPEN') throw StateError('PTM slot is already booked');
    _ptmSlots[idx] = {
      ..._ptmSlots[idx],
      'status': 'BOOKED',
      'studentId': studentId,
      'parentId': parentId,
      'notes': '${body['notes'] ?? ''}',
    };
    return _ptmSlots[idx];
  }

  Future<List<Map<String, dynamic>>> listCounselingRecords(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM student_counseling_records WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _counseling.where((c) => c['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createCounselingRecord(String schoolId, String counselorId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final studentName = '${body['studentName'] ?? ''}'.trim();
    final notes = '${body['confidentialNotes'] ?? body['notes'] ?? ''}'.trim();
    if (studentId.isEmpty || notes.isEmpty) throw ArgumentError('studentId and confidentialNotes are required');
    final record = {
      'id': _nextId('cns'),
      'schoolId': schoolId,
      'studentId': studentId,
      'studentName': studentName.isEmpty ? studentId : studentName,
      'recordType': '${body['recordType'] ?? 'COUNSELING'}'.toUpperCase(),
      'confidentialNotes': notes,
      'accommodations': '${body['accommodations'] ?? ''}',
      'actionPlan': '${body['actionPlan'] ?? ''}',
      'counselorId': counselorId,
      'followUpDate': '${body['followUpDate'] ?? ''}',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO student_counseling_records
          (id, school_id, student_id, student_name, record_type, confidential_notes, accommodations, action_plan, counselor_id, follow_up_date)
        VALUES (:id, :schoolId, :sid, :sname, :rtype, :notes, :accom, :plan, :cid, :fdate)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'sid': studentId,
          'sname': record['studentName'],
          'rtype': record['recordType'],
          'notes': notes,
          'accom': record['accommodations'],
          'plan': record['actionPlan'],
          'cid': counselorId,
          'fdate': record['followUpDate'],
        },
      );
    } else {
      _counseling.add(record);
    }
    return record;
  }

  // ── 5. Cashless Campus Wallet & Canteen POS ────────────────────────────────

  Future<List<Map<String, dynamic>>> listWallets(String schoolId, {String? studentId}) async {
    if (_db != null) {
      final res = studentId == null
          ? await _db.execute(
              'SELECT * FROM campus_wallets WHERE school_id = :schoolId ORDER BY student_name ASC',
              {'schoolId': schoolId},
            )
          : await _db.execute(
              'SELECT * FROM campus_wallets WHERE school_id = :schoolId AND student_id = :sid',
              {'schoolId': schoolId, 'sid': studentId},
            );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _wallets
        .where((w) => w['schoolId'] == schoolId && (studentId == null || w['studentId'] == studentId))
        .toList();
  }

  Future<List<Map<String, dynamic>>> listWalletTransactions(String schoolId, {String? studentId}) async {
    if (_db != null) {
      final res = studentId == null
          ? await _db.execute(
              'SELECT * FROM campus_wallet_txns WHERE school_id = :schoolId ORDER BY created_at DESC LIMIT 100',
              {'schoolId': schoolId},
            )
          : await _db.execute(
              'SELECT * FROM campus_wallet_txns WHERE school_id = :schoolId AND student_id = :sid ORDER BY created_at DESC LIMIT 100',
              {'schoolId': schoolId, 'sid': studentId},
            );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _walletTxns
        .where((t) => t['schoolId'] == schoolId && (studentId == null || t['studentId'] == studentId))
        .toList();
  }

  Future<Map<String, dynamic>> topUpWallet(String schoolId, String actorId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final studentName = '${body['studentName'] ?? studentId}'.trim();
    final amount = _d(body['amountTzs']);
    if (studentId.isEmpty || amount <= 0) throw ArgumentError('studentId and positive amountTzs required');
    final dailyLimit = body['dailyLimitTzs'] != null ? _d(body['dailyLimitTzs'], 15000) : 15000.0;
    final txnId = _nextId('wtxn');
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO campus_wallets (id, school_id, student_id, student_name, card_uid, balance_tzs, daily_limit_tzs)
        VALUES (:wid, :schoolId, :sid, :sname, :cardUid, :amt, :lim)
        ON DUPLICATE KEY UPDATE
          balance_tzs = balance_tzs + VALUES(balance_tzs),
          card_uid = COALESCE(VALUES(card_uid), card_uid)
        ''',
        {
          'wid': _nextId('wal'),
          'schoolId': schoolId,
          'sid': studentId,
          'sname': studentName,
          'cardUid': body['cardUid'],
          'amt': amount,
          'lim': dailyLimit,
        },
      );
      final wres = await _db.execute(
        'SELECT * FROM campus_wallets WHERE school_id = :schoolId AND student_id = :sid LIMIT 1',
        {'schoolId': schoolId, 'sid': studentId},
      );
      final wallet = _normalize(wres.rows.first.assoc());
      await _db.execute(
        '''
        INSERT INTO campus_wallet_txns (id, school_id, wallet_id, student_id, txn_type, amount_tzs, description, actor_id)
        VALUES (:tid, :schoolId, :wid, :sid, 'TOPUP', :amt, :desc, :actor)
        ''',
        {
          'tid': txnId,
          'schoolId': schoolId,
          'wid': wallet['id'],
          'sid': studentId,
          'amt': amount,
          'desc': '${body['description'] ?? 'Parent Wallet Top-up'}',
          'actor': actorId,
        },
      );
      return wallet;
    }
    var idx = _wallets.indexWhere((w) => w['schoolId'] == schoolId && w['studentId'] == studentId);
    if (idx < 0) {
      _wallets.add({
        'id': _nextId('wal'),
        'schoolId': schoolId,
        'studentId': studentId,
        'studentName': studentName,
        'cardUid': body['cardUid'],
        'balanceTzs': 0.0,
        'dailyLimitTzs': dailyLimit,
      });
      idx = _wallets.length - 1;
    }
    _wallets[idx]['balanceTzs'] = _d(_wallets[idx]['balanceTzs']) + amount;
    _walletTxns.add({
      'id': txnId,
      'schoolId': schoolId,
      'walletId': _wallets[idx]['id'],
      'studentId': studentId,
      'txnType': 'TOPUP',
      'amountTzs': amount,
      'description': '${body['description'] ?? 'Parent Wallet Top-up'}',
      'actorId': actorId,
    });
    return _wallets[idx];
  }

  Future<Map<String, dynamic>> chargePosWallet(String schoolId, String actorId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final amount = _d(body['amountTzs']);
    final item = '${body['description'] ?? body['terminalType'] ?? 'CANTEEN_POS'}'.trim();
    if (studentId.isEmpty || amount <= 0) throw ArgumentError('studentId and positive amountTzs required');
    final txnType = '${body['txnType'] ?? 'CANTEEN_POS'}'.toUpperCase();

    if (_db != null) {
      final wres = await _db.execute(
        'SELECT * FROM campus_wallets WHERE school_id = :schoolId AND student_id = :sid LIMIT 1',
        {'schoolId': schoolId, 'sid': studentId},
      );
      if (wres.rows.isEmpty) throw StateError('Student wallet not found');
      final wallet = _normalize(wres.rows.first.assoc());
      final balance = _d(wallet['balanceTzs']);
      final limit = _d(wallet['dailyLimitTzs'], 15000);
      if (amount > limit) throw StateError('Purchase exceeds daily spend limit ($limit TZS)');
      if (balance < amount) throw StateError('Insufficient wallet balance ($balance TZS)');
      await _db.execute(
        'UPDATE campus_wallets SET balance_tzs = balance_tzs - :amt WHERE id = :wid',
        {'amt': amount, 'wid': wallet['id']},
      );
      await _db.execute(
        '''
        INSERT INTO campus_wallet_txns (id, school_id, wallet_id, student_id, txn_type, amount_tzs, description, actor_id)
        VALUES (:tid, :schoolId, :wid, :sid, :ttype, :amt, :desc, :actor)
        ''',
        {
          'tid': _nextId('wtxn'),
          'schoolId': schoolId,
          'wid': wallet['id'],
          'sid': studentId,
          'ttype': txnType,
          'amt': amount,
          'desc': item,
          'actor': actorId,
        },
      );
      final updated = await _db.execute('SELECT * FROM campus_wallets WHERE id = :wid LIMIT 1', {'wid': wallet['id']});
      return _normalize(updated.rows.first.assoc());
    }
    final idx = _wallets.indexWhere((w) => w['schoolId'] == schoolId && w['studentId'] == studentId);
    if (idx < 0) throw StateError('Student wallet not found');
    final balance = _d(_wallets[idx]['balanceTzs']);
    final limit = _d(_wallets[idx]['dailyLimitTzs'], 15000);
    if (amount > limit) throw StateError('Purchase exceeds daily spend limit');
    if (balance < amount) throw StateError('Insufficient wallet balance');
    _wallets[idx]['balanceTzs'] = balance - amount;
    _walletTxns.add({
      'id': _nextId('wtxn'),
      'schoolId': schoolId,
      'walletId': _wallets[idx]['id'],
      'studentId': studentId,
      'txnType': txnType,
      'amountTzs': amount,
      'description': item,
      'actorId': actorId,
    });
    return _wallets[idx];
  }

  // ── 6. General Store / Bookshop & Facilities Maintenance ───────────────────

  Future<List<Map<String, dynamic>>> listStoreItems(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM store_items WHERE school_id = :schoolId ORDER BY category ASC, name ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _storeItems.where((i) => i['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> upsertStoreItem(String schoolId, Map<String, dynamic> body) async {
    final name = '${body['name'] ?? ''}'.trim();
    if (name.isEmpty) throw ArgumentError('name is required');
    final id = '${body['id'] ?? ''}'.trim().isNotEmpty ? '${body['id']}'.trim() : _nextId('item');
    final record = {
      'id': id,
      'schoolId': schoolId,
      'sku': '${body['sku'] ?? 'SKU-${_seq + 100}'}'.trim(),
      'name': name,
      'category': '${body['category'] ?? 'Uniform'}'.trim(),
      'quantity': _i(body['quantity'], 0),
      'reorderLevel': _i(body['reorderLevel'], 10),
      'unitPriceTzs': _d(body['unitPriceTzs'], 0),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO store_items (id, school_id, sku, name, category, quantity, reorder_level, unit_price_tzs)
        VALUES (:id, :schoolId, :sku, :name, :cat, :qty, :reorder, :price)
        ON DUPLICATE KEY UPDATE
          quantity = VALUES(quantity),
          unit_price_tzs = VALUES(unit_price_tzs),
          reorder_level = VALUES(reorder_level)
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'sku': record['sku'],
          'name': name,
          'cat': record['category'],
          'qty': record['quantity'],
          'reorder': record['reorderLevel'],
          'price': record['unitPriceTzs'],
        },
      );
    } else {
      _storeItems.removeWhere((e) => e['id'] == id);
      _storeItems.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listStoreRequisitions(String schoolId, {String? requestedBy}) async {
    if (_db != null) {
      final hasFilter = requestedBy != null && requestedBy.trim().isNotEmpty;
      final res = await _db.execute(
        hasFilter
            ? 'SELECT * FROM store_requisitions WHERE school_id = :schoolId AND requested_by = :actor ORDER BY created_at DESC'
            : 'SELECT * FROM store_requisitions WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId, if (hasFilter) 'actor': requestedBy.trim()},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _storeReqs.where((r) {
      if (r['schoolId'] != schoolId) return false;
      if (requestedBy != null && requestedBy.trim().isNotEmpty && r['requestedBy'] != requestedBy.trim()) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<Map<String, dynamic>> createStoreRequisition(String schoolId, String actorId, Map<String, dynamic> body) async {
    final rawItemId = '${body['itemId'] ?? ''}'.trim();
    final itemName = '${body['itemName'] ?? rawItemId}'.trim();
    final qty = _i(body['quantity'], 0);
    if (itemName.isEmpty || qty <= 0) {
      throw ArgumentError('itemName and positive quantity required');
    }
    final requestType = '${body['requestType'] ?? ''}'.trim().toUpperCase();
    final isNewProcurement = rawItemId.isEmpty || requestType == 'PROCUREMENT';
    final itemId = rawItemId.isNotEmpty ? rawItemId : 'PROC-${DateTime.now().millisecondsSinceEpoch}';
    final initialStatus = isNewProcurement ? 'PROCUREMENT_REQUESTED' : 'PENDING';
    final notes = '${body['notes'] ?? body['justification'] ?? ''}'.trim();
    final requesterName = '${body['requesterName'] ?? ''}'.trim();
    final record = {
      'id': _nextId('sreq'),
      'schoolId': schoolId,
      'itemId': itemId,
      'itemName': itemName,
      'quantity': qty,
      'department': '${body['department'] ?? 'Academics'}'.trim(),
      'requestedBy': actorId,
      if (requesterName.isNotEmpty) 'requesterName': requesterName,
      if (notes.isNotEmpty) 'notes': notes,
      'status': initialStatus,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO store_requisitions
          (id, school_id, item_id, item_name, quantity, department, requested_by, requester_name, notes, status)
        VALUES
          (:id, :schoolId, :itemId, :itemName, :qty, :dept, :actor, :reqName, :notes, :status)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'itemId': itemId,
          'itemName': itemName,
          'qty': qty,
          'dept': record['department'],
          'actor': actorId,
          'reqName': requesterName.isEmpty ? null : requesterName,
          'notes': notes.isEmpty ? null : notes,
          'status': initialStatus,
        },
      );
    } else {
      _storeReqs.insert(0, record);
    }
    return record;
  }

  Future<Map<String, dynamic>> decideStoreRequisition(String schoolId, String actorId, Map<String, dynamic> body) async {
    final reqId = '${body['requisitionId'] ?? ''}'.trim();
    final action = '${body['action'] ?? ''}'.trim().toUpperCase();
    final approve = body['approve'] != false;
    final String status;
    if (action == 'NEEDS_PROCUREMENT' || action == 'PROCUREMENT_REQUESTED') {
      status = 'PROCUREMENT_REQUESTED';
    } else if (action == 'REJECT' || !approve) {
      status = 'REJECTED';
    } else {
      status = 'ISSUED';
    }
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM store_requisitions WHERE id = :id AND school_id = :schoolId LIMIT 1',
        {'id': reqId, 'schoolId': schoolId},
      );
      if (res.rows.isEmpty) throw StateError('Requisition not found');
      final req = _normalize(res.rows.first.assoc());
      if (status == 'ISSUED' && (req['status'] == 'PENDING' || req['status'] == 'PROCUREMENT_REQUESTED')) {
        await _db.execute(
          'UPDATE store_items SET quantity = GREATEST(0, quantity - :qty) WHERE id = :itemId AND school_id = :schoolId',
          {'qty': _i(req['quantity'], 1), 'itemId': req['itemId'], 'schoolId': schoolId},
        );
      }
      await _db.execute(
        'UPDATE store_requisitions SET status = :status, approved_by = :actor WHERE id = :id',
        {'status': status, 'actor': actorId, 'id': reqId},
      );
      final updated = await _db.execute('SELECT * FROM store_requisitions WHERE id = :id LIMIT 1', {'id': reqId});
      return _normalize(updated.rows.first.assoc());
    }
    final idx = _storeReqs.indexWhere((r) => r['id'] == reqId && r['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Requisition not found');
    _storeReqs[idx]['status'] = status;
    _storeReqs[idx]['approvedBy'] = actorId;
    if (status == 'ISSUED') {
      final iIdx = _storeItems.indexWhere((i) => i['id'] == _storeReqs[idx]['itemId']);
      if (iIdx >= 0) {
        final cur = _i(_storeItems[iIdx]['quantity']);
        final dec = _i(_storeReqs[idx]['quantity'], 1);
        _storeItems[iIdx]['quantity'] = cur > dec ? cur - dec : 0;
      }
    }
    return _storeReqs[idx];
  }

  Future<Map<String, dynamic>> convertRequisitionToPo(
    String schoolId,
    String actorId,
    Map<String, dynamic> body,
  ) async {
    if (_poCreator == null) {
      throw StateError('Purchase Order service is not configured');
    }
    final reqId = '${body['requisitionId'] ?? ''}'.trim();
    if (reqId.isEmpty) throw ArgumentError('requisitionId is required');
    final all = await listStoreRequisitions(schoolId);
    final req = all.where((r) => r['id'] == reqId).firstOrNull;
    if (req == null) throw StateError('Requisition not found');
    if ('${req['status']}' == 'PO_CREATED' || '${req['status']}' == 'REJECTED') {
      throw StateError('Requisition is already ${req['status']}');
    }
    final qty = _i(req['quantity'], 1);
    final totalTzs = _d(body['totalTzs'], 0);
    if (totalTzs <= 0) throw ArgumentError('Positive totalTzs is required for PO');
    final vendorName = '${body['vendorName'] ?? ''}'.trim();
    if (vendorName.isEmpty) throw ArgumentError('vendorName is required');

    final po = await _poCreator!(schoolId, actorId, {
      'vendorId': body['vendorId'],
      'vendorName': vendorName,
      'department': '${body['department'] ?? req['department'] ?? 'General'}',
      'totalTzs': totalTzs,
      'submitNow': body['submitNow'] != false,
      'allowOverBudgetOverride': body['allowOverBudgetOverride'] == true,
      'items': [
        {
          'requisitionId': reqId,
          'itemId': req['itemId'],
          'name': req['itemName'],
          'qty': qty,
          'unitCostTzs': totalTzs / qty,
        },
      ],
    });
    final poId = '${po['id'] ?? ''}';
    if (_db != null) {
      await _db.execute(
        "UPDATE store_requisitions SET status = 'PO_CREATED', po_id = :poId, approved_by = :actor WHERE id = :id AND school_id = :schoolId",
        {'poId': poId, 'actor': actorId, 'id': reqId, 'schoolId': schoolId},
      );
    } else {
      final idx = _storeReqs.indexWhere((r) => r['id'] == reqId && r['schoolId'] == schoolId);
      if (idx >= 0) {
        _storeReqs[idx]['status'] = 'PO_CREATED';
        _storeReqs[idx]['poId'] = poId;
        _storeReqs[idx]['approvedBy'] = actorId;
      }
    }
    return {
      'requisition': {...req, 'status': 'PO_CREATED', 'poId': poId},
      'purchaseOrder': po,
    };
  }

  Future<List<Map<String, dynamic>>> listFacilityTickets(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM facility_tickets WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _tickets.where((t) => t['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createFacilityTicket(String schoolId, String actorId, Map<String, dynamic> body) async {
    final title = '${body['title'] ?? ''}'.trim();
    final location = '${body['location'] ?? 'Main Block'}'.trim();
    if (title.isEmpty) throw ArgumentError('title is required');
    final record = {
      'id': _nextId('fix'),
      'schoolId': schoolId,
      'category': '${body['category'] ?? 'MAINTENANCE'}'.toUpperCase(),
      'location': location,
      'title': title,
      'description': '${body['description'] ?? ''}',
      'priority': '${body['priority'] ?? 'NORMAL'}'.toUpperCase(),
      'status': 'OPEN',
      'reportedBy': actorId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO facility_tickets (id, school_id, category, location, title, description, priority, status, reported_by)
        VALUES (:id, :schoolId, :cat, :loc, :title, :desc, :prio, 'OPEN', :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cat': record['category'],
          'loc': location,
          'title': title,
          'desc': record['description'],
          'prio': record['priority'],
          'actor': actorId,
        },
      );
    } else {
      _tickets.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> updateFacilityTicketStatus(String schoolId, String actorId, Map<String, dynamic> body) async {
    final id = '${body['ticketId'] ?? ''}'.trim();
    final status = '${body['status'] ?? 'RESOLVED'}'.toUpperCase();
    final notes = '${body['resolutionNotes'] ?? ''}'.trim();
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE facility_tickets
        SET status = :status, assigned_to = COALESCE(:actor, assigned_to), resolution_notes = :notes
        WHERE id = :id AND school_id = :schoolId
        ''',
        {'id': id, 'schoolId': schoolId, 'status': status, 'actor': actorId, 'notes': notes},
      );
      final res = await _db.execute('SELECT * FROM facility_tickets WHERE id = :id LIMIT 1', {'id': id});
      if (res.rows.isEmpty) throw StateError('Ticket not found');
      return _normalize(res.rows.first.assoc());
    }
    final idx = _tickets.indexWhere((t) => t['id'] == id && t['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Ticket not found');
    _tickets[idx] = {..._tickets[idx], 'status': status, 'assignedTo': actorId, 'resolutionNotes': notes};
    return _tickets[idx];
  }

  // ── 7. Guardian Gate Pickups & Parental Consents ───────────────────────────

  Future<List<Map<String, dynamic>>> listGuardianPickups(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM guardian_pickups WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _pickups.where((p) => p['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createGuardianPickup(String schoolId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final guardianName = '${body['guardianName'] ?? ''}'.trim();
    if (studentId.isEmpty || guardianName.isEmpty) throw ArgumentError('studentId and guardianName are required');
    final otp = '${100000 + Random.secure().nextInt(899999)}';
    final record = {
      'id': _nextId('gp'),
      'schoolId': schoolId,
      'studentId': studentId,
      'studentName': '${body['studentName'] ?? studentId}',
      'guardianName': guardianName,
      'guardianPhone': '${body['guardianPhone'] ?? ''}',
      'idNumber': '${body['idNumber'] ?? 'NIDA-PENDING'}',
      'pickupOtp': otp,
      'status': 'PENDING',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO guardian_pickups (id, school_id, student_id, student_name, guardian_name, guardian_phone, id_number, pickup_otp, status)
        VALUES (:id, :schoolId, :sid, :sname, :gname, :gphone, :idnum, :otp, 'PENDING')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'sid': studentId,
          'sname': record['studentName'],
          'gname': guardianName,
          'gphone': record['guardianPhone'],
          'idnum': record['idNumber'],
          'otp': otp,
        },
      );
    } else {
      _pickups.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> verifyGuardianPickup(String schoolId, String actorId, Map<String, dynamic> body) async {
    final id = '${body['pickupId'] ?? ''}'.trim();
    final otp = '${body['pickupOtp'] ?? ''}'.trim();
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM guardian_pickups WHERE id = :id AND school_id = :schoolId LIMIT 1',
        {'id': id, 'schoolId': schoolId},
      );
      if (res.rows.isEmpty) throw StateError('Pickup authorization not found');
      final row = _normalize(res.rows.first.assoc());
      if (otp.isNotEmpty && '${row['pickupOtp']}' != otp) {
        throw ArgumentError('Invalid pickup verification OTP');
      }
      await _db.execute(
        "UPDATE guardian_pickups SET status = 'RELEASED', verified_by = :actor, verified_at = NOW() WHERE id = :id",
        {'id': id, 'actor': actorId},
      );
      final updated = await _db.execute('SELECT * FROM guardian_pickups WHERE id = :id LIMIT 1', {'id': id});
      return _normalize(updated.rows.first.assoc());
    }
    final idx = _pickups.indexWhere((p) => p['id'] == id && p['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Pickup authorization not found');
    if (otp.isNotEmpty && '${_pickups[idx]['pickupOtp']}' != otp) {
      throw ArgumentError('Invalid pickup verification OTP');
    }
    _pickups[idx]['status'] = 'RELEASED';
    _pickups[idx]['verifiedBy'] = actorId;
    return _pickups[idx];
  }

  Future<List<Map<String, dynamic>>> listParentalConsents(String schoolId, {String? studentId}) async {
    if (_db != null) {
      final res = studentId == null
          ? await _db.execute(
              'SELECT * FROM parental_consents WHERE school_id = :schoolId ORDER BY updated_at DESC',
              {'schoolId': schoolId},
            )
          : await _db.execute(
              'SELECT * FROM parental_consents WHERE school_id = :schoolId AND student_id = :sid',
              {'schoolId': schoolId, 'sid': studentId},
            );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _consents
        .where((c) => c['schoolId'] == schoolId && (studentId == null || c['studentId'] == studentId))
        .toList();
  }

  Future<Map<String, dynamic>> upsertParentalConsent(String schoolId, String parentId, Map<String, dynamic> body) async {
    final studentId = '${body['studentId'] ?? ''}'.trim();
    final consentType = '${body['consentType'] ?? 'MEDIA_PHOTO'}'.trim().toUpperCase();
    if (studentId.isEmpty) throw ArgumentError('studentId is required');
    final granted = body['granted'] != false;
    final record = {
      'id': _nextId('cons'),
      'schoolId': schoolId,
      'studentId': studentId,
      'parentId': parentId,
      'consentType': consentType,
      'granted': granted,
      'notes': '${body['notes'] ?? ''}',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO parental_consents (id, school_id, student_id, parent_id, consent_type, granted, notes)
        VALUES (:id, :schoolId, :sid, :pid, :ctype, :granted, :notes)
        ON DUPLICATE KEY UPDATE
          granted = VALUES(granted),
          notes = VALUES(notes),
          parent_id = VALUES(parent_id)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'sid': studentId,
          'pid': parentId,
          'ctype': consentType,
          'granted': granted ? 1 : 0,
          'notes': record['notes'],
        },
      );
    } else {
      _consents.removeWhere((c) => c['schoolId'] == schoolId && c['studentId'] == studentId && c['consentType'] == consentType);
      _consents.add(record);
    }
    return record;
  }

  // ── 8. Financial Statements, Budgets, Asset Depreciation & Reconcile ───────

  Future<List<Map<String, dynamic>>> listBudgets(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM finance_budgets WHERE school_id = :schoolId ORDER BY fiscal_year DESC, department ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _budgets.where((b) => b['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> upsertBudget(String schoolId, Map<String, dynamic> body) async {
    final dept = '${body['department'] ?? 'Academics'}'.trim();
    final code = '${body['accountCode'] ?? '5000'}'.trim();
    final year = '${body['fiscalYear'] ?? DateTime.now().year}'.trim();
    final allocated = _d(body['allocatedTzs']);
    final record = {
      'id': _nextId('bdg'),
      'schoolId': schoolId,
      'department': dept,
      'accountCode': code,
      'fiscalYear': year,
      'allocatedTzs': allocated,
      'notes': '${body['notes'] ?? ''}',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO finance_budgets (id, school_id, department, account_code, fiscal_year, allocated_tzs, notes)
        VALUES (:id, :schoolId, :dept, :code, :year, :alloc, :notes)
        ON DUPLICATE KEY UPDATE
          allocated_tzs = VALUES(allocated_tzs),
          notes = VALUES(notes)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'dept': dept,
          'code': code,
          'year': year,
          'alloc': allocated,
          'notes': record['notes'],
        },
      );
    } else {
      _budgets.removeWhere(
        (b) => b['schoolId'] == schoolId && b['department'] == dept && b['accountCode'] == code && b['fiscalYear'] == year,
      );
      _budgets.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> computeFinancialStatements(String schoolId) async {
    final budgets = await listBudgets(schoolId);
    final entries = <Map<String, dynamic>>[];
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM gl_journal_entries WHERE school_id = :schoolId',
        {'schoolId': schoolId},
      );
      entries.addAll(res.rows.map((r) => _normalize(r.assoc())));
    }

    var totalDebits = 0.0;
    var totalCredits = 0.0;
    final accountBalances = <String, ({double debit, double credit})>{};
    for (final entry in entries) {
      totalDebits += _d(entry['totalDebit']);
      totalCredits += _d(entry['totalCredit']);
      final lines = entry['lines'] is List ? (entry['lines'] as List) : const [];
      for (final raw in lines.whereType<Map>()) {
        final code = '${raw['accountCode'] ?? '1000'}'.trim();
        final d = _d(raw['debit']);
        final c = _d(raw['credit']);
        final prev = accountBalances[code] ?? (debit: 0.0, credit: 0.0);
        accountBalances[code] = (debit: prev.debit + d, credit: prev.credit + c);
      }
    }

    var totalAssets = 0.0;
    var totalLiabilities = 0.0;
    var totalEquity = 0.0;
    var totalRevenue = 0.0;
    var totalExpenses = 0.0;
    var operatingCashIn = 0.0;
    var operatingCashOut = 0.0;
    var investingCashFlow = 0.0;
    var financingCashFlow = 0.0;

    if (entries.isEmpty && _db == null) {
      entries.addAll(_inMemoryGlEntries.where((g) => g['schoolId'] == schoolId));
      totalDebits = entries.fold<double>(0, (s, e) => s + _d(e['totalDebit']));
      totalCredits = entries.fold<double>(0, (s, e) => s + _d(e['totalCredit']));
      for (final entry in entries) {
        final lines = entry['lines'] is List ? (entry['lines'] as List) : const [];
        for (final raw in lines.whereType<Map>()) {
          final code = '${raw['accountCode'] ?? '1000'}'.trim();
          final d = _d(raw['debit']);
          final c = _d(raw['credit']);
          final prev = accountBalances[code] ?? (debit: 0.0, credit: 0.0);
          accountBalances[code] = (debit: prev.debit + d, credit: prev.credit + c);
        }
      }
    }

    for (final e in accountBalances.entries) {
      final code = e.key;
      final netDebit = e.value.debit - e.value.credit;
      final netCredit = e.value.credit - e.value.debit;
      if (code.startsWith('1')) {
        totalAssets += netDebit;
      } else if (code.startsWith('2')) {
        totalLiabilities += netCredit;
      } else if (code.startsWith('3')) {
        totalEquity += netCredit;
      } else if (code.startsWith('4')) {
        totalRevenue += netCredit;
      } else {
        totalExpenses += netDebit;
      }
    }

    for (final entry in entries) {
      final lines = entry['lines'] is List ? (entry['lines'] as List) : const [];
      var hasCashIn = false;
      var hasCashOut = false;
      var cashDelta = 0.0;
      var counterpartPrefix = '';
      for (final raw in lines.whereType<Map>()) {
        final code = '${raw['accountCode'] ?? ''}'.trim();
        final d = _d(raw['debit']);
        final c = _d(raw['credit']);
        if (code.startsWith('10') || code.startsWith('11')) {
          cashDelta += d - c;
          if (d > 0) hasCashIn = true;
          if (c > 0) hasCashOut = true;
        } else if (counterpartPrefix.isEmpty && code.isNotEmpty) {
          counterpartPrefix = code.substring(0, 1);
        }
      }
      if (cashDelta == 0) continue;
      if (counterpartPrefix == '1') {
        investingCashFlow += cashDelta;
      } else if (counterpartPrefix == '3') {
        financingCashFlow += cashDelta;
      } else {
        if (hasCashIn && cashDelta > 0) operatingCashIn += cashDelta;
        if (hasCashOut && cashDelta < 0) operatingCashOut += cashDelta.abs();
      }
    }
    if (operatingCashIn == 0 && operatingCashOut == 0 && (totalRevenue > 0 || totalExpenses > 0)) {
      operatingCashIn = totalRevenue;
      operatingCashOut = totalExpenses;
    }
    final netOperating = operatingCashIn - operatingCashOut;

    final budgetVariance = budgets.map((b) {
      final code = '${b['accountCode'] ?? '5000'}';
      final allocated = _d(b['allocatedTzs']);
      final bal = accountBalances[code];
      final actual = bal == null ? 0.0 : (bal.debit - bal.credit).abs();
      return {
        ...b,
        'actualTzs': actual,
        'remainingTzs': allocated - actual,
      };
    }).toList();

    return {
      'schoolId': schoolId,
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'trialBalance': {
        'totalDebits': totalDebits,
        'totalCredits': totalCredits,
        'balanced': (totalDebits - totalCredits).abs() < 0.01,
      },
      'incomeStatement': {
        'revenueTzs': totalRevenue,
        'expensesTzs': totalExpenses,
        'netSurplusTzs': totalRevenue - totalExpenses,
      },
      'balanceSheet': {
        'assetsTzs': totalAssets,
        'liabilitiesTzs': totalLiabilities,
        'equityPlusSurplusTzs': totalEquity + (totalRevenue - totalExpenses),
      },
      'cashFlowStatement': {
        'operatingInflowsTzs': operatingCashIn,
        'operatingOutflowsTzs': operatingCashOut,
        'netOperatingCashFlowTzs': netOperating,
        'investingCashFlowTzs': investingCashFlow,
        'financingCashFlowTzs': financingCashFlow,
        'netCashChangeTzs': netOperating + investingCashFlow + financingCashFlow,
      },
      'budgetVsActual': budgetVariance,
    };
  }

  Future<Map<String, dynamic>> computeConsolidatedStatements({required List<String> schoolIds}) async {
    final ids = schoolIds.toSet().where((s) => s.isNotEmpty).toList()..sort();
    final perSchool = <Map<String, dynamic>>[];
    var rev = 0.0;
    var exp = 0.0;
    var assets = 0.0;
    var liabilities = 0.0;
    var netCash = 0.0;
    for (final sid in ids) {
      final st = await computeFinancialStatements(sid);
      perSchool.add(st);
      final inc = st['incomeStatement'] as Map<String, dynamic>;
      final bs = st['balanceSheet'] as Map<String, dynamic>;
      final cf = st['cashFlowStatement'] as Map<String, dynamic>;
      rev += _d(inc['revenueTzs']);
      exp += _d(inc['expensesTzs']);
      assets += _d(bs['assetsTzs']);
      liabilities += _d(bs['liabilitiesTzs']);
      netCash += _d(cf['netCashChangeTzs']);
    }
    return {
      'schoolIds': ids,
      'generatedAt': DateTime.now().toUtc().toIso8601String(),
      'consolidated': {
        'revenueTzs': rev,
        'expensesTzs': exp,
        'netSurplusTzs': rev - exp,
        'assetsTzs': assets,
        'liabilitiesTzs': liabilities,
        'netCashChangeTzs': netCash,
      },
      'schools': perSchool,
    };
  }

  Future<List<Map<String, dynamic>>> listFiscalPeriods(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM finance_fiscal_periods WHERE school_id = :schoolId ORDER BY start_date DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _fiscalPeriods.where((p) => p['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> closeFiscalPeriod(
    String schoolId,
    String actorId, {
    required String periodKey,
    required String startDate,
    required String endDate,
    String? notes,
  }) async {
    final key = periodKey.trim();
    final start = startDate.trim();
    final end = endDate.trim();
    if (key.isEmpty || start.isEmpty || end.isEmpty) {
      throw ArgumentError('periodKey, startDate, and endDate are required');
    }
    final record = {
      'id': _nextId('fp'),
      'schoolId': schoolId,
      'periodKey': key,
      'startDate': start,
      'endDate': end,
      'status': 'LOCKED',
      'lockedBy': actorId,
      'lockedAt': DateTime.now().toUtc().toIso8601String(),
      'notes': notes ?? '',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO finance_fiscal_periods (id, school_id, period_key, start_date, end_date, status, locked_by, locked_at, notes)
        VALUES (:id, :schoolId, :key, :start, :end, 'LOCKED', :actor, NOW(), :notes)
        ON DUPLICATE KEY UPDATE
          start_date = VALUES(start_date),
          end_date = VALUES(end_date),
          status = 'LOCKED',
          locked_by = VALUES(locked_by),
          locked_at = NOW(),
          notes = VALUES(notes)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'key': key,
          'start': start,
          'end': end,
          'actor': actorId,
          'notes': record['notes'],
        },
      );
    } else {
      _fiscalPeriods.removeWhere((p) => p['schoolId'] == schoolId && p['periodKey'] == key);
      _fiscalPeriods.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> reopenFiscalPeriod(
    String schoolId,
    String actorId, {
    required String periodKey,
    String? reason,
  }) async {
    final key = periodKey.trim();
    if (key.isEmpty) throw ArgumentError('periodKey is required');
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE finance_fiscal_periods
        SET status = 'OPEN', reopened_by = :actor, reopened_at = NOW(), notes = COALESCE(:reason, notes)
        WHERE school_id = :schoolId AND period_key = :key
        ''',
        {'schoolId': schoolId, 'key': key, 'actor': actorId, 'reason': reason},
      );
      final updated = (await listFiscalPeriods(schoolId)).where((p) => p['periodKey'] == key).firstOrNull;
      if (updated == null) throw StateError('Fiscal period not found: $key');
      return updated;
    }
    final idx = _fiscalPeriods.indexWhere((p) => p['schoolId'] == schoolId && p['periodKey'] == key);
    if (idx < 0) throw StateError('Fiscal period not found: $key');
    final next = {
      ..._fiscalPeriods[idx],
      'status': 'OPEN',
      'reopenedBy': actorId,
      'reopenedAt': DateTime.now().toUtc().toIso8601String(),
      if (reason != null) 'notes': reason,
    };
    _fiscalPeriods[idx] = next;
    return next;
  }

  Future<void> assertDateInOpenPeriod(String schoolId, String isoDate) async {
    final day = isoDate.trim().length >= 10 ? isoDate.trim().substring(0, 10) : DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final periods = await listFiscalPeriods(schoolId);
    for (final p in periods) {
      if ('${p['status']}'.toUpperCase() != 'LOCKED') continue;
      final start = '${p['startDate'] ?? ''}';
      final end = '${p['endDate'] ?? ''}';
      if (start.isNotEmpty && end.isNotEmpty && day.compareTo(start) >= 0 && day.compareTo(end) <= 0) {
        throw StateError('Fiscal period ${p['periodKey']} ($start to $end) is LOCKED');
      }
    }
  }

  Future<Map<String, dynamic>> runMonthlyAssetDepreciation(String schoolId, String actorId) async {
    var monthlyCharge = 0.0;
    var assetCount = 0;
    if (_db != null) {
      final res = await _db.execute(
        'SELECT purchase_cost_tzs, depreciation_rate_pct FROM school_assets WHERE school_id = :schoolId',
        {'schoolId': schoolId},
      );
      for (final r in res.rows) {
        final m = r.assoc();
        final cost = _d(m['purchase_cost_tzs']);
        final rate = _d(m['depreciation_rate_pct']);
        if (cost > 0 && rate > 0) {
          monthlyCharge += double.parse(((cost * (rate / 100.0)) / 12.0).toStringAsFixed(2));
          assetCount++;
        }
      }
      if (monthlyCharge > 0) {
        final lines = [
          {'accountCode': '5200', 'debit': monthlyCharge, 'credit': 0},
          {'accountCode': '1590', 'debit': 0, 'credit': monthlyCharge},
        ];
        await _db.execute(
          '''
          INSERT INTO gl_journal_entries (id, school_id, reference, description, lines_json, total_debit, total_credit, posted_by)
          VALUES (:id, :schoolId, :ref, :desc, :lines, :amt, :amt, :actor)
          ''',
          {
            'id': _nextId('gl'),
            'schoolId': schoolId,
            'ref': 'DEPR-${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
            'desc': 'Monthly Fixed Asset Depreciation ($assetCount assets)',
            'lines': jsonEncode(lines),
            'amt': monthlyCharge,
            'actor': actorId,
          },
        );
      }
    }
    return {
      'schoolId': schoolId,
      'assetsDepreciated': assetCount,
      'monthlyDepreciationTzs': monthlyCharge,
      'postedToGl': monthlyCharge > 0,
    };
  }

  Future<Map<String, dynamic>> reconcileBankStatement(
    String schoolId,
    Map<String, dynamic> body, {
    String actorId = 'system',
  }) async {
    final recType = '${body['reconciliationType'] ?? 'BANK'}'.trim().toUpperCase();
    final accountName = '${body['accountName'] ?? (recType == 'CONTROL_NUMBER' ? 'Control Number Clearing' : 'NMB Operating Account')}'.trim();
    final statementDate = '${body['statementDate'] ?? DateTime.now().toUtc().toIso8601String().substring(0, 10)}'.trim();
    final bankLines = (body['lines'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final knownAmounts = <double>[];
    final knownControls = <String>{};
    if (_db != null) {
      final res = await _db.execute(
        'SELECT reference, total_debit FROM gl_journal_entries WHERE school_id = :schoolId',
        {'schoolId': schoolId},
      );
      for (final r in res.rows) {
        final m = r.assoc();
        knownAmounts.add(_d(m['total_debit']));
        final glRef = '${m['reference'] ?? ''}'.trim().toUpperCase();
        if (glRef.isNotEmpty) knownControls.add(glRef);
      }
      final pRes = await _db.execute(
        '''
        SELECT p.control_number, p.reference_no, p.amount
        FROM payments p
        JOIN invoices i ON i.id = p.invoice_id
        JOIN students s ON s.id = i.student_id
        WHERE s.school_id = :schoolId AND p.status <> 'VOIDED'
        ''',
        {'schoolId': schoolId},
      );
      for (final r in pRes.rows) {
        final m = r.assoc();
        final cn = '${m['control_number'] ?? ''}'.trim().toUpperCase();
        final rn = '${m['reference_no'] ?? ''}'.trim().toUpperCase();
        if (cn.isNotEmpty) knownControls.add(cn);
        if (rn.isNotEmpty) knownControls.add(rn);
        knownAmounts.add(_d(m['amount']));
      }
    } else {
      for (final g in _inMemoryGlEntries.where((e) => e['schoolId'] == schoolId)) {
        knownAmounts.add(_d(g['totalDebit']));
        final glRef = '${g['reference'] ?? ''}'.trim().toUpperCase();
        if (glRef.isNotEmpty) knownControls.add(glRef);
      }
    }
    final extraRefs = (body['knownReferences'] as List<dynamic>? ?? const [])
        .map((e) => '$e'.trim().toUpperCase())
        .where((e) => e.isNotEmpty);
    knownControls.addAll(extraRefs);
    final extraAmts = (body['knownAmounts'] as List<dynamic>? ?? const [])
        .map(_d)
        .where((e) => e > 0);
    knownAmounts.addAll(extraAmts);

    final matched = <Map<String, dynamic>>[];
    final unmatched = <Map<String, dynamic>>[];
    var statementTotal = 0.0;
    var matchedTotal = 0.0;
    for (final line in bankLines) {
      final amt = _d(line['amountTzs'] ?? line['amount']).abs();
      statementTotal += amt;
      final ctrl = '${line['controlNumber'] ?? line['reference'] ?? ''}'.trim().toUpperCase();
      final refHit = ctrl.isNotEmpty && knownControls.contains(ctrl);
      final amtHit = knownAmounts.any((k) => (k - amt).abs() < 0.01);
      if (refHit || (recType != 'CONTROL_NUMBER' && amtHit) || (ctrl.isEmpty && amtHit)) {
        matched.add({...line, 'status': 'MATCHED', 'matchBasis': refHit ? 'REFERENCE_OR_CONTROL' : 'AMOUNT'});
        matchedTotal += amt;
      } else {
        unmatched.add({...line, 'status': 'UNMATCHED'});
      }
    }
    final statementBalance = body['statementBalanceTzs'] != null ? _d(body['statementBalanceTzs']) : statementTotal;
    final ledgerBalance = body['ledgerBalanceTzs'] != null ? _d(body['ledgerBalanceTzs']) : matchedTotal;
    final variance = double.parse((statementBalance - ledgerBalance).toStringAsFixed(2));
    final record = {
      'id': _nextId('rec'),
      'schoolId': schoolId,
      'reconciliationType': recType,
      'accountName': accountName,
      'statementDate': statementDate,
      'statementBalanceTzs': statementBalance,
      'ledgerBalanceTzs': ledgerBalance,
      'varianceTzs': variance,
      'totalStatementLines': bankLines.length,
      'matchedCount': matched.length,
      'unmatchedCount': unmatched.length,
      'matched': matched,
      'unmatched': unmatched,
      'status': unmatched.isEmpty && variance.abs() < 0.01 ? 'RECONCILED' : 'WITH_VARIANCE',
      'reconciledBy': actorId,
      'reconciledAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO bank_reconciliations
          (id, school_id, reconciliation_type, account_name, statement_date, statement_balance_tzs, ledger_balance_tzs, variance_tzs, matched_count, unmatched_count, matched_references_json, unmatched_items_json, status, reconciled_by)
        VALUES
          (:id, :schoolId, :type, :acct, :sdate, :sbal, :lbal, :var, :mc, :uc, :matched, :unmatched, :status, :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'type': recType,
          'acct': accountName,
          'sdate': statementDate,
          'sbal': statementBalance,
          'lbal': ledgerBalance,
          'var': variance,
          'mc': matched.length,
          'uc': unmatched.length,
          'matched': jsonEncode(matched),
          'unmatched': jsonEncode(unmatched),
          'status': record['status'],
          'actor': actorId,
        },
      );
    } else {
      _bankReconciliations.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listBankReconciliations(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM bank_reconciliations WHERE school_id = :schoolId ORDER BY reconciled_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _bankReconciliations.where((r) => r['schoolId'] == schoolId).toList();
  }

  // ── 8b. Petty Cash Voucher Approval & Disbursement ────────────────────────

  Future<List<Map<String, dynamic>>> listPettyCashVouchers(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM petty_cash_vouchers WHERE school_id = :schoolId ORDER BY requested_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _pettyCashVouchers.where((v) => v['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createPettyCashVoucher(
    String schoolId,
    String actorId,
    Map<String, dynamic> body,
  ) async {
    final payee = '${body['payeeName'] ?? ''}'.trim();
    final purpose = '${body['purpose'] ?? ''}'.trim();
    final amount = _d(body['amountTzs']);
    if (payee.isEmpty || purpose.isEmpty || amount <= 0) {
      throw ArgumentError('payeeName, purpose, and positive amountTzs are required');
    }
    final record = {
      'id': _nextId('pcv'),
      'schoolId': schoolId,
      'voucherNumber': '${body['voucherNumber'] ?? 'PCV-${1000 + _seq}'}',
      'payeeName': payee,
      'purpose': purpose,
      'amountTzs': amount,
      'expenseAccountCode': '${body['expenseAccountCode'] ?? '5200'}',
      'status': 'PENDING_APPROVAL',
      'requestedBy': actorId,
      'requestedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO petty_cash_vouchers
          (id, school_id, voucher_number, payee_name, purpose, amount_tzs, expense_account_code, status, requested_by)
        VALUES
          (:id, :schoolId, :num, :payee, :purpose, :amt, :acct, 'PENDING_APPROVAL', :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'num': record['voucherNumber'],
          'payee': payee,
          'purpose': purpose,
          'amt': amount,
          'acct': record['expenseAccountCode'],
          'actor': actorId,
        },
      );
    } else {
      _pettyCashVouchers.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> decidePettyCashVoucher(
    String schoolId,
    String voucherId,
    String actorId, {
    required bool approve,
    String? reason,
  }) async {
    final list = await listPettyCashVouchers(schoolId);
    final voucher = list.where((v) => v['id'] == voucherId).firstOrNull;
    if (voucher == null) throw StateError('Petty cash voucher not found');
    if (voucher['requestedBy'] == actorId) {
      throw StateError('Segregation of Duties violation: requester cannot approve own petty cash voucher');
    }
    if (voucher['status'] != 'PENDING_APPROVAL') {
      throw StateError('Only PENDING_APPROVAL petty cash vouchers can be decided');
    }
    final nextStatus = approve ? 'APPROVED' : 'REJECTED';
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE petty_cash_vouchers
        SET status = :status, approved_by = :actor, approved_at = NOW(), rejected_reason = :reason
        WHERE id = :id AND school_id = :schoolId
        ''',
        {
          'id': voucherId,
          'schoolId': schoolId,
          'status': nextStatus,
          'actor': actorId,
          'reason': approve ? null : (reason ?? 'Rejected'),
        },
      );
      return {...voucher, 'status': nextStatus, 'approvedBy': actorId};
    }
    final idx = _pettyCashVouchers.indexWhere((v) => v['id'] == voucherId && v['schoolId'] == schoolId);
    final updated = {
      ..._pettyCashVouchers[idx],
      'status': nextStatus,
      'approvedBy': actorId,
      'approvedAt': DateTime.now().toUtc().toIso8601String(),
      if (!approve) 'rejectedReason': reason ?? 'Rejected',
    };
    _pettyCashVouchers[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> disbursePettyCashVoucher(
    String schoolId,
    String voucherId,
    String actorId, {
    String? receiptReference,
  }) async {
    final list = await listPettyCashVouchers(schoolId);
    final voucher = list.where((v) => v['id'] == voucherId).firstOrNull;
    if (voucher == null) throw StateError('Petty cash voucher not found');
    if (voucher['status'] != 'APPROVED') {
      throw StateError('Petty cash disbursement blocked: voucher must be APPROVED first (${voucher['status']})');
    }
    await assertDateInOpenPeriod(schoolId, DateTime.now().toUtc().toIso8601String().substring(0, 10));
    final ref = (receiptReference ?? '').trim().isNotEmpty
        ? receiptReference!.trim()
        : 'PC-DISB-${voucher['voucherNumber'] ?? voucherId}';
    final amt = _d(voucher['amountTzs']);
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE petty_cash_vouchers
        SET status = 'DISBURSED', disbursed_by = :actor, disbursed_at = NOW(), receipt_reference = :ref
        WHERE id = :id AND school_id = :schoolId
        ''',
        {'id': voucherId, 'schoolId': schoolId, 'actor': actorId, 'ref': ref},
      );
      await _db.execute(
        '''
        INSERT INTO gl_journal_entries (id, school_id, reference, description, lines_json, total_debit, total_credit, posted_by)
        VALUES (:id, :schoolId, :ref, :desc, :lines, :amt, :amt, :actor)
        ''',
        {
          'id': _nextId('gl'),
          'schoolId': schoolId,
          'ref': ref,
          'desc': 'Petty Cash Disbursement ${voucher['voucherNumber']} - ${voucher['payeeName']}',
          'lines': jsonEncode([
            {'accountCode': '${voucher['expenseAccountCode'] ?? '5200'}', 'debit': amt, 'credit': 0},
            {'accountCode': '1000', 'debit': 0, 'credit': amt},
          ]),
          'amt': amt,
          'actor': actorId,
        },
      );
      return {...voucher, 'status': 'DISBURSED', 'disbursedBy': actorId, 'receiptReference': ref};
    }
    final idx = _pettyCashVouchers.indexWhere((v) => v['id'] == voucherId && v['schoolId'] == schoolId);
    final updated = {
      ..._pettyCashVouchers[idx],
      'status': 'DISBURSED',
      'disbursedBy': actorId,
      'disbursedAt': DateTime.now().toUtc().toIso8601String(),
      'receiptReference': ref,
    };
    _pettyCashVouchers[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> statutoryTaxReturn(String schoolId, {String format = 'json'}) async {
    final rows = <Map<String, dynamic>>[];
    if (_db != null) {
      final res = await _db.execute(
        '''
        SELECT CONCAT_WS(' ', e.first_name, e.middle_name, e.last_name) AS full_name,
               e.employee_number, e.tin_number, e.nssf_number, e.basic_salary
        FROM hr_employees e
        WHERE e.school_id = :schoolId
        ORDER BY e.first_name ASC, e.last_name ASC
        ''',
        {'schoolId': schoolId},
      );
      for (final r in res.rows) {
        final m = r.assoc();
        final gross = _d(m['basic_salary']);
        final nssfEmp = double.parse((gross * 0.10).toStringAsFixed(2));
        final taxable = gross - nssfEmp;
        final paye = taxable <= 270000
            ? 0.0
            : taxable <= 520000
                ? (taxable - 270000) * 0.08
                : taxable <= 760000
                    ? 20000 + (taxable - 520000) * 0.20
                    : taxable <= 1000000
                        ? 68000 + (taxable - 760000) * 0.25
                        : 128000 + (taxable - 1000000) * 0.30;
        final sdl = double.parse((gross * 0.035).toStringAsFixed(2));
        final wcf = double.parse((gross * 0.005).toStringAsFixed(2));
        rows.add({
          'employeeNumber': m['employee_number'] ?? '',
          'fullName': m['full_name'] ?? '',
          'tinNumber': m['tin_number'] ?? '',
          'nssfNumber': m['nssf_number'] ?? '',
          'grossSalaryTzs': gross,
          'nssfEmployee10Pct': nssfEmp,
          'nssfEmployer10Pct': nssfEmp,
          'payeTaxTzs': double.parse(paye.toStringAsFixed(2)),
          'sdl3_5Pct': sdl,
          'wcf0_5Pct': wcf,
        });
      }
    }
    if (format == 'csv' || format == 'excel') {
      return _export.executiveReport(
        title: 'TRA Statutory PAYE NSSF SDL WCF Return',
        rows: rows,
        format: format == 'excel' ? 'excel' : 'csv',
      );
    }
    return {'schoolId': schoolId, 'items': rows};
  }

  Future<Map<String, dynamic>> statutoryBankEftSchedule(
    String schoolId, {
    required String periodLabel,
    String format = 'json',
  }) async {
    final rows = <Map<String, dynamic>>[];
    if (_db != null) {
      final res = await _db.execute(
        '''
        SELECT employee_number, CONCAT_WS(' ', first_name, middle_name, last_name) AS full_name,
               basic_salary, tin_number, nssf_number, profile_json
        FROM hr_employees
        WHERE school_id = :schoolId AND status = 'ACTIVE'
        ORDER BY employee_number ASC
        ''',
        {'schoolId': schoolId},
      );
      for (final r in res.rows) {
        final m = r.assoc();
        final gross = _d(m['basic_salary']);
        final profile = m['profile_json'] is String && (m['profile_json'] as String).isNotEmpty
            ? (jsonDecode(m['profile_json'] as String) as Map<String, dynamic>)
            : <String, dynamic>{};
        final bank = profile['payrollInfo'] is Map
            ? Map<String, dynamic>.from(profile['payrollInfo'] as Map)
            : const <String, dynamic>{};
        final nssfEmp = double.parse((gross * 0.10).toStringAsFixed(2));
        final taxable = gross - nssfEmp;
        final paye = _payeTzs(taxable);
        final netPay = double.parse((gross - nssfEmp - paye).clamp(0, gross).toStringAsFixed(2));
        rows.add({
          'periodLabel': periodLabel,
          'employeeNumber': m['employee_number'] ?? '',
          'fullName': m['full_name'] ?? '',
          'bankName': '${bank['bankName'] ?? ''}',
          'bankAccountName': '${bank['accountName'] ?? m['full_name'] ?? ''}',
          'bankAccountNumber': '${bank['accountNumber'] ?? ''}',
          'grossSalaryTzs': gross,
          'nssfEmployeeTzs': nssfEmp,
          'payeTzs': paye,
          'netPayTzs': netPay,
        });
      }
    } else if (_hrEmployeeProvider != null) {
      for (final m in _hrEmployeeProvider!(schoolId)) {
        final gross = _d(m['basicSalary']);
        final profile = m['profile'] is Map ? Map<String, dynamic>.from(m['profile'] as Map) : const <String, dynamic>{};
        final bank = profile['payrollInfo'] is Map
            ? Map<String, dynamic>.from(profile['payrollInfo'] as Map)
            : const <String, dynamic>{};
        final nssfEmp = double.parse((gross * 0.10).toStringAsFixed(2));
        final paye = _payeTzs(gross - nssfEmp);
        final netPay = double.parse((gross - nssfEmp - paye).clamp(0, gross).toStringAsFixed(2));
        rows.add({
          'periodLabel': periodLabel,
          'employeeNumber': '${m['employeeNumber'] ?? ''}',
          'fullName': '${m['fullName'] ?? ''}',
          'bankName': '${bank['bankName'] ?? ''}',
          'bankAccountName': '${bank['accountName'] ?? m['fullName'] ?? ''}',
          'bankAccountNumber': '${bank['accountNumber'] ?? ''}',
          'grossSalaryTzs': gross,
          'nssfEmployeeTzs': nssfEmp,
          'payeTzs': paye,
          'netPayTzs': netPay,
        });
      }
    }
    if (format == 'csv' || format == 'excel') {
      return _export.executiveReport(
        title: 'Payroll Bank EFT Schedule ($periodLabel)',
        rows: rows,
        format: format == 'excel' ? 'excel' : 'csv',
      );
    }
    final totalNet = rows.fold<double>(0, (s, r) => s + _d(r['netPayTzs']));
    return {'schoolId': schoolId, 'periodLabel': periodLabel, 'totalNetPayTzs': totalNet, 'items': rows};
  }

  static double _payeTzs(double taxable) {
    final paye = taxable <= 270000
        ? 0.0
        : taxable <= 520000
            ? (taxable - 270000) * 0.08
            : taxable <= 760000
                ? 20000 + (taxable - 520000) * 0.20
                : taxable <= 1000000
                    ? 68000 + (taxable - 760000) * 0.25
                    : 128000 + (taxable - 1000000) * 0.30;
    return double.parse(paye.toStringAsFixed(2));
  }

  // ── 9. Staff Self-Service Leave & Student Portal Dashboard ─────────────────

  Future<List<Map<String, dynamic>>> listStaffLeaveRequests(String schoolId, {String? userId}) async {
    if (_db != null) {
      final res = userId == null
          ? await _db.execute(
              'SELECT * FROM hr_staff_leave_requests WHERE school_id = :schoolId ORDER BY created_at DESC',
              {'schoolId': schoolId},
            )
          : await _db.execute(
              'SELECT * FROM hr_staff_leave_requests WHERE school_id = :schoolId AND user_id = :uid ORDER BY created_at DESC',
              {'schoolId': schoolId, 'uid': userId},
            );
      return res.rows.map((r) => _normalize(r.assoc())).toList();
    }
    return _staffLeaves
        .where((l) => l['schoolId'] == schoolId && (userId == null || l['userId'] == userId))
        .toList();
  }

  Future<Map<String, dynamic>> submitStaffLeaveRequest(
    String schoolId,
    String userId,
    String staffName,
    Map<String, dynamic> body,
  ) async {
    final start = '${body['startDate'] ?? ''}'.trim();
    final end = '${body['endDate'] ?? ''}'.trim();
    final reason = '${body['reason'] ?? ''}'.trim();
    if (start.isEmpty || end.isEmpty || reason.isEmpty) {
      throw ArgumentError('startDate, endDate, and reason are required');
    }
    final record = {
      'id': _nextId('sleave'),
      'schoolId': schoolId,
      'userId': userId,
      'staffName': staffName,
      'leaveType': '${body['leaveType'] ?? 'ANNUAL'}'.toUpperCase(),
      'startDate': start,
      'endDate': end,
      'reason': reason,
      'status': 'PENDING',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO hr_staff_leave_requests
          (id, school_id, user_id, staff_name, leave_type, start_date, end_date, reason, status)
        VALUES (:id, :schoolId, :uid, :sname, :ltype, :start, :end, :reason, 'PENDING')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'uid': userId,
          'sname': staffName,
          'ltype': record['leaveType'],
          'start': start,
          'end': end,
          'reason': reason,
        },
      );
    } else {
      _staffLeaves.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> decideStaffLeaveRequest(String schoolId, String reviewerId, Map<String, dynamic> body) async {
    final id = '${body['leaveId'] ?? ''}'.trim();
    final approve = body['approve'] != false;
    final status = approve ? 'APPROVED' : 'REJECTED';
    final notes = '${body['decisionNotes'] ?? ''}'.trim();
    if (_db != null) {
      await _db.execute(
        'UPDATE hr_staff_leave_requests SET status = :status, reviewed_by = :actor, decision_notes = :notes WHERE id = :id AND school_id = :schoolId',
        {'id': id, 'schoolId': schoolId, 'status': status, 'actor': reviewerId, 'notes': notes},
      );
      final res = await _db.execute('SELECT * FROM hr_staff_leave_requests WHERE id = :id LIMIT 1', {'id': id});
      if (res.rows.isEmpty) throw StateError('Staff leave request not found');
      return _normalize(res.rows.first.assoc());
    }
    final idx = _staffLeaves.indexWhere((l) => l['id'] == id && l['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Staff leave request not found');
    _staffLeaves[idx] = {..._staffLeaves[idx], 'status': status, 'reviewedBy': reviewerId, 'decisionNotes': notes};
    return _staffLeaves[idx];
  }

  Future<Map<String, dynamic>> studentPortalDashboard(String schoolId, String studentId, String userName) async {
    final wallets = await listWallets(schoolId, studentId: studentId);
    final walletTxns = await listWalletTransactions(schoolId, studentId: studentId);
    final virtualSessions = await listVirtualSessions(schoolId);
    final forumPosts = await listForumPosts(schoolId);
    final certificates = (await listCertificates(schoolId))
        .where((c) => '${c['studentId']}' == studentId)
        .toList();

    var loans = <Map<String, dynamic>>[];
    var assignments = <Map<String, dynamic>>[];
    var quizzes = <Map<String, dynamic>>[];
    if (_db != null) {
      final lRes = await _db.execute(
        'SELECT * FROM library_loans WHERE school_id = :schoolId AND borrower_id = :sid ORDER BY issued_at DESC',
        {'schoolId': schoolId, 'sid': studentId},
      );
      loans = lRes.rows.map((r) => _normalize(r.assoc())).toList();
      final aRes = await _db.execute(
        'SELECT * FROM lms_assignments WHERE school_id = :schoolId ORDER BY created_at DESC LIMIT 20',
        {'schoolId': schoolId},
      );
      assignments = aRes.rows.map((r) => _normalize(r.assoc())).toList();
      final qRes = await _db.execute(
        'SELECT * FROM lms_quizzes WHERE school_id = :schoolId ORDER BY created_at DESC LIMIT 20',
        {'schoolId': schoolId},
      );
      quizzes = qRes.rows.map((r) => _normalize(r.assoc())).toList();
    }

    return {
      'schoolId': schoolId,
      'studentId': studentId,
      'studentName': userName,
      'wallet': wallets.firstOrNull ?? {'studentId': studentId, 'balanceTzs': 0.0, 'dailyLimitTzs': 15000.0},
      'walletTransactions': walletTxns,
      'assignments': assignments,
      'quizzes': quizzes,
      'virtualSessions': virtualSessions,
      'forumPosts': forumPosts,
      'libraryLoans': loans,
      'certificates': certificates,
    };
  }

  // ── 10. Custom Ad-Hoc Report Builder ───────────────────────────────────────

  Future<Map<String, dynamic>> runCustomReport(String schoolId, Map<String, dynamic> body) async {
    final dataset = '${body['dataset'] ?? 'admissions'}'.trim().toLowerCase();
    final filterStatus = '${body['statusFilter'] ?? ''}'.trim().toUpperCase();
    final format = '${body['format'] ?? 'json'}'.trim().toLowerCase();

    List<Map<String, dynamic>> rows;
    List<String> headers;
    switch (dataset) {
      case 'admissions':
        rows = await listApplications(schoolId);
        headers = ['trackingCode', 'applicantName', 'classApplied', 'guardianName', 'guardianPhone', 'stage'];
      case 'alumni':
        rows = await listAlumni(schoolId);
        headers = ['fullName', 'graduationYear', 'cohort', 'currentInstitution', 'occupation', 'phone'];
      case 'store':
        rows = await listStoreItems(schoolId);
        headers = ['sku', 'name', 'category', 'quantity', 'reorderLevel', 'unitPriceTzs'];
      case 'facilities':
        rows = await listFacilityTickets(schoolId);
        headers = ['id', 'category', 'location', 'title', 'priority', 'status'];
      case 'wallets':
        rows = await listWallets(schoolId);
        headers = ['studentId', 'studentName', 'balanceTzs', 'dailyLimitTzs'];
      default:
        rows = await listCertificates(schoolId);
        headers = ['verifyCode', 'documentType', 'studentName', 'academicYear', 'status'];
    }

    if (filterStatus.isNotEmpty) {
      rows = rows.where((r) => '${r['stage'] ?? r['status'] ?? ''}'.toUpperCase() == filterStatus).toList();
    }

    if (format == 'csv' || format == 'excel') {
      return _export.executiveReport(
        title: 'Custom Report ($dataset)',
        rows: rows,
        format: format == 'excel' ? 'excel' : 'csv',
      );
    }
    return {'dataset': dataset, 'headers': headers, 'rows': rows, 'count': rows.length};
  }

  Map<String, dynamic> _normalize(Map<String, dynamic> raw) {
    final m = Map<String, dynamic>.from(raw);
    const aliases = {
      'school_id': 'schoolId',
      'tracking_code': 'trackingCode',
      'applicant_name': 'applicantName',
      'date_of_birth': 'dateOfBirth',
      'class_applied': 'classApplied',
      'guardian_name': 'guardianName',
      'guardian_phone': 'guardianPhone',
      'guardian_email': 'guardianEmail',
      'interview_at': 'interviewAt',
      'entrance_score': 'entranceScore',
      'created_at': 'createdAt',
      'updated_at': 'updatedAt',
      'student_id': 'studentId',
      'full_name': 'fullName',
      'graduation_year': 'graduationYear',
      'current_institution': 'currentInstitution',
      'verify_code': 'verifyCode',
      'document_type': 'documentType',
      'student_name': 'studentName',
      'academic_year': 'academicYear',
      'issued_by': 'issuedBy',
      'issued_at': 'issuedAt',
      'class_name': 'className',
      'subject_name': 'subjectName',
      'meeting_url': 'meetingUrl',
      'scheduled_at': 'scheduledAt',
      'host_name': 'hostName',
      'author_id': 'authorId',
      'author_name': 'authorName',
      'author_role': 'authorRole',
      'parent_post_id': 'parentPostId',
      'week_number': 'weekNumber',
      'teacher_id': 'teacherId',
      'teacher_name': 'teacherName',
      'slot_date': 'slotDate',
      'start_time': 'startTime',
      'end_time': 'endTime',
      'location_or_link': 'locationOrLink',
      'parent_id': 'parentId',
      'record_type': 'recordType',
      'confidential_notes': 'confidentialNotes',
      'action_plan': 'actionPlan',
      'counselor_id': 'counselorId',
      'follow_up_date': 'followUpDate',
      'card_uid': 'cardUid',
      'balance_tzs': 'balanceTzs',
      'daily_limit_tzs': 'dailyLimitTzs',
      'wallet_id': 'walletId',
      'txn_type': 'txnType',
      'amount_tzs': 'amountTzs',
      'actor_id': 'actorId',
      'reorder_level': 'reorderLevel',
      'unit_price_tzs': 'unitPriceTzs',
      'item_id': 'itemId',
      'item_name': 'itemName',
      'requested_by': 'requestedBy',
      'approved_by': 'approvedBy',
      'reported_by': 'reportedBy',
      'assigned_to': 'assignedTo',
      'resolution_notes': 'resolutionNotes',
      'id_number': 'idNumber',
      'pickup_otp': 'pickupOtp',
      'verified_by': 'verifiedBy',
      'verified_at': 'verifiedAt',
      'consent_type': 'consentType',
      'account_code': 'accountCode',
      'fiscal_year': 'fiscalYear',
      'allocated_tzs': 'allocatedTzs',
      'user_id': 'userId',
      'staff_name': 'staffName',
      'leave_type': 'leaveType',
      'start_date': 'startDate',
      'end_date': 'endDate',
      'reviewed_by': 'reviewedBy',
      'decision_notes': 'decisionNotes',
      'total_debit': 'totalDebit',
      'total_credit': 'totalCredit',
      'due_date': 'dueDate',
      'max_score': 'maxScore',
      'duration_minutes': 'durationMinutes',
      'book_id': 'bookId',
      'borrower_id': 'borrowerId',
      'due_at': 'dueAt',
      'returned_at': 'returnedAt',
      'fine_tzs': 'fineTzs',
      'voucher_number': 'voucherNumber',
      'payee_name': 'payeeName',
      'expense_account_code': 'expenseAccountCode',
      'requested_at': 'requestedAt',
      'approved_at': 'approvedAt',
      'rejected_reason': 'rejectedReason',
      'disbursed_by': 'disbursedBy',
      'disbursed_at': 'disbursedAt',
      'receipt_reference': 'receiptReference',
      'reconciliation_type': 'reconciliationType',
      'account_name': 'accountName',
      'statement_date': 'statementDate',
      'statement_balance_tzs': 'statementBalanceTzs',
      'ledger_balance_tzs': 'ledgerBalanceTzs',
      'variance_tzs': 'varianceTzs',
      'matched_count': 'matchedCount',
      'unmatched_count': 'unmatchedCount',
      'reconciled_by': 'reconciledBy',
      'reconciled_at': 'reconciledAt',
    };
    for (final e in aliases.entries) {
      if (m.containsKey(e.key) && !m.containsKey(e.value)) m[e.value] = m[e.key];
    }
    for (final pair in const [
      ('documents_json', 'documents'),
      ('summary_json', 'summary'),
      ('lines_json', 'lines'),
      ('questions_json', 'questions'),
      ('matched_references_json', 'matched'),
      ('unmatched_items_json', 'unmatched'),
    ]) {
      if (m[pair.$1] is String && !m.containsKey(pair.$2)) {
        try {
          m[pair.$2] = jsonDecode(m[pair.$1] as String);
        } catch (_) {}
      }
    }
    for (final k in const [
      'entranceScore',
      'balanceTzs',
      'dailyLimitTzs',
      'amountTzs',
      'unitPriceTzs',
      'allocatedTzs',
      'totalDebit',
      'totalCredit',
      'maxScore',
      'fineTzs',
      'statementBalanceTzs',
      'ledgerBalanceTzs',
      'varianceTzs',
    ]) {
      final v = m[k];
      if (v is String) {
        final parsed = double.tryParse(v.trim());
        if (parsed != null) m[k] = parsed;
      }
    }
    for (final k in const ['weekNumber', 'quantity', 'reorderLevel', 'durationMinutes', 'matchedCount', 'unmatchedCount']) {
      final v = m[k];
      if (v is String) {
        final parsed = int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt();
        if (parsed != null) m[k] = parsed;
      }
    }
    if (m['granted'] is int || m['granted'] is String) {
      m['granted'] = '${m['granted']}' == '1' || '${m['granted']}'.toLowerCase() == 'true';
    }
    return m;
  }
}
