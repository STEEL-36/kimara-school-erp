import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/necta_grading_engine.dart';

/// Backend service for Library, LMS/Quizzes, NECTA, Telemetry (Biometric/Smartcard/GPS),
/// and Accounting/Procurement/Assets (MySQL-backed when enabled, in-memory otherwise).
class EnterpriseSuiteService {
  EnterpriseSuiteService({MysqlDatabase? db, ExportService? exportService})
      : _db = db,
        _export = exportService ?? ExportService();

  final MysqlDatabase? _db;
  final ExportService _export;

  final List<Map<String, dynamic>> _books = [];
  final List<Map<String, dynamic>> _loans = [];
  final List<Map<String, dynamic>> _materials = [];
  final List<Map<String, dynamic>> _assignments = [];
  final List<Map<String, dynamic>> _submissions = [];
  final List<Map<String, dynamic>> _quizzes = [];
  final List<Map<String, dynamic>> _quizAttempts = [];
  final List<Map<String, dynamic>> _nectaConfigs = [];
  final List<Map<String, dynamic>> _nectaCandidates = [];
  final List<Map<String, dynamic>> _nectaResults = [];
  final List<Map<String, dynamic>> _biometricEvents = [];
  final List<Map<String, dynamic>> _smartcardEvents = [];
  final List<Map<String, dynamic>> _gpsPings = [];
  final List<Map<String, dynamic>> _procurementOrders = [];
  final List<Map<String, dynamic>> _vendors = [];
  final List<Map<String, dynamic>> _grns = [];
  final List<Map<String, dynamic>> _supplierInvoices = [];
  final List<Map<String, dynamic>> _paymentVouchers = [];
  final List<Map<String, dynamic>> _assets = [];
  final List<Map<String, dynamic>> _glEntries = [];
  int _seq = 0;
  Future<void> Function(String schoolId, String isoDate)? _assertOpenPeriod;
  Future<List<Map<String, dynamic>>> Function(String schoolId)? _budgetProvider;

  void bindFiscalPeriodGuard(Future<void> Function(String schoolId, String isoDate)? guard) {
    _assertOpenPeriod = guard;
  }

  void bindBudgetProvider(Future<List<Map<String, dynamic>>> Function(String schoolId)? provider) {
    _budgetProvider = provider;
  }

  Future<Map<String, dynamic>?> _checkDepartmentBudget(
    String schoolId, {
    required String department,
    required double amountTzs,
    bool allowOverride = false,
  }) async {
    if (_budgetProvider == null || department.trim().isEmpty || amountTzs <= 0) return null;
    final budgets = await _budgetProvider!(schoolId);
    final deptKey = department.trim().toLowerCase();
    final matching = budgets.where((b) => '${b['department'] ?? ''}'.trim().toLowerCase() == deptKey).toList();
    if (matching.isEmpty) return null;
    final allocated = matching.fold<double>(0, (s, b) => s + (((b['allocatedTzs'] as num?) ?? 0).toDouble()));
    final existingPos = await listPurchaseOrders(schoolId);
    final committed = existingPos
        .where((p) =>
            '${p['department'] ?? ''}'.trim().toLowerCase() == deptKey &&
            '${p['status'] ?? ''}'.toUpperCase() != 'REJECTED')
        .fold<double>(0, (s, p) => s + (((p['totalTzs'] as num?) ?? 0).toDouble()));
    final projected = committed + amountTzs;
    final overBy = projected - allocated;
    if (overBy > 0.01 && !allowOverride) {
      throw StateError(
        'Budget overrun blocked for "$department": allocated TZS ${allocated.toStringAsFixed(0)}, '
        'already committed TZS ${committed.toStringAsFixed(0)}, requested TZS ${amountTzs.toStringAsFixed(0)}.',
      );
    }
    return {
      'department': department,
      'allocatedTzs': allocated,
      'committedTzs': committed,
      'projectedTzs': projected,
      'overrunTzs': overBy > 0 ? overBy : 0,
      'overridden': overBy > 0.01 && allowOverride,
    };
  }

  String _nextId(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${++_seq}';

  // ── Library ───────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> listBooks(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM library_books WHERE school_id = :schoolId ORDER BY title ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _books.where((b) => b['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> addBook(String schoolId, Map<String, dynamic> body) async {
    final total = (body['totalCopies'] as num?)?.toInt() ?? 1;
    final record = {
      'id': _nextId('book'),
      'schoolId': schoolId,
      'isbn': '${body['isbn'] ?? ''}'.trim(),
      'title': '${body['title'] ?? ''}'.trim(),
      'author': '${body['author'] ?? ''}'.trim(),
      'category': '${body['category'] ?? 'General'}'.trim(),
      'totalCopies': total < 1 ? 1 : total,
      'availableCopies': total < 1 ? 1 : total,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO library_books (id, school_id, isbn, title, author, category, total_copies, available_copies)
        VALUES (:id, :schoolId, :isbn, :title, :author, :category, :total, :avail)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'isbn': record['isbn'],
          'title': record['title'],
          'author': record['author'],
          'category': record['category'],
          'total': record['totalCopies'],
          'avail': record['availableCopies'],
        },
      );
    } else {
      _books.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listLoans(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM library_loans WHERE school_id = :schoolId ORDER BY issued_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _loans.where((l) => l['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> issueBook({
    required String schoolId,
    required String bookId,
    required String borrowerId,
    String borrowerRole = 'student',
    int loanDays = 14,
  }) async {
    final now = DateTime.now().toUtc();
    final due = now.add(Duration(days: loanDays < 1 ? 14 : loanDays));
    if (_db != null) {
      final bookRes = await _db.execute(
        'SELECT available_copies FROM library_books WHERE id = :id AND school_id = :schoolId LIMIT 1',
        {'id': bookId, 'schoolId': schoolId},
      );
      if (bookRes.rows.isEmpty) throw StateError('Book not found');
      final avail = int.tryParse('${bookRes.rows.first.assoc()['available_copies']}') ?? 0;
      if (avail <= 0) throw StateError('No copies available');
      final id = _nextId('loan');
      await _db.execute(
        'UPDATE library_books SET available_copies = available_copies - 1 WHERE id = :id AND school_id = :schoolId',
        {'id': bookId, 'schoolId': schoolId},
      );
      await _db.execute(
        '''
        INSERT INTO library_loans (id, school_id, book_id, borrower_id, borrower_role, due_at, status)
        VALUES (:id, :schoolId, :bookId, :borrowerId, :role, :dueAt, 'ISSUED')
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'bookId': bookId,
          'borrowerId': borrowerId,
          'role': borrowerRole,
          'dueAt': _mysqlDateTime(due),
        },
      );
      return {
        'id': id,
        'schoolId': schoolId,
        'bookId': bookId,
        'borrowerId': borrowerId,
        'dueAt': due.toIso8601String(),
        'status': 'ISSUED',
      };
    }

    final bookIdx = _books.indexWhere((b) => b['id'] == bookId && b['schoolId'] == schoolId);
    if (bookIdx < 0) throw StateError('Book not found');
    final avail = _books[bookIdx]['availableCopies'] as int;
    if (avail <= 0) throw StateError('No copies available');
    _books[bookIdx]['availableCopies'] = avail - 1;
    final loan = {
      'id': _nextId('loan'),
      'schoolId': schoolId,
      'bookId': bookId,
      'borrowerId': borrowerId,
      'borrowerRole': borrowerRole,
      'issuedAt': now.toIso8601String(),
      'dueAt': due.toIso8601String(),
      'fineTzs': 0.0,
      'status': 'ISSUED',
    };
    _loans.add(loan);
    return loan;
  }

  Future<Map<String, dynamic>> returnBook({
    required String schoolId,
    required String loanId,
    double dailyFineTzs = 500,
    DateTime? returnedAt,
  }) async {
    final now = (returnedAt ?? DateTime.now()).toUtc();
    if (_db != null) {
      final res = await _db.execute(
        'SELECT book_id, due_at, status FROM library_loans WHERE id = :id AND school_id = :schoolId LIMIT 1',
        {'id': loanId, 'schoolId': schoolId},
      );
      if (res.rows.isEmpty) throw StateError('Loan not found');
      final row = res.rows.first.assoc();
      if (row['status'] == 'RETURNED') throw StateError('Loan already returned');
      final due = DateTime.parse('${row['due_at']}').toUtc();
      final overdueDays = now.isAfter(due) ? now.difference(due).inDays : 0;
      final fine = overdueDays * dailyFineTzs;
      await _db.execute(
        '''
        UPDATE library_loans
        SET returned_at = :ret, fine_tzs = :fine, status = 'RETURNED'
        WHERE id = :id AND school_id = :schoolId
        ''',
        {'ret': _mysqlDateTime(now), 'fine': fine, 'id': loanId, 'schoolId': schoolId},
      );
      await _db.execute(
        'UPDATE library_books SET available_copies = available_copies + 1 WHERE id = :id AND school_id = :schoolId',
        {'id': row['book_id'], 'schoolId': schoolId},
      );
      return {'id': loanId, 'status': 'RETURNED', 'overdueDays': overdueDays, 'fineTzs': fine};
    }

    final idx = _loans.indexWhere((l) => l['id'] == loanId && l['schoolId'] == schoolId);
    if (idx < 0) throw StateError('Loan not found');
    final loan = _loans[idx];
    if (loan['status'] == 'RETURNED') throw StateError('Loan already returned');
    final due = DateTime.parse(loan['dueAt'] as String).toUtc();
    final overdueDays = now.isAfter(due) ? now.difference(due).inDays : 0;
    final fine = overdueDays * dailyFineTzs;
    loan['returnedAt'] = now.toIso8601String();
    loan['fineTzs'] = fine;
    loan['status'] = 'RETURNED';
    final bookIdx = _books.indexWhere((b) => b['id'] == loan['bookId'] && b['schoolId'] == schoolId);
    if (bookIdx >= 0) {
      _books[bookIdx]['availableCopies'] = (_books[bookIdx]['availableCopies'] as int) + 1;
    }
    return Map<String, dynamic>.from(loan)..['overdueDays'] = overdueDays;
  }

  // ── LMS / E-Learning ──────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> listMaterials(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_materials WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _materials.where((m) => m['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> addMaterial(String schoolId, String actorId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('mat'),
      'schoolId': schoolId,
      'className': '${body['className'] ?? ''}',
      'subjectName': '${body['subjectName'] ?? ''}',
      'title': '${body['title'] ?? ''}',
      'contentUrl': body['contentUrl']?.toString(),
      'summary': body['summary']?.toString(),
      'createdBy': actorId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_materials (id, school_id, class_name, subject_name, title, content_url, summary, created_by)
        VALUES (:id, :schoolId, :cls, :subj, :title, :url, :summary, :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'title': record['title'],
          'url': record['contentUrl'],
          'summary': record['summary'],
          'actor': actorId,
        },
      );
    } else {
      _materials.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listAssignments(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_assignments WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _assignments.where((a) => a['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createAssignment(String schoolId, String actorId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('asg'),
      'schoolId': schoolId,
      'className': '${body['className'] ?? ''}',
      'subjectName': '${body['subjectName'] ?? ''}',
      'title': '${body['title'] ?? ''}',
      'instructions': body['instructions']?.toString(),
      'dueDate': '${body['dueDate'] ?? ''}',
      'maxScore': ((body['maxScore'] as num?) ?? 100).toDouble(),
      'createdBy': actorId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_assignments (id, school_id, class_name, subject_name, title, instructions, due_date, max_score, created_by)
        VALUES (:id, :schoolId, :cls, :subj, :title, :inst, :due, :maxScore, :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'title': record['title'],
          'inst': record['instructions'],
          'due': record['dueDate'],
          'maxScore': record['maxScore'],
          'actor': actorId,
        },
      );
    } else {
      _assignments.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> submitAssignment(
    String schoolId,
    String assignmentId,
    String studentId,
    Map<String, dynamic> body,
  ) async {
    final record = {
      'id': _nextId('sub'),
      'schoolId': schoolId,
      'assignmentId': assignmentId,
      'studentId': studentId,
      'answerText': body['answerText']?.toString(),
      'attachmentUrl': body['attachmentUrl']?.toString(),
      'status': 'SUBMITTED',
      'submittedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_submissions (id, school_id, assignment_id, student_id, answer_text, attachment_url, status)
        VALUES (:id, :schoolId, :asgId, :studId, :ans, :url, 'SUBMITTED')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'asgId': assignmentId,
          'studId': studentId,
          'ans': record['answerText'],
          'url': record['attachmentUrl'],
        },
      );
    } else {
      _submissions.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> createQuiz(String schoolId, Map<String, dynamic> body) async {
    final questions = (body['questions'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((q) => Map<String, dynamic>.from(q))
        .toList();
    final record = {
      'id': _nextId('quiz'),
      'schoolId': schoolId,
      'className': '${body['className'] ?? ''}',
      'subjectName': '${body['subjectName'] ?? ''}',
      'title': '${body['title'] ?? ''}',
      'durationMinutes': (body['durationMinutes'] as num?)?.toInt() ?? 30,
      'questions': questions,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_quizzes (id, school_id, class_name, subject_name, title, questions_json, duration_minutes)
        VALUES (:id, :schoolId, :cls, :subj, :title, :qJson, :dur)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'cls': record['className'],
          'subj': record['subjectName'],
          'title': record['title'],
          'qJson': jsonEncode(questions),
          'dur': record['durationMinutes'],
        },
      );
    } else {
      _quizzes.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listQuizzes(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM lms_quizzes WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _quizzes.where((q) => q['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> submitQuizAttempt({
    required String schoolId,
    required String quizId,
    required String studentId,
    required List<dynamic> answers,
  }) async {
    final quizzes = await listQuizzes(schoolId);
    final quiz = quizzes.firstWhere(
      (q) => q['id'] == quizId,
      orElse: () => throw StateError('Quiz not found'),
    );
    final rawQuestions = quiz['questions'] ?? quiz['questions_json'];
    final questions = rawQuestions is String
        ? (jsonDecode(rawQuestions) as List<dynamic>)
        : (rawQuestions as List<dynamic>? ?? const []);
    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i] as Map<dynamic, dynamic>;
      final expected = q['correctIndex'] ?? q['answer'];
      final given = i < answers.length ? answers[i] : null;
      if (expected != null && given == expected) correct++;
    }
    final total = questions.length;
    final scorePct = total == 0 ? 0.0 : (correct / total) * 100.0;
    final attempt = {
      'id': _nextId('qatt'),
      'schoolId': schoolId,
      'quizId': quizId,
      'studentId': studentId,
      'correct': correct,
      'totalQuestions': total,
      'score': double.parse(scorePct.toStringAsFixed(2)),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO lms_quiz_attempts (id, school_id, quiz_id, student_id, score, total_questions)
        VALUES (:id, :schoolId, :quizId, :studId, :score, :total)
        ''',
        {
          'id': attempt['id'],
          'schoolId': schoolId,
          'quizId': quizId,
          'studId': studentId,
          'score': attempt['score'],
          'total': total,
        },
      );
    } else {
      _quizAttempts.add(attempt);
    }
    return attempt;
  }

  // ── NECTA ─────────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> listNectaConfigs(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM necta_exam_configs WHERE school_id = :schoolId ORDER BY academic_year DESC, exam_level ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _nectaConfigs.where((c) => c['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> saveNectaConfig(String schoolId, Map<String, dynamic> body) async {
    final level = '${body['examLevel'] ?? 'CSEE'}'.trim().toUpperCase();
    final centerNumber = '${body['centerNumber'] ?? ''}'.trim().toUpperCase();
    if (centerNumber.isEmpty) {
      throw ArgumentError('centerNumber is required');
    }
    final centerName = '${body['centerName'] ?? 'School Examination Center'}'.trim();
    final targetClass = '${body['targetClass'] ?? (level == 'PSLE' ? 'Standard VII' : level == 'SFNA' ? 'Standard IV' : level == 'ACSEE' ? 'Form VI' : level == 'FTNA' ? 'Form II' : 'Form IV')}'.trim();
    final year = '${body['academicYear'] ?? DateTime.now().year}'.trim();
    final record = {
      'id': '${body['id'] ?? ''}'.trim().isNotEmpty ? '${body['id']}'.trim() : _nextId('ncfg'),
      'schoolId': schoolId,
      'examLevel': level,
      'centerNumber': centerNumber,
      'centerName': centerName,
      'targetClass': targetClass,
      'academicYear': year,
      'status': '${body['status'] ?? 'OPEN'}'.trim().toUpperCase(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO necta_exam_configs (id, school_id, exam_level, center_number, center_name, target_class, academic_year, status)
        VALUES (:id, :schoolId, :level, :center, :cname, :tclass, :yr, :status)
        ON DUPLICATE KEY UPDATE
          center_number = VALUES(center_number),
          center_name = VALUES(center_name),
          target_class = VALUES(target_class),
          status = VALUES(status)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'level': level,
          'center': centerNumber,
          'cname': centerName,
          'tclass': targetClass,
          'yr': year,
          'status': record['status'],
        },
      );
    } else {
      _nectaConfigs.removeWhere(
        (c) => c['schoolId'] == schoolId && c['examLevel'] == level && c['academicYear'] == year,
      );
      _nectaConfigs.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listNectaCandidates(String schoolId, {String? examLevel}) async {
    final lvl = examLevel?.trim().toUpperCase();
    if (_db != null) {
      final res = (lvl != null && lvl.isNotEmpty)
          ? await _db.execute(
              'SELECT * FROM necta_candidates WHERE school_id = :schoolId AND exam_level = :level ORDER BY candidate_number ASC',
              {'schoolId': schoolId, 'level': lvl},
            )
          : await _db.execute(
              'SELECT * FROM necta_candidates WHERE school_id = :schoolId ORDER BY candidate_number ASC',
              {'schoolId': schoolId},
            );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _nectaCandidates
        .where((c) => c['schoolId'] == schoolId && (lvl == null || lvl.isEmpty || c['examLevel'] == lvl))
        .toList();
  }

  Future<Map<String, dynamic>> registerNectaCandidate(String schoolId, Map<String, dynamic> body) async {
    final subjects = (body['subjects'] as List<dynamic>? ?? const ['CIV', 'HIST', 'GEO', 'KISW', 'ENGL', 'MATH'])
        .map((e) => '$e'.trim().toUpperCase())
        .where((e) => e.isNotEmpty)
        .toList();
    final caScores = body['caScores'] is Map
        ? Map<String, dynamic>.from(body['caScores'] as Map)
        : <String, dynamic>{};
    final record = {
      'id': _nextId('necta'),
      'schoolId': schoolId,
      'examLevel': '${body['examLevel'] ?? 'CSEE'}'.toUpperCase(),
      'centerNumber': '${body['centerNumber'] ?? ''}'.toUpperCase(),
      'candidateNumber': '${body['candidateNumber'] ?? ''}'.toUpperCase(),
      'studentId': '${body['studentId'] ?? ''}',
      'fullName': '${body['fullName'] ?? ''}',
      'gender': '${body['gender'] ?? 'M'}'.toUpperCase(),
      'subjects': subjects,
      'premNumber': body['premNumber'],
      'caScores': caScores,
      'status': '${body['status'] ?? 'REGISTERED'}'.toUpperCase(),
      'academicYear': '${body['academicYear'] ?? DateTime.now().year}',
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO necta_candidates
          (id, school_id, exam_level, center_number, candidate_number, student_id, full_name, gender, subjects_json, academic_year, prem_number, ca_scores_json, status)
        VALUES (:id, :schoolId, :level, :center, :cand, :studId, :name, :gender, :subjs, :yr, :prem, :ca, :status)
        ON DUPLICATE KEY UPDATE
          student_id = IF(VALUES(student_id) <> '', VALUES(student_id), student_id),
          full_name = VALUES(full_name),
          subjects_json = VALUES(subjects_json),
          prem_number = COALESCE(VALUES(prem_number), prem_number),
          ca_scores_json = COALESCE(VALUES(ca_scores_json), ca_scores_json)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'level': record['examLevel'],
          'center': record['centerNumber'],
          'cand': record['candidateNumber'],
          'studId': record['studentId'],
          'name': record['fullName'],
          'gender': record['gender'],
          'subjs': jsonEncode(subjects),
          'yr': record['academicYear'],
          'prem': record['premNumber'],
          'ca': jsonEncode(caScores),
          'status': record['status'],
        },
      );
    } else {
      _nectaCandidates.removeWhere(
        (c) =>
            c['schoolId'] == schoolId &&
            c['examLevel'] == record['examLevel'] &&
            c['candidateNumber'] == record['candidateNumber'],
      );
      _nectaCandidates.add(record);
    }
    return record;
  }

  /// Syncs enrolled school students into NECTA candidate registry and compiles Continuous Assessment (CA)
  /// averages from internal `academic_records` mark sheets.
  Future<Map<String, dynamic>> syncNectaCandidatesFromClass(String schoolId, Map<String, dynamic> body) async {
    final examLevel = '${body['examLevel'] ?? 'CSEE'}'.trim().toUpperCase();
    var centerNumber = '${body['centerNumber'] ?? ''}'.trim().toUpperCase();
    if (centerNumber.isEmpty && _db != null) {
      final cfgRes = await _db.execute(
        'SELECT center_number FROM necta_exam_configs WHERE school_id = :schoolId AND exam_level = :level ORDER BY academic_year DESC LIMIT 1',
        {'schoolId': schoolId, 'level': examLevel},
      );
      if (cfgRes.rows.isNotEmpty) {
        centerNumber = '${cfgRes.rows.first.assoc()['center_number'] ?? ''}'.trim().toUpperCase();
      }
    }
    if (centerNumber.isEmpty) {
      throw ArgumentError('centerNumber is required (configure NECTA center first)');
    }
    final targetClass = '${body['className'] ?? ''}'.trim();
    final year = '${body['academicYear'] ?? DateTime.now().year}'.trim();
    final defaultSubjects = examLevel == 'PSLE' || examLevel == 'SFNA'
        ? const ['KISW', 'ENGL', 'MATH', 'SCIE', 'CIV', 'HIST']
        : examLevel == 'ACSEE'
            ? const ['PHYS', 'CHEM', 'MATH', 'GS']
            : const ['CIV', 'HIST', 'GEO', 'KISW', 'ENGL', 'BIO', 'MATH'];

    final caByStudent = <String, Map<String, List<double>>>{};
    final synced = <Map<String, dynamic>>[];

    if (_db != null) {
      final msRes = await _db.execute(
        "SELECT payload_json FROM academic_records WHERE school_id = :schoolId AND record_type = 'MARK_SHEET'",
        {'schoolId': schoolId},
      );
      for (final row in msRes.rows) {
        final rawPayload = row.assoc()['payload_json'];
        if (rawPayload == null || rawPayload.trim().isEmpty) continue;
        final Map<String, dynamic> sheet;
        try {
          sheet = Map<String, dynamic>.from(jsonDecode(rawPayload) as Map);
        } catch (_) {
          continue;
        }
        final subj = '${sheet['subject'] ?? 'GEN'}'.trim().toUpperCase();
        final entries = sheet['entries'] as List<dynamic>? ?? const [];
        for (final rawEntry in entries.whereType<Map>()) {
          final sid = '${rawEntry['studentId'] ?? ''}';
          final sc = rawEntry['score'];
          final maxSc = (rawEntry['maxScore'] is num ? (rawEntry['maxScore'] as num).toDouble() : 100.0);
          if (sid.isNotEmpty && sc is num && maxSc > 0) {
            final pct = (sc.toDouble() / maxSc) * 100.0;
            caByStudent
                .putIfAbsent(sid, () => {})
                .putIfAbsent(subj, () => [])
                .add(pct);
          }
        }
      }

      final stuRes = targetClass.isEmpty
          ? await _db.execute(
              'SELECT id, admission_no, first_name, last_name, class_name FROM students WHERE school_id = :schoolId ORDER BY first_name ASC, last_name ASC',
              {'schoolId': schoolId},
            )
          : await _db.execute(
              'SELECT id, admission_no, first_name, last_name, class_name FROM students WHERE school_id = :schoolId AND class_name = :cls ORDER BY first_name ASC, last_name ASC',
              {'schoolId': schoolId, 'cls': targetClass},
            );

      var seq = 1;
      for (final row in stuRes.rows) {
        final s = row.assoc();
        final sid = '${s['id'] ?? ''}';
        final fullName = '${s['first_name'] ?? ''} ${s['last_name'] ?? ''}'.trim();
        final idxNo = '$centerNumber-${seq.toString().padLeft(4, '0')}';
        seq++;

        final stuCa = <String, double>{};
        final subjScores = caByStudent[sid] ?? const {};
        for (final e in subjScores.entries) {
          final avg = e.value.reduce((a, b) => a + b) / e.value.length;
          stuCa[e.key] = double.parse(avg.toStringAsFixed(1));
        }

        final cand = await registerNectaCandidate(schoolId, {
          'examLevel': examLevel,
          'centerNumber': centerNumber,
          'candidateNumber': idxNo,
          'studentId': sid,
          'fullName': fullName,
          'gender': 'M',
          'subjects': stuCa.isNotEmpty ? stuCa.keys.toList() : defaultSubjects,
          'premNumber': 'PREM-${s['admission_no'] ?? sid}',
          'caScores': stuCa,
          'status': stuCa.isNotEmpty ? 'CA_COMPILED' : 'REGISTERED',
          'academicYear': year,
        });
        synced.add(cand);
      }
    }
    return {'synced': synced.length, 'examLevel': examLevel, 'centerNumber': centerNumber, 'items': synced};
  }

  Future<Map<String, dynamic>> submitNectaCaScores(String schoolId, Map<String, dynamic> body) async {
    final candNo = '${body['candidateNumber'] ?? ''}'.trim().toUpperCase();
    final level = '${body['examLevel'] ?? 'CSEE'}'.trim().toUpperCase();
    if (candNo.isEmpty) throw ArgumentError('candidateNumber is required');
    final caScores = body['caScores'] is Map
        ? Map<String, dynamic>.from(body['caScores'] as Map)
        : <String, dynamic>{};

    if (_db != null) {
      await _db.execute(
        '''
        UPDATE necta_candidates
        SET ca_scores_json = :ca, status = 'CA_SUBMITTED'
        WHERE school_id = :schoolId AND exam_level = :level AND candidate_number = :cand
        ''',
        {'ca': jsonEncode(caScores), 'schoolId': schoolId, 'level': level, 'cand': candNo},
      );
      final res = await _db.execute(
        'SELECT * FROM necta_candidates WHERE school_id = :schoolId AND exam_level = :level AND candidate_number = :cand LIMIT 1',
        {'schoolId': schoolId, 'level': level, 'cand': candNo},
      );
      if (res.rows.isEmpty) throw StateError('NECTA candidate not found: $candNo');
      return _normalizeMap(res.rows.first.assoc());
    }
    final idx = _nectaCandidates.indexWhere(
      (c) => c['schoolId'] == schoolId && c['examLevel'] == level && c['candidateNumber'] == candNo,
    );
    if (idx < 0) throw StateError('NECTA candidate not found');
    _nectaCandidates[idx] = {..._nectaCandidates[idx], 'caScores': caScores, 'status': 'CA_SUBMITTED'};
    return _nectaCandidates[idx];
  }

  Future<Map<String, dynamic>> exportNectaRegistration(
    String schoolId, {
    String examLevel = 'CSEE',
    String format = 'excel',
    String type = 'registration',
  }) async {
    final rows = await listNectaCandidates(schoolId, examLevel: examLevel);
    final isCa = type.trim().toLowerCase() == 'ca';
    final formatted = rows
        .map((c) => {
              'centerNumber': c['centerNumber'] ?? c['center_number'] ?? '',
              'candidateNumber': c['candidateNumber'] ?? c['candidate_number'] ?? '',
              'premNumber': c['premNumber'] ?? c['prem_number'] ?? '',
              'fullName': c['fullName'] ?? c['full_name'] ?? '',
              'gender': c['gender'] ?? '',
              'examLevel': c['examLevel'] ?? c['exam_level'] ?? examLevel,
              'subjects': (c['subjects'] is List)
                  ? (c['subjects'] as List).join(' ')
                  : '${c['subjects_json'] ?? ''}',
              if (isCa)
                'caScores': c['caScores'] is Map
                    ? (c['caScores'] as Map).entries.map((e) => '${e.key}:${e.value}%').join(' ')
                    : '${c['ca_scores_json'] ?? ''}',
              'status': c['status'] ?? 'REGISTERED',
              'academicYear': c['academicYear'] ?? c['academic_year'] ?? '',
            })
        .toList();
    return _export.executiveReport(
      title: isCa ? 'NECTA Continuous Assessment (CA) $examLevel' : 'NECTA Registration $examLevel',
      rows: formatted,
      format: format,
    );
  }

  Future<Map<String, dynamic>> importNectaResults(
    String schoolId,
    List<Map<String, dynamic>> items, {
    String? rawText,
    String defaultExamLevel = 'CSEE',
  }) async {
    final allItems = <Map<String, dynamic>>[...items];
    if (rawText != null && rawText.trim().isNotEmpty) {
      allItems.addAll(
        NectaGradingEngine.parseBulkPublishedText(examLevel: defaultExamLevel, rawText: rawText),
      );
    }
    var count = 0;
    final savedItems = <Map<String, dynamic>>[];
    for (final item in allItems) {
      final level = '${item['examLevel'] ?? 'CSEE'}'.trim().toUpperCase();
      final candNo = '${item['candidateNumber'] ?? ''}'.trim().toUpperCase();

      Map<String, String> parsedGrades = {};
      if (item['grades'] is Map) {
        for (final e in (item['grades'] as Map).entries) {
          parsedGrades['${e.key}'.trim().toUpperCase()] = '${e.value}'.trim().toUpperCase();
        }
      } else if (item['gradesText'] is String && '${item['gradesText']}'.trim().isNotEmpty) {
        parsedGrades = NectaGradingEngine.parseGradesInput('${item['gradesText']}');
      }

      var division = '${item['division'] ?? ''}'.trim().toUpperCase();
      var points = (item['points'] as num?)?.toInt() ?? 0;

      if (parsedGrades.isNotEmpty) {
        final eval = NectaGradingEngine.evaluate(examLevel: level, grades: parsedGrades);
        if (division.isEmpty || item['autoCompute'] != false) {
          division = eval.division;
          points = eval.points;
        }
      } else if (division.isEmpty) {
        division = '0';
      }

      final fullName = '${item['fullName'] ?? ''}'.trim();
      final record = {
        'id': _nextId('nres'),
        'schoolId': schoolId,
        'examLevel': level,
        'candidateNumber': candNo,
        'fullName': fullName.isEmpty ? null : fullName,
        'division': division,
        'points': points,
        'grades': parsedGrades,
        'status': 'PUBLISHED',
        'academicYear': '${item['academicYear'] ?? DateTime.now().year}',
      };
      if (_db != null) {
        await _db.execute(
          '''
          INSERT INTO necta_results (id, school_id, exam_level, candidate_number, division, points, grades_json, academic_year, full_name, status)
          VALUES (:id, :schoolId, :level, :cand, :div, :pts, :grades, :yr, :fname, 'PUBLISHED')
          ''',
          {
            'id': record['id'],
            'schoolId': schoolId,
            'level': level,
            'cand': candNo,
            'div': division,
            'pts': points,
            'grades': jsonEncode(parsedGrades),
            'yr': record['academicYear'],
            'fname': record['fullName'],
          },
        );
        await _db.execute(
          "UPDATE necta_candidates SET status = 'RESULT_PUBLISHED' WHERE school_id = :schoolId AND exam_level = :level AND candidate_number = :cand",
          {'schoolId': schoolId, 'level': level, 'cand': candNo},
        );
      } else {
        _nectaResults.add(record);
      }
      savedItems.add(record);
      count++;
    }
    return {'imported': count, 'items': savedItems};
  }

  Future<List<Map<String, dynamic>>> listNectaResults(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM necta_results WHERE school_id = :schoolId ORDER BY imported_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _nectaResults.where((r) => r['schoolId'] == schoolId).toList();
  }

  /// Returns official NECTA results for a specific enrolled student (enforcing parent-child linkage when requested by a parent).
  Future<List<Map<String, dynamic>>> listNectaResultsForStudent(
    String schoolId, {
    required String studentId,
    String? parentUserId,
  }) async {
    final sid = studentId.trim();
    if (sid.isEmpty) return const [];
    if (_db != null) {
      if (parentUserId != null && parentUserId.isNotEmpty) {
        final linkRes = await _db.execute(
          '''
          SELECT 1
          FROM student_parents sp
          INNER JOIN parents p ON p.id = sp.parent_id
          WHERE sp.student_id = :sid AND p.user_id = :uid
          LIMIT 1
          ''',
          {'sid': sid, 'uid': parentUserId},
        );
        if (linkRes.rows.isEmpty) {
          throw StateError('Student is not linked to this parent account');
        }
      }
      final res = await _db.execute(
        '''
        SELECT DISTINCT nr.*, nc.full_name AS candidate_full_name, nc.center_number, nc.student_id AS linked_student_id
        FROM necta_results nr
        LEFT JOIN necta_candidates nc
          ON nc.school_id = nr.school_id
         AND nc.exam_level = nr.exam_level
         AND nc.candidate_number = nr.candidate_number
        WHERE nr.school_id = :schoolId
          AND (nc.student_id = :sid OR nr.candidate_number = :sid)
        ORDER BY nr.imported_at DESC
        ''',
        {'schoolId': schoolId, 'sid': sid},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    final candNos = _nectaCandidates
        .where((c) => c['schoolId'] == schoolId && ('${c['studentId']}' == sid || '${c['candidateNumber']}' == sid))
        .map((c) => '${c['candidateNumber']}'.toUpperCase())
        .toSet();
    return _nectaResults
        .where((r) =>
            r['schoolId'] == schoolId &&
            ('${r['candidateNumber']}'.toUpperCase() == sid.toUpperCase() ||
                candNos.contains('${r['candidateNumber']}'.toUpperCase())))
        .toList();
  }

  Future<Map<String, dynamic>> getNectaAnalytics(String schoolId, {String? examLevel}) async {
    final lvl = examLevel?.trim().toUpperCase();
    final candidates = await listNectaCandidates(schoolId, examLevel: lvl);
    final allResults = await listNectaResults(schoolId);
    final results = (lvl == null || lvl.isEmpty)
        ? allResults
        : allResults.where((r) => '${r['examLevel'] ?? r['exam_level']}'.toUpperCase() == lvl).toList();

    final divCounts = <String, int>{'I': 0, 'II': 0, 'III': 0, 'IV': 0, '0': 0};
    final subjectStats = <String, Map<String, int>>{};
    var passed = 0;

    for (final r in results) {
      final div = '${r['division'] ?? '0'}'.trim().toUpperCase();
      divCounts[div] = (divCounts[div] ?? 0) + 1;
      final isPass = div == 'I' || div == 'II' || div == 'III' || div == 'IV' ||
          div == 'A' || div == 'B' || div == 'C' || div == 'D';
      if (isPass) passed++;

      final rawGrades = r['grades'];
      if (rawGrades is Map) {
        for (final gEntry in rawGrades.entries) {
          final subj = '${gEntry.key}'.trim().toUpperCase();
          final grd = '${gEntry.value}'.trim().toUpperCase();
          subjectStats.putIfAbsent(subj, () => {})[grd] =
              (subjectStats[subj]?[grd] ?? 0) + 1;
        }
      }
    }

    final passRatePct = results.isEmpty ? 0.0 : double.parse(((passed / results.length) * 100.0).toStringAsFixed(1));
    final subjectGpa = <String, double>{};
    final rLevel = (lvl != null && lvl.isNotEmpty) ? lvl : 'CSEE';
    for (final e in subjectStats.entries) {
      var totalPts = 0;
      var cnt = 0;
      for (final g in e.value.entries) {
        totalPts += NectaGradingEngine.pointForGrade(rLevel, g.key) * g.value;
        cnt += g.value;
      }
      if (cnt > 0) {
        subjectGpa[e.key] = double.parse((totalPts / cnt).toStringAsFixed(2));
      }
    }

    return {
      'schoolId': schoolId,
      'examLevel': lvl ?? 'ALL',
      'registeredCandidates': candidates.length,
      'resultsPublished': results.length,
      'passedCount': passed,
      'passRatePct': passRatePct,
      'divisionCounts': divCounts,
      'subjectStats': subjectStats,
      'subjectAveragePoints': subjectGpa,
    };
  }

  // ── Hardware & Live Telemetry ─────────────────────────────────────────────

  Future<Map<String, dynamic>> recordBiometricCheckIn(String schoolId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('bio'),
      'schoolId': schoolId,
      'deviceId': '${body['deviceId'] ?? 'gate-terminal-1'}',
      'personId': '${body['personId'] ?? ''}',
      'personType': '${body['personType'] ?? 'STUDENT'}'.toUpperCase(),
      'direction': '${body['direction'] ?? 'IN'}'.toUpperCase(),
      'recordedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO telemetry_biometric_events (id, school_id, device_id, person_id, person_type, direction)
        VALUES (:id, :schoolId, :deviceId, :personId, :personType, :dir)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'deviceId': record['deviceId'],
          'personId': record['personId'],
          'personType': record['personType'],
          'dir': record['direction'],
        },
      );
    } else {
      _biometricEvents.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> recordSmartCardTap(String schoolId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('card'),
      'schoolId': schoolId,
      'cardUid': '${body['cardUid'] ?? ''}',
      'studentId': '${body['studentId'] ?? ''}',
      'terminalType': '${body['terminalType'] ?? 'GATE'}'.toUpperCase(),
      'amountTzs': ((body['amountTzs'] as num?) ?? 0).toDouble(),
      'status': 'APPROVED',
      'recordedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO telemetry_smartcard_events (id, school_id, card_uid, student_id, terminal_type, amount_tzs, status)
        VALUES (:id, :schoolId, :uid, :studId, :term, :amt, 'APPROVED')
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'uid': record['cardUid'],
          'studId': record['studentId'],
          'term': record['terminalType'],
          'amt': record['amountTzs'],
        },
      );
    } else {
      _smartcardEvents.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> recordGpsPing(String schoolId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('gps'),
      'schoolId': schoolId,
      'vehicleId': '${body['vehicleId'] ?? ''}',
      'routeId': body['routeId']?.toString(),
      'latitude': ((body['latitude'] as num?) ?? 0).toDouble(),
      'longitude': ((body['longitude'] as num?) ?? 0).toDouble(),
      'speedKmh': ((body['speedKmh'] as num?) ?? 0).toDouble(),
      'recordedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO telemetry_gps_pings (id, school_id, vehicle_id, route_id, latitude, longitude, speed_kmh)
        VALUES (:id, :schoolId, :vehId, :routeId, :lat, :lng, :spd)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'vehId': record['vehicleId'],
          'routeId': record['routeId'],
          'lat': record['latitude'],
          'lng': record['longitude'],
          'spd': record['speedKmh'],
        },
      );
    } else {
      _gpsPings.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> latestGpsPositions(String schoolId) async {
    final list = _db != null
        ? (await _db.execute(
            'SELECT * FROM telemetry_gps_pings WHERE school_id = :schoolId ORDER BY recorded_at DESC LIMIT 200',
            {'schoolId': schoolId},
          ))
            .rows
            .map((r) => _normalizeMap(r.assoc()))
            .toList()
        : _gpsPings.where((p) => p['schoolId'] == schoolId).toList().reversed.toList();
    final byVehicle = <String, Map<String, dynamic>>{};
    for (final p in list) {
      final vid = '${p['vehicleId'] ?? p['vehicle_id'] ?? ''}';
      if (vid.isNotEmpty && !byVehicle.containsKey(vid)) {
        byVehicle[vid] = p;
      }
    }
    return byVehicle.values.toList();
  }

  // ── Procurement, Assets & General Ledger ──────────────────────────────────

  Future<List<Map<String, dynamic>>> listVendors(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM vendors WHERE school_id = :schoolId ORDER BY name ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _vendors.where((v) => v['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> upsertVendor(String schoolId, String actorId, Map<String, dynamic> body) async {
    final name = '${body['name'] ?? ''}'.trim();
    if (name.isEmpty) throw ArgumentError('Vendor name is required');
    final id = ('${body['id'] ?? ''}').trim().isNotEmpty ? '${body['id']}' : _nextId('vnd');
    final code = ('${body['vendorCode'] ?? ''}').trim().isNotEmpty
        ? '${body['vendorCode']}'
        : 'VND-${1000 + _seq}';
    final record = {
      'id': id,
      'schoolId': schoolId,
      'vendorCode': code,
      'name': name,
      'tinNumber': '${body['tinNumber'] ?? ''}',
      'vrnNumber': '${body['vrnNumber'] ?? ''}',
      'contactPerson': '${body['contactPerson'] ?? ''}',
      'phone': '${body['phone'] ?? ''}',
      'email': '${body['email'] ?? ''}',
      'bankName': '${body['bankName'] ?? ''}',
      'bankAccount': '${body['bankAccount'] ?? ''}',
      'category': '${body['category'] ?? 'GENERAL'}',
      'isActive': body['isActive'] ?? true,
      'createdBy': actorId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO vendors
          (id, school_id, vendor_code, name, tin_number, vrn_number, contact_person, phone, email, bank_name, bank_account, category, is_active, created_by)
        VALUES
          (:id, :schoolId, :code, :name, :tin, :vrn, :contact, :phone, :email, :bankName, :bankAccount, :category, :active, :actor)
        ON DUPLICATE KEY UPDATE
          name = VALUES(name), tin_number = VALUES(tin_number), vrn_number = VALUES(vrn_number),
          contact_person = VALUES(contact_person), phone = VALUES(phone), email = VALUES(email),
          bank_name = VALUES(bank_name), bank_account = VALUES(bank_account),
          category = VALUES(category), is_active = VALUES(is_active)
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'code': code,
          'name': name,
          'tin': record['tinNumber'],
          'vrn': record['vrnNumber'],
          'contact': record['contactPerson'],
          'phone': record['phone'],
          'email': record['email'],
          'bankName': record['bankName'],
          'bankAccount': record['bankAccount'],
          'category': record['category'],
          'active': (record['isActive'] == true) ? 1 : 0,
          'actor': actorId,
        },
      );
    } else {
      _vendors.removeWhere((v) => v['id'] == id && v['schoolId'] == schoolId);
      _vendors.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> createPurchaseOrder(String schoolId, String actorId, Map<String, dynamic> body) async {
    final items = (body['items'] as List<dynamic>? ?? const []).whereType<Map>().toList();
    final computedTotal = items.fold<double>(
      0,
      (sum, item) => sum + (((item['qty'] as num?) ?? 1) * ((item['unitCostTzs'] as num?) ?? 0)).toDouble(),
    );
    final total = ((body['totalTzs'] as num?)?.toDouble()) ?? computedTotal;
    final submitNow = body['submitNow'] == true;
    final dept = '${body['department'] ?? 'General'}';
    final budgetCheck = await _checkDepartmentBudget(
      schoolId,
      department: dept,
      amountTzs: total,
      allowOverride: body['allowOverBudgetOverride'] == true,
    );
    final status = submitNow
        ? 'SUBMITTED'
        : ('${body['status'] ?? 'DRAFT'}'.toUpperCase() == 'PENDING_APPROVAL' ? 'SUBMITTED' : 'DRAFT');
    final record = {
      'id': _nextId('po'),
      'schoolId': schoolId,
      'vendorId': body['vendorId']?.toString(),
      'vendorName': '${body['vendorName'] ?? ''}',
      'department': dept,
      'items': items,
      'totalTzs': total,
      'status': status,
      'createdBy': actorId,
      if (budgetCheck != null) 'budgetCheck': budgetCheck,
      if (status == 'SUBMITTED') 'submittedBy': actorId,
      if (status == 'SUBMITTED') 'submittedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO procurement_orders
          (id, school_id, vendor_id, vendor_name, department, items_json, total_tzs, status, created_by, submitted_by, submitted_at)
        VALUES
          (:id, :schoolId, :vendorId, :vendor, :dept, :items, :total, :status, :actor, :submittedBy, ${status == 'SUBMITTED' ? 'NOW()' : 'NULL'})
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'vendorId': record['vendorId'],
          'vendor': record['vendorName'],
          'dept': record['department'],
          'items': jsonEncode(items),
          'total': total,
          'status': record['status'],
          'actor': actorId,
          'submittedBy': status == 'SUBMITTED' ? actorId : null,
        },
      );
    } else {
      _procurementOrders.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> submitPurchaseOrder(String schoolId, String poId, String actorId) async {
    final orders = await listPurchaseOrders(schoolId);
    final po = orders.where((p) => p['id'] == poId).firstOrNull;
    if (po == null) throw StateError('Purchase Order not found');
    final status = '${po['status'] ?? 'DRAFT'}';
    if (status != 'DRAFT' && status != 'REJECTED') {
      throw StateError('Only DRAFT or REJECTED Purchase Orders can be submitted');
    }
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE procurement_orders
        SET status = 'SUBMITTED', submitted_by = :actor, submitted_at = NOW(), rejected_reason = NULL
        WHERE id = :id AND school_id = :schoolId
        ''',
        {'id': poId, 'schoolId': schoolId, 'actor': actorId},
      );
      return {...po, 'status': 'SUBMITTED', 'submittedBy': actorId};
    }
    final idx = _procurementOrders.indexWhere((p) => p['id'] == poId && p['schoolId'] == schoolId);
    final updated = {..._procurementOrders[idx], 'status': 'SUBMITTED', 'submittedBy': actorId, 'rejectedReason': null};
    _procurementOrders[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> decidePurchaseOrder(
    String schoolId,
    String poId,
    String actorId, {
    required bool approve,
    String? reason,
  }) async {
    final orders = await listPurchaseOrders(schoolId);
    final po = orders.where((p) => p['id'] == poId).firstOrNull;
    if (po == null) throw StateError('Purchase Order not found');
    if (po['createdBy'] == actorId || po['submittedBy'] == actorId) {
      throw StateError('Segregation of Duties violation: PO creator/submitter cannot approve own PO');
    }
    final status = '${po['status'] ?? ''}';
    if (status != 'SUBMITTED' && status != 'PENDING_APPROVAL') {
      throw StateError('Purchase Order must be SUBMITTED before approval/rejection');
    }
    final nextStatus = approve ? 'APPROVED' : 'REJECTED';
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE procurement_orders
        SET status = :status, approved_by = :actor, approved_at = NOW(), rejected_reason = :reason
        WHERE id = :id AND school_id = :schoolId
        ''',
        {
          'id': poId,
          'schoolId': schoolId,
          'status': nextStatus,
          'actor': actorId,
          'reason': approve ? null : (reason ?? 'Rejected by approver'),
        },
      );
      return {
        ...po,
        'status': nextStatus,
        'approvedBy': actorId,
        if (!approve) 'rejectedReason': reason ?? 'Rejected by approver',
      };
    }
    final idx = _procurementOrders.indexWhere((p) => p['id'] == poId && p['schoolId'] == schoolId);
    final updated = {
      ..._procurementOrders[idx],
      'status': nextStatus,
      'approvedBy': actorId,
      'approvedAt': DateTime.now().toUtc().toIso8601String(),
      if (!approve) 'rejectedReason': reason ?? 'Rejected by approver',
    };
    _procurementOrders[idx] = updated;
    return updated;
  }

  Future<List<Map<String, dynamic>>> listPurchaseOrders(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM procurement_orders WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _procurementOrders.where((p) => p['schoolId'] == schoolId).toList();
  }

  Future<List<Map<String, dynamic>>> listGrns(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM goods_received_notes WHERE school_id = :schoolId ORDER BY received_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _grns.where((g) => g['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createGrn(String schoolId, String actorId, Map<String, dynamic> body) async {
    final poId = '${body['poId'] ?? ''}'.trim();
    if (poId.isEmpty) throw ArgumentError('poId is required for a Goods Received Note');
    final orders = await listPurchaseOrders(schoolId);
    final po = orders.where((p) => p['id'] == poId).firstOrNull;
    if (po == null) throw StateError('Purchase Order not found');
    if (po['status'] != 'APPROVED') {
      throw StateError('Purchase Order must be APPROVED before recording Goods Received Note');
    }
    final items = (body['items'] as List<dynamic>? ?? const []).whereType<Map>().toList();
    final computedTotal = items.fold<double>(
      0,
      (sum, item) => sum + (((item['qtyReceived'] ?? item['qty'] ?? 1) as num) * ((item['unitCostTzs'] as num?) ?? 0)).toDouble(),
    );
    final total = ((body['totalReceivedTzs'] as num?)?.toDouble()) ??
        (computedTotal > 0 ? computedTotal : ((po['totalTzs'] as num?) ?? 0).toDouble());
    final record = {
      'id': _nextId('grn'),
      'schoolId': schoolId,
      'grnNumber': '${body['grnNumber'] ?? 'GRN-${1000 + _seq}'}',
      'poId': poId,
      'vendorId': po['vendorId'],
      'vendorName': '${body['vendorName'] ?? po['vendorName'] ?? ''}',
      'receivedBy': actorId,
      'deliveryNoteRef': '${body['deliveryNoteRef'] ?? ''}',
      'items': items,
      'totalReceivedTzs': total,
      'notes': '${body['notes'] ?? ''}',
      'receivedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO goods_received_notes
          (id, school_id, grn_number, po_id, vendor_id, vendor_name, received_by, delivery_note_ref, items_json, total_received_tzs, notes)
        VALUES
          (:id, :schoolId, :num, :poId, :vendorId, :vendorName, :actor, :dn, :items, :total, :notes)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'num': record['grnNumber'],
          'poId': poId,
          'vendorId': record['vendorId'],
          'vendorName': record['vendorName'],
          'actor': actorId,
          'dn': record['deliveryNoteRef'],
          'items': jsonEncode(items),
          'total': total,
          'notes': record['notes'],
        },
      );
    } else {
      _grns.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listSupplierInvoices(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM supplier_invoices WHERE school_id = :schoolId ORDER BY created_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _supplierInvoices.where((i) => i['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> recordSupplierInvoice(String schoolId, String actorId, Map<String, dynamic> body) async {
    final invoiceNumber = '${body['invoiceNumber'] ?? ''}'.trim();
    if (invoiceNumber.isEmpty) throw ArgumentError('invoiceNumber is required');
    final poId = '${body['poId'] ?? ''}'.trim();
    final grnId = '${body['grnId'] ?? ''}'.trim();
    final amount = ((body['amountTzs'] as num?) ?? 0).toDouble();
    final tax = ((body['taxTzs'] as num?) ?? 0).toDouble();
    if (amount <= 0) throw ArgumentError('amountTzs must be positive');

    String matchStatus = 'PO_EXEMPT';
    String matchNotes = 'Utility/direct bill without PO';
    var vendorName = '${body['vendorName'] ?? ''}'.trim();
    String? vendorId = body['vendorId']?.toString();

    if (poId.isNotEmpty) {
      final orders = await listPurchaseOrders(schoolId);
      final po = orders.where((p) => p['id'] == poId).firstOrNull;
      if (po == null) {
        matchStatus = 'MISMATCH';
        matchNotes = 'Referenced PO not found';
      } else {
        if (vendorName.isEmpty) vendorName = '${po['vendorName'] ?? ''}';
        vendorId ??= po['vendorId']?.toString();
        final grns = await listGrns(schoolId);
        final grn = grnId.isNotEmpty
            ? grns.where((g) => g['id'] == grnId && g['poId'] == poId).firstOrNull
            : grns.where((g) => g['poId'] == poId).firstOrNull;
        if (po['status'] != 'APPROVED') {
          matchStatus = 'MISMATCH';
          matchNotes = 'PO is not APPROVED (${po['status']})';
        } else if (grn == null) {
          matchStatus = 'MISSING_GRN';
          matchNotes = 'No Goods Received Note found for PO $poId';
        } else {
          final poTotal = ((po['totalTzs'] as num?) ?? 0).toDouble();
          final grnTotal = ((grn['totalReceivedTzs'] as num?) ?? 0).toDouble();
          if ((poTotal - amount).abs() <= 1.0 && (grnTotal - amount).abs() <= 1.0) {
            matchStatus = 'MATCHED';
            matchNotes = '3-way match verified (PO=${poTotal.toStringAsFixed(0)}, GRN=${grnTotal.toStringAsFixed(0)}, INV=${amount.toStringAsFixed(0)})';
          } else {
            matchStatus = 'VARIANCE';
            matchNotes = '3-way amount variance: PO=${poTotal.toStringAsFixed(0)}, GRN=${grnTotal.toStringAsFixed(0)}, INV=${amount.toStringAsFixed(0)}';
          }
        }
      }
    }

    final record = {
      'id': _nextId('sinv'),
      'schoolId': schoolId,
      'invoiceNumber': invoiceNumber,
      'poId': poId.isEmpty ? null : poId,
      'grnId': grnId.isEmpty ? null : grnId,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'amountTzs': amount,
      'taxTzs': tax,
      'dueDate': body['dueDate']?.toString(),
      'threeWayMatchStatus': matchStatus,
      'matchNotes': matchNotes,
      'status': 'RECORDED',
      'recordedBy': actorId,
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO supplier_invoices
          (id, school_id, invoice_number, po_id, grn_id, vendor_id, vendor_name, amount_tzs, tax_tzs, due_date, three_way_match_status, match_notes, status, recorded_by)
        VALUES
          (:id, :schoolId, :num, :poId, :grnId, :vendorId, :vendorName, :amt, :tax, :due, :matchStatus, :matchNotes, 'RECORDED', :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'num': invoiceNumber,
          'poId': record['poId'],
          'grnId': record['grnId'],
          'vendorId': vendorId,
          'vendorName': vendorName,
          'amt': amount,
          'tax': tax,
          'due': record['dueDate'],
          'matchStatus': matchStatus,
          'matchNotes': matchNotes,
          'actor': actorId,
        },
      );
    } else {
      _supplierInvoices.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listPaymentVouchers(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM payment_vouchers WHERE school_id = :schoolId ORDER BY prepared_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _paymentVouchers.where((v) => v['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> createPaymentVoucher(String schoolId, String actorId, Map<String, dynamic> body) async {
    final supplierInvoiceId = '${body['supplierInvoiceId'] ?? ''}'.trim();
    var payeeName = '${body['payeeName'] ?? ''}'.trim();
    var amount = ((body['amountTzs'] as num?) ?? 0).toDouble();
    var poId = body['poId']?.toString();
    var grnId = body['grnId']?.toString();

    if (supplierInvoiceId.isNotEmpty) {
      final invs = await listSupplierInvoices(schoolId);
      final inv = invs.where((i) => i['id'] == supplierInvoiceId).firstOrNull;
      if (inv == null) throw StateError('Supplier invoice not found');
      final match = '${inv['threeWayMatchStatus'] ?? ''}';
      if (match != 'MATCHED' && match != 'PO_EXEMPT') {
        throw StateError('Payment Voucher blocked: supplier invoice failed 3-way match ($match)');
      }
      if (payeeName.isEmpty) payeeName = '${inv['vendorName'] ?? ''}';
      if (amount <= 0) amount = ((inv['amountTzs'] as num?) ?? 0).toDouble();
      poId ??= inv['poId']?.toString();
      grnId ??= inv['grnId']?.toString();
    }
    if (payeeName.isEmpty || amount <= 0) {
      throw ArgumentError('payeeName and positive amountTzs are required');
    }
    if ((poId == null || poId.isEmpty) && body['department'] != null) {
      await _checkDepartmentBudget(
        schoolId,
        department: '${body['department']}',
        amountTzs: amount,
        allowOverride: body['allowOverBudgetOverride'] == true,
      );
    }
    final status = body['submitNow'] == false ? 'DRAFT' : 'SUBMITTED';
    final record = {
      'id': _nextId('pv'),
      'schoolId': schoolId,
      'voucherNumber': '${body['voucherNumber'] ?? 'PV-${1000 + _seq}'}',
      'supplierInvoiceId': supplierInvoiceId.isEmpty ? null : supplierInvoiceId,
      'poId': poId,
      'grnId': grnId,
      'payeeName': payeeName,
      'amountTzs': amount,
      'paymentMethod': '${body['paymentMethod'] ?? 'BANK_TRANSFER'}'.toUpperCase(),
      'expenseAccountCode': '${body['expenseAccountCode'] ?? '5200'}',
      'description': '${body['description'] ?? 'Supplier payment'}',
      'status': status,
      'preparedBy': actorId,
      'preparedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO payment_vouchers
          (id, school_id, voucher_number, supplier_invoice_id, po_id, grn_id, payee_name, amount_tzs, payment_method, expense_account_code, description, status, prepared_by)
        VALUES
          (:id, :schoolId, :num, :sinv, :poId, :grnId, :payee, :amt, :method, :acct, :desc, :status, :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'num': record['voucherNumber'],
          'sinv': record['supplierInvoiceId'],
          'poId': poId,
          'grnId': grnId,
          'payee': payeeName,
          'amt': amount,
          'method': record['paymentMethod'],
          'acct': record['expenseAccountCode'],
          'desc': record['description'],
          'status': status,
          'actor': actorId,
        },
      );
    } else {
      _paymentVouchers.add(record);
    }
    return record;
  }

  Future<Map<String, dynamic>> decidePaymentVoucher(
    String schoolId,
    String voucherId,
    String actorId, {
    required bool approve,
    String? reason,
  }) async {
    final vouchers = await listPaymentVouchers(schoolId);
    final voucher = vouchers.where((v) => v['id'] == voucherId).firstOrNull;
    if (voucher == null) throw StateError('Payment Voucher not found');
    if (voucher['preparedBy'] == actorId) {
      throw StateError('Segregation of Duties violation: preparer cannot approve own payment voucher');
    }
    if (voucher['status'] != 'SUBMITTED' && voucher['status'] != 'DRAFT') {
      throw StateError('Only SUBMITTED/DRAFT payment vouchers can be decided');
    }
    final nextStatus = approve ? 'APPROVED' : 'REJECTED';
    if (_db != null) {
      await _db.execute(
        '''
        UPDATE payment_vouchers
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
      return {
        ...voucher,
        'status': nextStatus,
        'approvedBy': actorId,
        if (!approve) 'rejectedReason': reason ?? 'Rejected',
      };
    }
    final idx = _paymentVouchers.indexWhere((v) => v['id'] == voucherId && v['schoolId'] == schoolId);
    final updated = {
      ..._paymentVouchers[idx],
      'status': nextStatus,
      'approvedBy': actorId,
      'approvedAt': DateTime.now().toUtc().toIso8601String(),
      if (!approve) 'rejectedReason': reason ?? 'Rejected',
    };
    _paymentVouchers[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> markPaymentVoucherPaid(
    String schoolId,
    String voucherId,
    String actorId, {
    String? payoutReference,
  }) async {
    final vouchers = await listPaymentVouchers(schoolId);
    final voucher = vouchers.where((v) => v['id'] == voucherId).firstOrNull;
    if (voucher == null) throw StateError('Payment Voucher not found');
    if (voucher['status'] != 'APPROVED') {
      throw StateError('Payment Voucher must be APPROVED before payout authorization');
    }
    if (voucher['preparedBy'] == actorId) {
      throw StateError('Segregation of Duties violation: preparer cannot authorize payout');
    }
    final amount = ((voucher['amountTzs'] as num?) ?? 0).toDouble();
    final method = '${voucher['paymentMethod'] ?? 'BANK_TRANSFER'}';
    final creditAccount = method.contains('MOBILE') ? '1110' : '1100';
    final expenseAccount = '${voucher['expenseAccountCode'] ?? '5200'}';
    final ref = (payoutReference ?? '').trim().isNotEmpty
        ? payoutReference!.trim()
        : 'PAYOUT-${voucher['voucherNumber'] ?? voucherId}';

    final gl = await postGlJournalEntry(schoolId, actorId, {
      'reference': ref,
      'description': 'Voucher Payout ${voucher['voucherNumber']} - ${voucher['payeeName']}',
      'lines': [
        {'accountCode': expenseAccount, 'debit': amount, 'credit': 0},
        {'accountCode': creditAccount, 'debit': 0, 'credit': amount},
      ],
    });

    if (_db != null) {
      await _db.execute(
        '''
        UPDATE payment_vouchers
        SET status = 'PAID', paid_by = :actor, paid_at = NOW(), payout_reference = :ref
        WHERE id = :id AND school_id = :schoolId
        ''',
        {'id': voucherId, 'schoolId': schoolId, 'actor': actorId, 'ref': ref},
      );
      return {...voucher, 'status': 'PAID', 'paidBy': actorId, 'payoutReference': ref, 'journalEntry': gl};
    }
    final idx = _paymentVouchers.indexWhere((v) => v['id'] == voucherId && v['schoolId'] == schoolId);
    final updated = {
      ..._paymentVouchers[idx],
      'status': 'PAID',
      'paidBy': actorId,
      'paidAt': DateTime.now().toUtc().toIso8601String(),
      'payoutReference': ref,
      'journalEntry': gl,
    };
    _paymentVouchers[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> registerAsset(String schoolId, Map<String, dynamic> body) async {
    final record = {
      'id': _nextId('ast'),
      'schoolId': schoolId,
      'assetTag': '${body['assetTag'] ?? ''}',
      'name': '${body['name'] ?? ''}',
      'category': '${body['category'] ?? 'Equipment'}',
      'purchaseCostTzs': ((body['purchaseCostTzs'] as num?) ?? 0).toDouble(),
      'depreciationRatePct': ((body['depreciationRatePct'] as num?) ?? 10).toDouble(),
      'status': '${body['status'] ?? 'ACTIVE'}',
      'acquiredAt': body['acquiredAt']?.toString(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO school_assets
          (id, school_id, asset_tag, name, category, purchase_cost_tzs, depreciation_rate_pct, status, acquired_at)
        VALUES (:id, :schoolId, :tag, :name, :cat, :cost, :dep, :status, :acq)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'tag': record['assetTag'],
          'name': record['name'],
          'cat': record['category'],
          'cost': record['purchaseCostTzs'],
          'dep': record['depreciationRatePct'],
          'status': record['status'],
          'acq': record['acquiredAt'],
        },
      );
    } else {
      _assets.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listAssets(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM school_assets WHERE school_id = :schoolId ORDER BY name ASC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _assets.where((a) => a['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> disposeAsset(
    String schoolId,
    String actorId,
    String assetId,
    Map<String, dynamic> body,
  ) async {
    final assets = await listAssets(schoolId);
    final asset = assets.where((a) => a['id'] == assetId).firstOrNull;
    if (asset == null) throw StateError('Asset not found');
    if ('${asset['status'] ?? ''}'.toUpperCase() == 'DISPOSED') {
      throw StateError('Asset is already disposed');
    }
    final cost = ((asset['purchaseCostTzs'] as num?) ?? 0).toDouble();
    final proceeds = ((body['proceedsTzs'] as num?) ?? 0).toDouble();
    if (proceeds < 0) throw ArgumentError('proceedsTzs cannot be negative');
    final disposalDate = '${body['disposalDate'] ?? DateTime.now().toUtc().toIso8601String().substring(0, 10)}';
    final reason = '${body['reason'] ?? 'Asset disposal'}'.trim();

    Map<String, dynamic>? glEntry;
    if (cost > 0 || proceeds > 0) {
      final lines = <Map<String, dynamic>>[];
      if (proceeds > 0) {
        lines.add({'accountCode': '1100', 'debit': proceeds, 'credit': 0});
      }
      if (cost > 0) {
        lines.add({'accountCode': '1500', 'debit': 0, 'credit': cost});
      }
      final diff = double.parse((cost - proceeds).toStringAsFixed(2));
      if (diff > 0.01) {
        lines.add({'accountCode': '5300', 'debit': diff, 'credit': 0});
      } else if (diff < -0.01) {
        lines.add({'accountCode': '4200', 'debit': 0, 'credit': diff.abs()});
      }
      if (lines.length >= 2) {
        glEntry = await postGlJournalEntry(schoolId, actorId, {
          'entryDate': disposalDate,
          'reference': 'DISP-${asset['assetTag'] ?? assetId}',
          'description': 'Asset disposal (${asset['name']}): $reason',
          'lines': lines,
        });
      }
    }

    if (_db != null) {
      await _db.execute(
        "UPDATE school_assets SET status = 'DISPOSED' WHERE id = :id AND school_id = :schoolId",
        {'id': assetId, 'schoolId': schoolId},
      );
      return {
        ...asset,
        'status': 'DISPOSED',
        'disposalDate': disposalDate,
        'proceedsTzs': proceeds,
        'disposalReason': reason,
        'disposedBy': actorId,
        if (glEntry != null) 'journalEntry': glEntry,
      };
    }
    final idx = _assets.indexWhere((a) => a['id'] == assetId && a['schoolId'] == schoolId);
    final updated = {
      ..._assets[idx],
      'status': 'DISPOSED',
      'disposalDate': disposalDate,
      'proceedsTzs': proceeds,
      'disposalReason': reason,
      'disposedBy': actorId,
      if (glEntry != null) 'journalEntry': glEntry,
    };
    _assets[idx] = updated;
    return updated;
  }

  Future<Map<String, dynamic>> postGlJournalEntry(String schoolId, String actorId, Map<String, dynamic> body) async {
    final entryDate = '${body['entryDate'] ?? DateTime.now().toUtc().toIso8601String().substring(0, 10)}'.trim();
    if (_assertOpenPeriod != null) {
      await _assertOpenPeriod!(schoolId, entryDate);
    }
    final lines = (body['lines'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((l) => Map<String, dynamic>.from(l))
        .toList();
    if (lines.length < 2) throw ArgumentError('Journal entry requires at least 2 lines');
    final debit = lines.fold<double>(0, (s, l) => s + ((l['debit'] as num?) ?? 0).toDouble());
    final credit = lines.fold<double>(0, (s, l) => s + ((l['credit'] as num?) ?? 0).toDouble());
    if ((debit - credit).abs() > 0.01 || debit <= 0) {
      throw ArgumentError('Unbalanced journal entry: debit=$debit credit=$credit');
    }
    final record = {
      'id': _nextId('gl'),
      'schoolId': schoolId,
      'reference': '${body['reference'] ?? ''}',
      'description': '${body['description'] ?? ''}',
      'lines': lines,
      'totalDebit': debit,
      'totalCredit': credit,
      'postedBy': actorId,
      'postedAt': DateTime.now().toUtc().toIso8601String(),
    };
    if (_db != null) {
      await _db.execute(
        '''
        INSERT INTO gl_journal_entries (id, school_id, reference, description, lines_json, total_debit, total_credit, posted_by)
        VALUES (:id, :schoolId, :ref, :desc, :lines, :debit, :credit, :actor)
        ''',
        {
          'id': record['id'],
          'schoolId': schoolId,
          'ref': record['reference'],
          'desc': record['description'],
          'lines': jsonEncode(lines),
          'debit': debit,
          'credit': credit,
          'actor': actorId,
        },
      );
    } else {
      _glEntries.add(record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listGlJournalEntries(String schoolId) async {
    if (_db != null) {
      final res = await _db.execute(
        'SELECT * FROM gl_journal_entries WHERE school_id = :schoolId ORDER BY posted_at DESC',
        {'schoolId': schoolId},
      );
      return res.rows.map((r) => _normalizeMap(r.assoc())).toList();
    }
    return _glEntries.where((g) => g['schoolId'] == schoolId).toList();
  }

  Map<String, dynamic> _normalizeMap(Map<String, dynamic> raw) {
    final m = Map<String, dynamic>.from(raw);
    const aliases = {
      'book_id': 'bookId',
      'borrower_id': 'borrowerId',
      'borrower_role': 'borrowerRole',
      'due_at': 'dueAt',
      'returned_at': 'returnedAt',
      'fine_tzs': 'fineTzs',
      'total_copies': 'totalCopies',
      'available_copies': 'availableCopies',
      'class_name': 'className',
      'subject_name': 'subjectName',
      'content_url': 'contentUrl',
      'due_date': 'dueDate',
      'max_score': 'maxScore',
      'duration_minutes': 'durationMinutes',
      'exam_level': 'examLevel',
      'center_number': 'centerNumber',
      'center_name': 'centerName',
      'target_class': 'targetClass',
      'candidate_number': 'candidateNumber',
      'prem_number': 'premNumber',
      'student_id': 'studentId',
      'full_name': 'fullName',
      'academic_year': 'academicYear',
      'device_id': 'deviceId',
      'person_id': 'personId',
      'person_type': 'personType',
      'card_uid': 'cardUid',
      'terminal_type': 'terminalType',
      'amount_tzs': 'amountTzs',
      'vehicle_id': 'vehicleId',
      'route_id': 'routeId',
      'speed_kmh': 'speedKmh',
      'recorded_at': 'recordedAt',
      'vendor_id': 'vendorId',
      'vendor_code': 'vendorCode',
      'vendor_name': 'vendorName',
      'tin_number': 'tinNumber',
      'vrn_number': 'vrnNumber',
      'contact_person': 'contactPerson',
      'bank_name': 'bankName',
      'bank_account': 'bankAccount',
      'is_active': 'isActive',
      'created_by': 'createdBy',
      'submitted_by': 'submittedBy',
      'submitted_at': 'submittedAt',
      'approved_by': 'approvedBy',
      'approved_at': 'approvedAt',
      'rejected_reason': 'rejectedReason',
      'grn_number': 'grnNumber',
      'po_id': 'poId',
      'grn_id': 'grnId',
      'received_by': 'receivedBy',
      'delivery_note_ref': 'deliveryNoteRef',
      'total_received_tzs': 'totalReceivedTzs',
      'received_at': 'receivedAt',
      'invoice_number': 'invoiceNumber',
      'tax_tzs': 'taxTzs',
      'three_way_match_status': 'threeWayMatchStatus',
      'match_notes': 'matchNotes',
      'recorded_by': 'recordedBy',
      'voucher_number': 'voucherNumber',
      'supplier_invoice_id': 'supplierInvoiceId',
      'payee_name': 'payeeName',
      'payment_method': 'paymentMethod',
      'expense_account_code': 'expenseAccountCode',
      'prepared_by': 'preparedBy',
      'prepared_at': 'preparedAt',
      'paid_by': 'paidBy',
      'paid_at': 'paidAt',
      'payout_reference': 'payoutReference',
      'total_tzs': 'totalTzs',
      'asset_tag': 'assetTag',
      'purchase_cost_tzs': 'purchaseCostTzs',
      'depreciation_rate_pct': 'depreciationRatePct',
      'acquired_at': 'acquiredAt',
      'total_debit': 'totalDebit',
      'total_credit': 'totalCredit',
      'posted_by': 'postedBy',
      'posted_at': 'postedAt',
    };
    for (final entry in aliases.entries) {
      if (m.containsKey(entry.key) && !m.containsKey(entry.value)) {
        m[entry.value] = m[entry.key];
      }
    }
    if (m['questions_json'] is String && !m.containsKey('questions')) {
      try {
        m['questions'] = jsonDecode(m['questions_json'] as String);
      } catch (_) {}
    }
    if (m['lines_json'] is String && !m.containsKey('lines')) {
      try {
        m['lines'] = jsonDecode(m['lines_json'] as String);
      } catch (_) {}
    }
    if (m['items_json'] is String && !m.containsKey('items')) {
      try {
        m['items'] = jsonDecode(m['items_json'] as String);
      } catch (_) {}
    }
    if (m['subjects_json'] is String && !m.containsKey('subjects')) {
      try {
        m['subjects'] = jsonDecode(m['subjects_json'] as String);
      } catch (_) {}
    }
    if (m['ca_scores_json'] is String && !m.containsKey('caScores')) {
      try {
        m['caScores'] = jsonDecode(m['ca_scores_json'] as String);
      } catch (_) {}
    }
    if (m['grades_json'] is String && !m.containsKey('grades')) {
      try {
        m['grades'] = jsonDecode(m['grades_json'] as String);
      } catch (_) {}
    }
    if (m['points'] is String) {
      final parsed = int.tryParse((m['points'] as String).trim());
      if (parsed != null) m['points'] = parsed;
    }
    const doubleKeys = [
      'fine_tzs',
      'fineTzs',
      'amount_tzs',
      'amountTzs',
      'latitude',
      'longitude',
      'speed_kmh',
      'speedKmh',
      'total_tzs',
      'totalTzs',
      'total_received_tzs',
      'totalReceivedTzs',
      'tax_tzs',
      'taxTzs',
      'purchase_cost_tzs',
      'purchaseCostTzs',
      'depreciation_rate_pct',
      'depreciationRatePct',
      'total_debit',
      'totalDebit',
      'total_credit',
      'totalCredit',
      'score',
    ];
    for (final k in doubleKeys) {
      final v = m[k];
      if (v is String) {
        final parsed = double.tryParse(v.trim());
        if (parsed != null) m[k] = parsed;
      }
    }
    const intKeys = [
      'total_copies',
      'totalCopies',
      'available_copies',
      'availableCopies',
      'max_score',
      'maxScore',
      'duration_minutes',
      'durationMinutes',
      'total_points',
      'totalPoints',
    ];
    for (final k in intKeys) {
      final v = m[k];
      if (v is String) {
        final parsed = int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt();
        if (parsed != null) m[k] = parsed;
      }
    }
    return m;
  }

  String _mysqlDateTime(DateTime dt) =>
      dt.toIso8601String().replaceFirst('T', ' ').split('.').first;
}
